import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:uuid/uuid.dart';
import '../../../../core/database/app_database.dart';
import '../models/agencement_bilan.dart';
import '../models/definition_champ.dart';
import '../models/instanciation.dart';
import '../models/score_definition.dart';
import '../models/statut_bilan.dart';
import '../models/template_definition.dart';
import '../models/valeur_champ.dart';
import 'valeur_bilan_repository.dart';

/// Un bilan chargé en mémoire pour l'écran de réalisation (design §10.6) :
/// ligne, agencement figé, définitions des lignées citées et valeurs saisies.
class ChargementBilan {
  const ChargementBilan({
    required this.bilan,
    required this.agencement,
    required this.definitions,
    required this.valeurs,
  });

  final Bilan bilan;
  final AgencementBilan agencement;

  /// Définitions par `ligneeUuid`. Une lignée citée par l'agencement mais
  /// absente de cette map s'affiche comme « Champ introuvable » (§10.14).
  final Map<String, DefinitionChamp> definitions;

  /// Valeurs par `ligneeUuid` (absence = non renseigné).
  final Map<String, ValeurChamp> valeurs;
}

/// Le bilan ne peut pas être ouvert (agencement illisible).
class BilanIllisibleException implements Exception {
  const BilanIllisibleException(this.raison);
  final String raison;

  @override
  String toString() => 'Bilan illisible : $raison';
}

/// Modifications à appliquer **en une transaction** (un « lot » d'écriture du
/// contrôleur, design §10.6).
class LotBilan {
  const LotBilan({
    this.valeurs = const {},
    this.agencement,
    this.memo = const {},
    this.suivi = const {},
    this.titre,
    this.date,
    this.statut,
  });

  /// Valeurs écrites, par lignée ; `null` efface la ligne.
  final Map<String, ValeurChamp?> valeurs;

  /// Nouvel agencement, s'il a changé (attributs `desactive` / `invisiblePdf`,
  /// ordre des sections).
  final AgencementBilan? agencement;

  /// Bascules `memo` / `suivi` par lignée (niveau traitement, §10.5).
  final Map<String, bool> memo;
  final Map<String, bool> suivi;

  final String? titre;
  final DateTime? date;
  final StatutBilan? statut;

  bool get estVide =>
      valeurs.isEmpty &&
      agencement == null &&
      memo.isEmpty &&
      suivi.isEmpty &&
      titre == null &&
      date == null &&
      statut == null;
}

/// Repository des **bilans réalisés** (design §10.3, §10.6).
class BilanRepository {
  BilanRepository(this._db, {ValeurBilanRepository? valeurs})
      : _valeurs = valeurs ?? ValeurBilanRepository(_db);

  final AppDatabase _db;
  final ValeurBilanRepository _valeurs;
  static const _uuid = Uuid();

  /// Titre par défaut « Bilan [NOM MODÈLE] du [JJ/MM/AAAA] » (R7.2).
  static String titreParDefaut(String nomModele, DateTime date) =>
      'Bilan $nomModele du ${DateFormat('dd/MM/yyyy').format(date)}';

  /// Bilans d'un traitement : date décroissante, puis création décroissante
  /// (R7.9).
  Stream<List<Bilan>> watchParTraitement(String traitementUuid) {
    return (_db.select(_db.bilans)
          ..where((b) => b.traitementUuid.equals(traitementUuid))
          ..orderBy([
            (b) => OrderingTerm.desc(b.date),
            (b) => OrderingTerm.desc(b.dateCreation),
          ]))
        .watch();
  }

