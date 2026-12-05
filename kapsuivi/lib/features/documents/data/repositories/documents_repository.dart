import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/database/app_database.dart';
import '../../../../core/utils/text_utils.dart';
import '../../../bilan/data/models/statut_bilan.dart';
import '../models/filtre_documents.dart';
import '../models/type_document.dart';

/// Une ligne de la liste des documents : un bilan avec son contexte (patient,
/// traitement, tags). Les `id` locaux ne servent qu'à construire les routes
/// existantes (`/patients/:id/traitements/:id/bilans/:uuid`).
class LigneDocument {
  const LigneDocument({
    required this.type,
    required this.bilanId,
    required this.bilanUuid,
    required this.titre,
    required this.date,
    required this.statut,
    required this.traitementId,
    required this.traitementUuid,
    required this.traitementTitre,
    required this.traitementActif,
    required this.patientId,
    required this.patientNom,
    required this.patientPrenom,
    this.tags = const [],
  });

  final TypeDocument type;
  final int bilanId;
  final String bilanUuid;
  final String titre;
  final DateTime date;
  final StatutBilan statut;

  final int traitementId;
  final String traitementUuid;
  final String traitementTitre;
  final bool traitementActif;

  final int patientId;
  final String patientNom;
  final String patientPrenom;

  /// Tags du bilan, par nom.
  final List<BilanTag> tags;

  /// « NOM Prénom », comme la liste des patients.
  String get patientAffichage => '$patientNom $patientPrenom';

  LigneDocument avecTags(List<BilanTag> tags) => LigneDocument(
        type: type,
        bilanId: bilanId,
        bilanUuid: bilanUuid,
        titre: titre,
        date: date,
        statut: statut,
        traitementId: traitementId,
        traitementUuid: traitementUuid,
        traitementTitre: traitementTitre,
        traitementActif: traitementActif,
        patientId: patientId,
        patientNom: patientNom,
        patientPrenom: patientPrenom,
        tags: tags,
      );
}

/// Lecture filtrée des documents (spec `documents`, R2 et R3). Lecture seule.
///
/// Tous les critères sauf le nom sont appliqués en SQL ; le **nom** (titre du
/// bilan, insensible à la casse et aux accents) et le **tri** le sont en Dart
/// sur les lignes déjà réduites. Les documents des patients **archivés** sont
/// toujours exclus. Un tag cité par le filtre mais supprimé de la librairie
/// est ignoré.
class DocumentsRepository {
  DocumentsRepository(this._db, {DateTime Function()? maintenant})
      : _maintenant = maintenant ?? DateTime.now;

  final AppDatabase _db;
  final DateTime Function() _maintenant;

  Set<ResultSetImplementation> get _lues => {
        _db.bilans,
        _db.traitements,
        _db.patients,
        _db.bilanTagLiens,
        _db.bilanTags,
        _db.traitementTagLiens,
        _db.traitementTags,
      };

  /// Documents correspondant au filtre, mis à jour à chaque changement.
  Stream<List<LigneDocument>> watch(FiltreDocuments filtre) {
    final requete = _construire(filtre);
    if (requete == null) return Stream.value(const []);
    return _db
        .customSelect(requete.sql,
            variables: requete.variables, readsFrom: _lues)
        .watch()
        .asyncMap((rows) => _traiter(rows, filtre));
  }

  /// Lecture unique (tests, usages ponctuels).
  Future<List<LigneDocument>> lire(FiltreDocuments filtre) async {
    final requete = _construire(filtre);
    if (requete == null) return const [];
    final rows = await _db
        .customSelect(requete.sql,
            variables: requete.variables, readsFrom: _lues)
        .get();
    return _traiter(rows, filtre);
  }

  // ── Construction de la requête ────────────────────────────────────────────

