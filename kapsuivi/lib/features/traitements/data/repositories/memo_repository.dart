import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';
import '../../../../core/database/app_database.dart';
import '../../../bilan/data/models/definition_champ.dart';
import '../../../bilan/data/models/valeur_champ.dart';

/// Dernière valeur connue d'une lignée marquée mémo (carte « Bilan mémo »).
class LigneBilanMemo {
  const LigneBilanMemo({
    required this.definition,
    required this.valeur,
    required this.date,
    required this.origine,
    required this.sourceUuid,
  });

  final DefinitionChamp definition;
  final ValeurChamp valeur;

  /// Date de la valeur : date du bilan, ou date de la session de suivi.
  final DateTime date;

  /// `bilan` ou `suivi` (prise de valeur hors bilan).
  final String origine;

  /// `uuid` du bilan ou de la session de suivi.
  final String sourceUuid;

  bool get depuisBilan => origine == 'bilan';
}

/// Lecture et écriture du **mémo** d'un traitement (spec `memo-suivi`, design
/// §3.1). La note libre passe par `TraitementRepository.updateNotesLibres`.
class MemoRepository {
  MemoRepository(this._db);

  final AppDatabase _db;
  static const _uuid = Uuid();

  // ── Champs de la fiche patient ───────────────────────────────────────────

  /// Clés des champs patient **actifs** pour ce traitement (R2.1).
  Stream<Set<String>> watchChampsPatientMemo(String traitementUuid) {
    final requete = _db.select(_db.traitementMemoPatient)
      ..where((m) =>
          m.traitementUuid.equals(traitementUuid) & m.actif.equals(true));
    return requete.watch().map((l) => {for (final m in l) m.champPatient});
  }

  /// Marque ou démarque un champ patient. **Upsert** : la ligne est créée si
  /// absente, sinon son `actif` et sa `dateMiseAJour` sont mis à jour ; elle
  /// n'est jamais supprimée (design §2.1). Aucune donnée du patient n'est
  /// touchée (R2.3).
  Future<void> basculerChampPatientMemo(
      String traitementUuid, String champPatient, bool actif) async {
    final maintenant = DateTime.now();
    await _db.transaction(() async {
      final existante = await (_db.select(_db.traitementMemoPatient)
            ..where((m) =>
                m.traitementUuid.equals(traitementUuid) &
                m.champPatient.equals(champPatient)))
          .getSingleOrNull();
      if (existante == null) {
        await _db.into(_db.traitementMemoPatient).insert(
              TraitementMemoPatientCompanion.insert(
                uuid: _uuid.v4(),
                traitementUuid: traitementUuid,
                champPatient: champPatient,
                actif: Value(actif),
                dateCreation: maintenant,
                dateMiseAJour: maintenant,
              ),
            );
      } else if (existante.actif != actif) {
        await (_db.update(_db.traitementMemoPatient)
              ..where((m) => m.id.equals(existante.id)))
            .write(TraitementMemoPatientCompanion(
          actif: Value(actif),
          dateMiseAJour: Value(maintenant),
        ));
      }
    });
  }

  // ── Bilan mémo ───────────────────────────────────────────────────────────

  /// Dernière valeur de chaque lignée **mémo** du traitement, toutes sources
  /// confondues : valeur de bilan et prise hors bilan (R6.1, R6.2). La plus
  /// récente par date de valeur l'emporte ; à date égale, celle dont
  /// `dateMiseAJour` est la plus récente (R6.3). Seules les lignées ayant une
  /// valeur sont renvoyées, dans l'ordre de création des lignées.
  ///
  /// Lecture directe de `bilan_valeurs` et `suivi_valeurs` : la vue
  /// `v_valeurs_indicateur` ne réexpose ni `valeur_data` ni `date_mise_a_jour`.
  Stream<List<LigneBilanMemo>> watchBilanMemo(String traitementUuid) {
    return _requeteBilanMemo(traitementUuid)
        .watch()
        .map(_versLignesBilanMemo);
  }

  Future<List<LigneBilanMemo>> lireBilanMemo(String traitementUuid) async =>
      _versLignesBilanMemo(await _requeteBilanMemo(traitementUuid).get());