  /// Problèmes à signaler **avant** de créer un bilan depuis [templateUuid]
  /// (design §10.12) : défauts de structure du modèle (`problemes()`) et scores
  /// référencés introuvables en librairie (le champ ne serait pas
  /// saisissable). Liste vide = création sans avertissement.
  Future<List<String>> problemesAvantCreation(String templateUuid) async {
    final template = await (_db.select(_db.templates)
          ..where((t) => t.uuid.equals(templateUuid)))
        .getSingleOrNull();
    if (template == null) return ['Le modèle est introuvable.'];
    final TemplateDefinition modele;
    try {
      modele = TemplateDefinition.decode(template.structure);
    } catch (_) {
      return ['La structure du modèle est illisible.'];
    }
    final problemes = [...modele.problemes()];

    final uuidsScores = modele.scoresReferences;
    if (uuidsScores.isNotEmpty) {
      final presents = {
        for (final s in await (_db.select(_db.scores)
              ..where((s) => s.uuid.isIn(uuidsScores)))
            .get())
          s.uuid,
      };
      for (final n in modele.noeuds) {
        final e = n.element;
        if (e is ChampModele &&
            e.scoreUuid != null &&
            !presents.contains(e.scoreUuid)) {
          problemes.add('Le score de « ${e.libelle} » est introuvable : ce '
              'champ ne sera pas saisissable.');
        }
      }
    }
    return problemes;
  }

  /// Crée un bilan à partir d'un modèle et retourne son `uuid` (R7.1–R7.4).
  ///
  /// **Une seule transaction** (invariant 1, design §3.1) : les lignées et le
  /// bilan naissent ensemble, donc aucun agencement ne cite de lignée absente.
  /// Titre par défaut, date = jour courant à 00:00 (locale), statut « À
  /// compléter ».
  Future<String> creerDepuisModele({
    required String traitementUuid,
    required String templateUuid,
    DateTime? maintenant,
    GenerateurId genererId = uuidV4,
  }) async {
    final template = await (_db.select(_db.templates)
          ..where((t) => t.uuid.equals(templateUuid)))
        .getSingleOrNull();
    if (template == null) throw StateError('Modèle de bilan introuvable.');

    final modele = TemplateDefinition.decode(template.structure);

    // Précharge les définitions courantes des scores référencés (gel par
    // lignée, design §9.4).
    final definitionsScores = <String, ScoreDefinition>{};
    final uuidsScores = modele.scoresReferences;
    if (uuidsScores.isNotEmpty) {
      final rows = await (_db.select(_db.scores)
            ..where((s) => s.uuid.isIn(uuidsScores)))
          .get();
      for (final s in rows) {
        try {
          definitionsScores[s.uuid] = ScoreDefinition.decode(s.definition);
        } catch (_) {
          // Définition illisible : traité comme un score introuvable.
        }
      }
    }

    final resultat = instancier(
      modele.sections,
      genererId: genererId,
      scoreDe: (uuid) => definitionsScores[uuid],
    );

    final now = maintenant ?? DateTime.now();
    final jour = DateTime(now.year, now.month, now.day);
    final bilanUuid = _uuid.v4();

    await _db.transaction(() async {
      for (final d in resultat.definitions) {
        await _db.into(_db.traitementChampsBilan).insert(
              TraitementChampsBilanCompanion.insert(
                uuid: _uuid.v4(),
                traitementUuid: traitementUuid,
                ligneeUuid: d.ligneeUuid,
                libelle: d.libelle,
                type: d.typeStocke,
                unite: Value(d.unite),
                paramsRendu: Value(d.paramsStockes),
                suivi: Value(d.suivi),
                memo: Value(d.memo),
                scoreUuid: Value(d.scoreUuid),
                definitionScoreFigee: Value(d.scoreFigeStocke),
                dateCreation: now,
                dateMiseAJour: now,
              ),
            );
      }
      await _db.into(_db.bilans).insert(
            BilansCompanion.insert(
              uuid: bilanUuid,
              traitementUuid: traitementUuid,
              templateSourceUuid: Value(templateUuid),
              titre: titreParDefaut(template.nom, jour),
              date: jour,
              statut: Value(StatutBilan.initial.code),
              agencementSnapshot:
                  AgencementBilan(sections: resultat.sections).encode(),
              dateCreation: now,
              dateMiseAJour: now,
            ),
          );
    });
    return bilanUuid;
  }

