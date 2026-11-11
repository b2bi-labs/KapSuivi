import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';
import '../../../../core/database/app_database.dart';
import '../../../../core/utils/media_service.dart';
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
  BilanRepository(this._db,
      {ValeurBilanRepository? valeurs, MediaService? media})
      : _valeurs = valeurs ?? ValeurBilanRepository(_db),
        // ignore: prefer_initializing_formals
        _media = media;

  final AppDatabase _db;
  final MediaService? _media;
  final ValeurBilanRepository _valeurs;
  static const _uuid = Uuid();

  /// Titre par défaut « [NOM DU MODÈLE] - Initial » pour un bilan créé depuis un
  /// modèle, « [NOM DU MODÈLE] - Suivi » pour un bilan dérivé d'un précédent
  /// (R7.2, R8.4). Le nom du modèle contient déjà le mot « bilan » et la date
  /// est affichée à part : ni l'un ni l'autre n'entrent dans le titre.
  static String titreParDefaut(String nomModele, {bool suivi = false}) =>
      '$nomModele - ${suivi ? 'Suivi' : 'Initial'}';

  static final _suffixeTitre = RegExp(r'^(.*) - (?:Initial|Suivi)$');

  /// Nom de base d'un titre par défaut : le titre sans son suffixe
  /// « - Initial » / « - Suivi » (repli quand le modèle d'origine n'existe plus).
  static String nomDeBase(String titre) =>
      _suffixeTitre.firstMatch(titre.trim())?.group(1) ?? titre.trim();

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
  /// Titre par défaut « [MODÈLE] - Initial », date = jour courant à 00:00
  /// (locale), statut « À compléter ».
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
              titre: titreParDefaut(template.nom),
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

  /// Crée un bilan de **suivi** en copiant un bilan précédent du traitement
  /// (« Copier le bilan », R8.4–R8.6, design §10.15) et retourne son `uuid`.
  ///
  /// - **structure** : agencement identique, `uuid` d'élément régénérés ;
  /// - **mêmes lignées** : aucune nouvelle ligne `traitement_champs_bilan`, la
  ///   continuité du suivi est portée par la lignée (R9.3) ; l'historique
  ///   lui-même n'est pas copié ;
  /// - **valeurs** : lignes recopiées telles quelles. Les **médias** ne sont
  ///   pas copiés : un fichier n'est jamais modifié, la copie garde les mêmes
  ///   `id` et partage le fichier (`bilans/<id>`). Il n'est supprimé que
  ///   lorsque plus aucune valeur ne le cite ([supprimerMediasOrphelins]) ;
  /// - statut « À compléter », date du jour, titre « [MODÈLE] - Suivi ». Les
  ///   tags de bilan ne sont pas repris.
  ///
  /// Une seule transaction.
  Future<String> copierBilan({
    required String sourceBilanUuid,
    DateTime? maintenant,
    GenerateurId genererId = uuidV4,
  }) async {
    final source = await (_db.select(_db.bilans)
          ..where((b) => b.uuid.equals(sourceBilanUuid)))
        .getSingleOrNull();
    if (source == null) throw StateError('Bilan à copier introuvable.');

    final AgencementBilan agencement;
    try {
      agencement = AgencementBilan.decode(source.agencementSnapshot);
    } on AgencementIllisibleException catch (e) {
      throw BilanIllisibleException(e.message);
    }

    // Nom de base : le modèle d'origine s'il existe encore, sinon le titre de
    // la source sans son suffixe.
    String? nomModele;
    if (source.templateSourceUuid != null) {
      nomModele = (await (_db.select(_db.templates)
                ..where((t) => t.uuid.equals(source.templateSourceUuid!)))
              .getSingleOrNull())
          ?.nom;
    }
    final titre = titreParDefaut(nomModele ?? nomDeBase(source.titre),
        suivi: true);

    final now = maintenant ?? DateTime.now();
    final jour = DateTime(now.year, now.month, now.day);
    final bilanUuid = _uuid.v4();

    await _db.transaction(() async {
      await _db.into(_db.bilans).insert(
            BilansCompanion.insert(
              uuid: bilanUuid,
              traitementUuid: source.traitementUuid,
              templateSourceUuid: Value(source.templateSourceUuid),
              titre: titre,
              date: jour,
              statut: Value(StatutBilan.initial.code),
              agencementSnapshot:
                  agencement.copierAvecNouveauxIds(genererId).encode(),
              dateCreation: now,
              dateMiseAJour: now,
            ),
          );
      final valeurs = await (_db.select(_db.bilanValeurs)
            ..where((v) => v.bilanUuid.equals(sourceBilanUuid)))
          .get();
      for (final v in valeurs) {
        await _db.into(_db.bilanValeurs).insert(
              BilanValeursCompanion.insert(
                uuid: _uuid.v4(),
                bilanUuid: bilanUuid,
                ligneeUuid: v.ligneeUuid,
                typeValeur: v.typeValeur,
                valeurNum: Value(v.valeurNum),
                valeurData: Value(v.valeurData),
                dateCreation: now,
                dateMiseAJour: now,
              ),
            );
      }
    });
    return bilanUuid;
  }

  /// Vrai si le bilan porte des **valeurs chiffrées de champs suivis** : sa
  /// suppression ferait perdre des points aux courbes de suivi (confirmation
  /// de suppression, design §10.14).
  Future<bool> aDesValeursSuivies(String bilanUuid) async {
    final lignes = await _db.customSelect(
      'SELECT 1 FROM bilan_valeurs v '
      'JOIN bilans b ON b.uuid = v.bilan_uuid '
      'JOIN traitement_champs_bilan c '
      '  ON c.traitement_uuid = b.traitement_uuid '
      ' AND c.lignee_uuid = v.lignee_uuid '
      'WHERE v.bilan_uuid = ? AND c.suivi = 1 '
      '  AND (v.valeur_num IS NOT NULL OR v.type_valeur = \'score\') '
      'LIMIT 1',
      variables: [Variable<String>(bilanUuid)],
    ).get();
    return lignes.isNotEmpty;
  }

  /// Supprime un bilan (R7.19, design §10.14), par exemple pour corriger un
  /// mauvais choix de modèle. **Irréversible.**
  ///
  /// Une transaction supprime le bilan (la cascade retire valeurs et liens de
  /// tags), puis les **lignées orphelines** du traitement : celles de ce bilan
  /// qu'aucun autre agencement du traitement ne cite et qui n'ont aucune
  /// valeur de suivi hors bilan. Les autres agencements sont décodés en Dart
  /// (exact) ; si l'un d'eux est illisible, aucune lignée n'est supprimée
  /// (prudence : on ne sait pas ce qu'il cite).
  ///
  /// Après la transaction, les fichiers média cités par le bilan sont
  /// supprimés **seulement s'ils ne sont plus cités par aucune autre valeur**
  /// (une copie de bilan partage les mêmes fichiers). Retourne `false` si le
  /// bilan n'existait pas.
  Future<bool> supprimer(String bilanUuid) async {
    final medias = await idsMedias(bilanUuid);
    final supprime = await _supprimerEnBase(bilanUuid);
    if (supprime) await supprimerMediasOrphelins(medias);
    return supprime;
  }

  // ── Médias partagés (design §10.9, §10.14) ────────────────────────────────

  /// `id` des médias cités par les valeurs du bilan.
  Future<Set<String>> idsMedias(String bilanUuid) async {
    final lignes = await (_db.select(_db.bilanValeurs)
          ..where((v) =>
              v.bilanUuid.equals(bilanUuid) & v.typeValeur.equals('medias')))
        .get();
    return {
      for (final l in lignes)
        if (ValeurChamp.depuis(
                typeValeur: l.typeValeur,
                valeurNum: l.valeurNum,
                valeurData: l.valeurData)
            case ValeurMedias(:final medias))
          for (final m in medias) m.id,
    };
  }

  /// `id` des médias cités par tous les bilans d'un traitement. À relever
  /// **avant** de supprimer le traitement (la cascade SQL retire les valeurs).
  Future<Set<String>> idsMediasDuTraitement(String traitementUuid) =>
      _idsMediasDepuis(
        'JOIN bilans b ON b.uuid = v.bilan_uuid '
        'WHERE b.traitement_uuid = ?',
        traitementUuid,
      );

  /// `id` des médias cités par tous les bilans d'un patient, à relever avant
  /// sa suppression.
  Future<Set<String>> idsMediasDuPatient(String patientUuid) =>
      _idsMediasDepuis(
        'JOIN bilans b ON b.uuid = v.bilan_uuid '
        'JOIN traitements t ON t.uuid = b.traitement_uuid '
        'WHERE t.patient_uuid = ?',
        patientUuid,
      );

  Future<Set<String>> _idsMediasDepuis(String jointure, String uuid) async {
    final lignes = await _db.customSelect(
      'SELECT v.type_valeur AS t, v.valeur_num AS n, v.valeur_data AS d '
      'FROM bilan_valeurs v $jointure AND v.type_valeur = \'medias\'',
      variables: [Variable<String>(uuid)],
    ).get();
    return {
      for (final l in lignes)
        if (ValeurChamp.depuis(
                typeValeur: l.read<String>('t'),
                valeurNum: l.read<double?>('n'),
                valeurData: l.read<String?>('d'))
            case ValeurMedias(:final medias))
          for (final m in medias) m.id,
    };
  }

  /// Vrai si au moins une valeur de bilan cite encore le média [id].
  Future<bool> mediaEstReference(String id) async {
    final lignes = await _db.customSelect(
      'SELECT 1 FROM bilan_valeurs '
      'WHERE type_valeur = \'medias\' AND instr(valeur_data, ?) > 0 LIMIT 1',
      variables: [Variable<String>('"id":"$id"')],
    ).get();
    return lignes.isNotEmpty;
  }

  /// Supprime le fichier de chaque média de [ids] qu'aucune valeur ne cite
  /// plus ; les autres sont conservés. Sans service média, ne fait rien. Une
  /// erreur de suppression d'un fichier n'interrompt pas les suivants.
  Future<void> supprimerMediasOrphelins(Iterable<String> ids) async {
    final media = _media;
    if (media == null) return;
    for (final id in ids) {
      try {
        if (!await mediaEstReference(id)) await media.deleteRelative(cheminMedia(id));
      } catch (_) {
        // Fichier orphelin résiduel : sans conséquence pour les données.
      }
    }
  }

  /// Chemin relatif (sans extension) d'un média de bilan.
  static String cheminMedia(String id) => 'bilans/$id';

  Future<bool> _supprimerEnBase(String bilanUuid) async {
    return _db.transaction(() async {
      final bilan = await (_db.select(_db.bilans)
            ..where((b) => b.uuid.equals(bilanUuid)))
          .getSingleOrNull();
      if (bilan == null) return false;

      Set<String>? citees;
      try {
        citees = AgencementBilan.decode(bilan.agencementSnapshot).lignees;
      } on AgencementIllisibleException {
        citees = null; // rien à retirer de façon sûre
      }

      await (_db.delete(_db.bilans)..where((b) => b.uuid.equals(bilanUuid)))
          .go();
      if (citees == null || citees.isEmpty) return true;

      // Lignées encore citées par un autre bilan du traitement.
      final autres = await (_db.select(_db.bilans)
            ..where((b) => b.traitementUuid.equals(bilan.traitementUuid)))
          .get();
      final encoreCitees = <String>{};
      for (final b in autres) {
        try {
          encoreCitees
              .addAll(AgencementBilan.decode(b.agencementSnapshot).lignees);
        } on AgencementIllisibleException {
          return true; // agencement illisible : on ne supprime aucune lignée
        }
      }

      // Lignées portant des valeurs de suivi hors bilan (Phase 2c).
      final suivies = {
        for (final r in await _db.customSelect(
          'SELECT DISTINCT v.lignee_uuid AS l FROM suivi_valeurs v '
          'JOIN sessions_suivi s ON s.uuid = v.session_suivi_uuid '
          'WHERE s.traitement_uuid = ?',
          variables: [Variable<String>(bilan.traitementUuid)],
        ).get())
          r.read<String>('l'),
      };

      final orphelines = citees.difference(encoreCitees).difference(suivies);
      if (orphelines.isNotEmpty) {
        await (_db.delete(_db.traitementChampsBilan)
              ..where((c) =>
                  c.traitementUuid.equals(bilan.traitementUuid) &
                  c.ligneeUuid.isIn(orphelines)))
            .go();
      }
      return true;
    });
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
      valeurs: ref.watch(valeurBilanRepositoryProvider),
      media: ref.watch(mediaServiceProvider));
});

/// Bilans d'un traitement (par `uuid`), le plus récent d'abord.
final bilansParTraitementProvider =
    StreamProvider.family<List<Bilan>, String>((ref, traitementUuid) {
  return ref.watch(bilanRepositoryProvider).watchParTraitement(traitementUuid);
});