  Selectable<QueryRow> _requeteBilanMemo(String traitementUuid) {
    return _db.customSelect(
      '''
WITH valeurs AS (
  SELECT v.lignee_uuid AS lignee_uuid, b.date AS date_valeur,
         v.date_mise_a_jour AS date_maj, v.type_valeur AS type_valeur,
         v.valeur_num AS valeur_num, v.valeur_data AS valeur_data,
         'bilan' AS origine, b.uuid AS source_uuid
    FROM bilan_valeurs v JOIN bilans b ON b.uuid = v.bilan_uuid
   WHERE b.traitement_uuid = ?1
  UNION ALL
  SELECT v.lignee_uuid, s.date_suivi, v.date_mise_a_jour, v.type_valeur,
         v.valeur_num, v.valeur_data, 'suivi', s.uuid
    FROM suivi_valeurs v JOIN sessions_suivi s ON s.uuid = v.session_suivi_uuid
   WHERE s.traitement_uuid = ?1
),
renseignees AS (
  SELECT * FROM valeurs
   WHERE valeur_num IS NOT NULL OR valeur_data IS NOT NULL
),
dernieres AS (
  SELECT r.*, ROW_NUMBER() OVER (
           PARTITION BY r.lignee_uuid
           ORDER BY r.date_valeur DESC, r.date_maj DESC) AS rang
    FROM renseignees r
)
SELECT t.lignee_uuid AS lignee_uuid, t.libelle AS libelle, t.type AS type,
       t.params_rendu AS params_rendu,
       t.definition_score_figee AS definition_score_figee,
       t.suivi AS suivi, t.memo AS memo,
       d.origine AS origine, d.source_uuid AS source_uuid,
       d.date_valeur AS date_valeur, d.type_valeur AS type_valeur,
       d.valeur_num AS valeur_num, d.valeur_data AS valeur_data
  FROM traitement_champs_bilan t
  JOIN dernieres d ON d.lignee_uuid = t.lignee_uuid AND d.rang = 1
 WHERE t.traitement_uuid = ?1 AND t.memo = 1
 ORDER BY t.id
''',
      variables: [Variable<String>(traitementUuid)],
      readsFrom: {
        _db.bilanValeurs,
        _db.bilans,
        _db.suiviValeurs,
        _db.sessionsSuivi,
        _db.traitementChampsBilan,
      },
    );
  }

  List<LigneBilanMemo> _versLignesBilanMemo(List<QueryRow> lignes) {
    final resultat = <LigneBilanMemo>[];
    for (final l in lignes) {
      final type = DefinitionChamp.typeDepuisNom(l.read<String>('type'));
      if (type == null) continue; // type inconnu (version future) : ignoré
      final valeur = ValeurChamp.depuis(
        typeValeur: l.read<String>('type_valeur'),
        valeurNum: l.read<double?>('valeur_num'),
        valeurData: l.read<String?>('valeur_data'),
      );
      if (valeur == null || valeur.estVide) continue;
      resultat.add(LigneBilanMemo(
        definition: DefinitionChamp(
          ligneeUuid: l.read<String>('lignee_uuid'),
          type: type,
          libelle: l.read<String>('libelle'),
          params: DefinitionChamp.decoderParams(l.read<String?>('params_rendu')),
          suivi: l.read<bool>('suivi'),
          memo: l.read<bool>('memo'),
          scoreFige: DefinitionChamp.decoderScoreFige(
              l.read<String?>('definition_score_figee')),
        ),
        valeur: valeur,
        date: l.read<DateTime>('date_valeur'),
        origine: l.read<String>('origine'),
        sourceUuid: l.read<String>('source_uuid'),
      ));
    }
    return resultat;
  }
}

// ── Providers ────────────────────────────────────────────────────────────────

final memoRepositoryProvider = Provider<MemoRepository>((ref) {
  return MemoRepository(ref.watch(appDatabaseProvider));
});

/// Clés des champs patient marqués mémo pour un traitement (`uuid`).
final champsPatientMemoProvider =
    StreamProvider.family<Set<String>, String>((ref, traitementUuid) {
  return ref
      .watch(memoRepositoryProvider)
      .watchChampsPatientMemo(traitementUuid);
});

/// Dernières valeurs des champs de bilan marqués mémo d'un traitement (`uuid`).
final bilanMemoProvider =
    StreamProvider.family<List<LigneBilanMemo>, String>((ref, traitementUuid) {
  return ref.watch(memoRepositoryProvider).watchBilanMemo(traitementUuid);
});