  /// Charge un bilan complet. Retourne null si le bilan n'existe pas ; lève
  /// [BilanIllisibleException] si son agencement est illisible.
  Future<ChargementBilan?> charger(String bilanUuid) async {
    final bilan = await (_db.select(_db.bilans)
          ..where((b) => b.uuid.equals(bilanUuid)))
        .getSingleOrNull();
    if (bilan == null) return null;

    final AgencementBilan agencement;
    try {
      agencement = AgencementBilan.decode(bilan.agencementSnapshot);
    } on AgencementIllisibleException catch (e) {
      throw BilanIllisibleException(e.message);
    }

    final lignees = agencement.lignees;
    final definitions = <String, DefinitionChamp>{};
    if (lignees.isNotEmpty) {
      final rows = await (_db.select(_db.traitementChampsBilan)
            ..where((c) =>
                c.traitementUuid.equals(bilan.traitementUuid) &
                c.ligneeUuid.isIn(lignees)))
          .get();
      for (final r in rows) {
        final type = DefinitionChamp.typeDepuisNom(r.type);
        if (type == null) continue; // type inconnu : « Champ introuvable »
        definitions[r.ligneeUuid] = DefinitionChamp(
          ligneeUuid: r.ligneeUuid,
          type: type,
          libelle: r.libelle,
          params: DefinitionChamp.decoderParams(r.paramsRendu),
          suivi: r.suivi,
          memo: r.memo,
          scoreFige: DefinitionChamp.decoderScoreFige(r.definitionScoreFigee),
        );
      }
    }

    return ChargementBilan(
      bilan: bilan,
      agencement: agencement,
      definitions: definitions,
      valeurs: await _valeurs.lire(bilanUuid),
    );
  }

  /// Applique un lot d'écriture **en une transaction** : valeurs écrites ou
  /// effacées, agencement s'il a changé, bascules `memo` / `suivi`, méta
  /// (titre, date, statut) et `bilans.dateMiseAJour` (design §10.6).
  Future<void> appliquer(String bilanUuid, LotBilan lot) async {
    if (lot.estVide) return;
    final now = DateTime.now();
    await _db.transaction(() async {
      final bilan = await (_db.select(_db.bilans)
            ..where((b) => b.uuid.equals(bilanUuid)))
          .getSingleOrNull();
      if (bilan == null) return; // supprimé entre-temps

      for (final e in lot.valeurs.entries) {
        await _valeurs.ecrire(bilanUuid, e.key, e.value, maintenant: now);
      }

      for (final lignee in {...lot.memo.keys, ...lot.suivi.keys}) {
        await (_db.update(_db.traitementChampsBilan)
              ..where((c) =>
                  c.traitementUuid.equals(bilan.traitementUuid) &
                  c.ligneeUuid.equals(lignee)))
            .write(TraitementChampsBilanCompanion(
          memo: lot.memo.containsKey(lignee)
              ? Value(lot.memo[lignee]!)
              : const Value.absent(),
          suivi: lot.suivi.containsKey(lignee)
              ? Value(lot.suivi[lignee]!)
              : const Value.absent(),
          dateMiseAJour: Value(now),
        ));
      }

      await (_db.update(_db.bilans)..where((b) => b.uuid.equals(bilanUuid)))
          .write(BilansCompanion(
        titre: lot.titre == null ? const Value.absent() : Value(lot.titre!),
        date: lot.date == null ? const Value.absent() : Value(lot.date!),
        statut: lot.statut == null
            ? const Value.absent()
            : Value(lot.statut!.code),
        agencementSnapshot: lot.agencement == null
            ? const Value.absent()
            : Value(lot.agencement!.encode()),
        dateMiseAJour: Value(now),
      ));
    });
  }
}

final bilanRepositoryProvider = Provider<BilanRepository>((ref) {
  return BilanRepository(ref.watch(appDatabaseProvider),
      valeurs: ref.watch(valeurBilanRepositoryProvider));
});

/// Bilans d'un traitement (par `uuid`), le plus récent d'abord.
final bilansParTraitementProvider =
    StreamProvider.family<List<Bilan>, String>((ref, traitementUuid) {
  return ref.watch(bilanRepositoryProvider).watchParTraitement(traitementUuid);
});