  /// `null` si le filtre ne peut rien retourner (type sans document).
  ({String sql, List<Variable> variables})? _construire(FiltreDocuments f) {
    if (f.types.isNotEmpty && !f.types.contains(TypeDocument.bilan)) {
      return null;
    }
    final where = <String>['p.archive = 0'];
    final vars = <Variable>[];

    if (f.statuts.isNotEmpty) {
      where.add('b.statut IN (${_marques(f.statuts.length)})');
      vars.addAll(f.statuts.map((s) => Variable<String>(s.code)));
    }

    final periode = f.periode;
    if (periode != null && !periode.estVide) {
      final bornes = periode.resoudre(_maintenant());
      if (bornes.debut != null) {
        where.add('b.date >= ?');
        vars.add(Variable<DateTime>(bornes.debut!));
      }
      if (bornes.finExclue != null) {
        where.add('b.date < ?');
        vars.add(Variable<DateTime>(bornes.finExclue!));
      }
    }

    switch (f.etatTraitement) {
      case EtatTraitement.actif:
        where.add('t.date_fin IS NULL');
      case EtatTraitement.cloture:
        where.add('t.date_fin IS NOT NULL');
      case EtatTraitement.tous:
        break;
    }

    _ajouterTags(
      where,
      vars,
      tags: f.tagsDocument,
      mode: f.modeTagsDocument,
      sans: f.sansTagDocument,
      tableTags: 'bilan_tags',
      tableLiens: 'bilan_tag_liens',
      colonneLien: 'bilan_uuid',
      cleParent: 'b.uuid',
    );
    _ajouterTags(
      where,
      vars,
      tags: f.tagsTraitement,
      mode: f.modeTagsTraitement,
      sans: f.sansTagTraitement,
      tableTags: 'traitement_tags',
      tableLiens: 'traitement_tag_liens',
      colonneLien: 'traitement_uuid',
      cleParent: 't.uuid',
    );

    final sql = '''
SELECT b.id AS bilan_id, b.uuid AS bilan_uuid, b.titre AS bilan_titre,
       b.date AS bilan_date, b.statut AS bilan_statut,
       t.id AS traitement_id, t.uuid AS traitement_uuid,
       t.titre AS traitement_titre, t.date_fin AS traitement_date_fin,
       p.id AS patient_id, p.nom AS patient_nom, p.prenom AS patient_prenom
  FROM bilans b
  JOIN traitements t ON t.uuid = b.traitement_uuid
  JOIN patients p ON p.uuid = t.patient_uuid
 WHERE ${where.join(' AND ')}
''';
    return (sql: sql, variables: vars);
  }

  static String _marques(int n) => List.filled(n, '?').join(', ');

  /// Critère de tags. Un tag supprimé de la librairie est ignoré : s'il ne
  /// reste aucun tag existant dans la sélection, le critère est inactif.
  /// « Sans tag » exclut la sélection de tags.
  void _ajouterTags(
    List<String> where,
    List<Variable> vars, {
    required Set<String> tags,
    required ModeTags mode,
    required bool sans,
    required String tableTags,
    required String tableLiens,
    required String colonneLien,
    required String cleParent,
  }) {
    if (sans) {
      where.add('NOT EXISTS (SELECT 1 FROM $tableLiens l '
          'WHERE l.$colonneLien = $cleParent)');
      return;
    }
    if (tags.isEmpty) return;
    final marques = _marques(tags.length);
    final existants =
        '(SELECT COUNT(*) FROM $tableTags WHERE uuid IN ($marques))';
    if (mode == ModeTags.tous) {
      where.add('(SELECT COUNT(DISTINCT l.tag_uuid) FROM $tableLiens l '
          'WHERE l.$colonneLien = $cleParent AND l.tag_uuid IN ($marques)) '
          '= $existants');
      vars
        ..addAll(tags.map((t) => Variable<String>(t)))
        ..addAll(tags.map((t) => Variable<String>(t)));
    } else {
      where.add('($existants = 0 OR EXISTS (SELECT 1 FROM $tableLiens l '
          'WHERE l.$colonneLien = $cleParent AND l.tag_uuid IN ($marques)))');
      vars
        ..addAll(tags.map((t) => Variable<String>(t)))
        ..addAll(tags.map((t) => Variable<String>(t)));
    }
  }

  // ── Traitement du résultat ────────────────────────────────────────────────

  Future<List<LigneDocument>> _traiter(
      List<QueryRow> rows, FiltreDocuments f) async {
    var lignes = [
      for (final r in rows)
        LigneDocument(
          type: TypeDocument.bilan,
          bilanId: r.read<int>('bilan_id'),
          bilanUuid: r.read<String>('bilan_uuid'),
          titre: r.read<String>('bilan_titre'),
          date: r.read<DateTime>('bilan_date'),
          statut: StatutBilan.fromCode(r.read<String>('bilan_statut')),
          traitementId: r.read<int>('traitement_id'),
          traitementUuid: r.read<String>('traitement_uuid'),
          traitementTitre: r.read<String>('traitement_titre'),
          traitementActif: r.readNullable<DateTime>('traitement_date_fin') ==
              null,
          patientId: r.read<int>('patient_id'),
          patientNom: r.read<String>('patient_nom'),
          patientPrenom: r.read<String>('patient_prenom'),
        ),
    ];

    final nom = f.nom.trim();
    if (nom.isNotEmpty) {
      lignes = [
        for (final l in lignes)
          if (TextUtils.correspond(l.titre, nom)) l,
      ];
    }

    _trier(lignes, f);
    return _attacherTags(lignes);
  }

  static void _trier(List<LigneDocument> lignes, FiltreDocuments f) {
    final cles = <String, String>{};
    String cle(LigneDocument l) => cles.putIfAbsent(
        l.bilanUuid,
        () => switch (f.tri) {
              TriDocuments.titre => TextUtils.normaliserRecherche(l.titre),
              TriDocuments.patient => TextUtils.normaliserRecherche(
                  '${l.patientNom} ${l.patientPrenom}'),
              TriDocuments.date => '',
            });

    lignes.sort((a, b) {
      var c = f.tri == TriDocuments.date
          ? a.date.compareTo(b.date)
          : cle(a).compareTo(cle(b));
      if (f.decroissant) c = -c;
      if (c != 0) return c;
      c = TextUtils.normaliserRecherche(a.titre)
          .compareTo(TextUtils.normaliserRecherche(b.titre));
      return c != 0 ? c : a.bilanId.compareTo(b.bilanId);
    });
  }

  /// Tags de tous les bilans en une requête, rattachés par `uuid` de bilan.
  Future<List<LigneDocument>> _attacherTags(List<LigneDocument> lignes) async {
    if (lignes.isEmpty) return lignes;
    final liens = await _db.customSelect(
      'SELECT l.bilan_uuid AS bilan_uuid, g.uuid AS tag_uuid '
      'FROM bilan_tag_liens l JOIN bilan_tags g ON g.uuid = l.tag_uuid',
      readsFrom: {_db.bilanTagLiens, _db.bilanTags},
    ).get();
    if (liens.isEmpty) return lignes;

    final tags = {for (final t in await _db.select(_db.bilanTags).get()) t.uuid: t};
    final parBilan = <String, List<BilanTag>>{};
    for (final r in liens) {
      final tag = tags[r.read<String>('tag_uuid')];
      if (tag != null) {
        (parBilan[r.read<String>('bilan_uuid')] ??= []).add(tag);
      }
    }
    for (final l in parBilan.values) {
      l.sort((a, b) => TextUtils.normaliserRecherche(a.nom)
          .compareTo(TextUtils.normaliserRecherche(b.nom)));
    }
    return [
      for (final l in lignes)
        parBilan[l.bilanUuid] == null ? l : l.avecTags(parBilan[l.bilanUuid]!),
    ];
  }
}

final documentsRepositoryProvider = Provider<DocumentsRepository>((ref) {
  return DocumentsRepository(ref.watch(appDatabaseProvider));
});
