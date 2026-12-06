import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';
import '../../../../core/database/app_database.dart';
import '../../../bilan/data/repositories/bilan_repository.dart';
import '../models/choix_export_pdf.dart';
import 'suivi_repository.dart';

/// Un traitement avec ses tags résolus.
class TraitementAvecTags {
  const TraitementAvecTags({required this.traitement, required this.tags});
  final Traitement traitement;
  final List<TraitementTag> tags;
}

/// Repository CRUD pour les traitements et leurs liens avec les tags.
class TraitementRepository {
  TraitementRepository(this._db,
      {BilanRepository? bilans, SuiviRepository? suivi})
      // ignore: prefer_initializing_formals
      : _bilans = bilans,
        _suivi = suivi;

  final AppDatabase _db;
  final BilanRepository? _bilans;
  final SuiviRepository? _suivi;
  static const _uuid = Uuid();

  // ── Lecture ──────────────────────────────────────────────────────────────

  /// Stream des traitements d'un patient (identifié par son uuid), avec leurs
  /// tags, triés par date de début décroissante (plus récent en premier).
  Stream<List<TraitementAvecTags>> watchByPatient(String patientUuid) {
    final query = _db.select(_db.traitements)
      ..where((t) => t.patientUuid.equals(patientUuid))
      ..orderBy([(t) => OrderingTerm.desc(t.dateDebut)]);

    return query.watch().asyncMap((traitements) async {
      final result = <TraitementAvecTags>[];
      for (final t in traitements) {
        final tags = await _tagsForTraitement(t.uuid);
        result.add(TraitementAvecTags(traitement: t, tags: tags));
      }
      return result;
    });
  }

  Stream<Traitement?> watchById(int id) =>
      (_db.select(_db.traitements)..where((t) => t.id.equals(id)))
          .watchSingleOrNull();

  Future<List<TraitementTag>> _tagsForTraitement(String traitementUuid) {
    final query = _db.select(_db.traitementTags).join([
      innerJoin(
        _db.traitementTagLiens,
        _db.traitementTagLiens.tagUuid.equalsExp(_db.traitementTags.uuid),
      ),
    ])
      ..where(_db.traitementTagLiens.traitementUuid.equals(traitementUuid));
    return query
        .map((row) => row.readTable(_db.traitementTags))
        .get();
  }

  Stream<List<TraitementTag>> watchTagsForTraitement(String traitementUuid) {
    final query = _db.select(_db.traitementTags).join([
      innerJoin(
        _db.traitementTagLiens,
        _db.traitementTagLiens.tagUuid.equalsExp(_db.traitementTags.uuid),
      ),
    ])
      ..where(_db.traitementTagLiens.traitementUuid.equals(traitementUuid));
    return query.map((row) => row.readTable(_db.traitementTags)).watch();
  }

  // ── Écriture ─────────────────────────────────────────────────────────────

  Future<int> create({
    required String patientUuid,
    required String titre,
    List<String> tagUuids = const [],
  }) async {
    final now = DateTime.now();
    final uuid = _uuid.v4();
    return _db.transaction(() async {
      final id = await _db.into(_db.traitements).insert(
            TraitementsCompanion.insert(
              uuid: uuid,
              patientUuid: patientUuid,
              titre: titre.trim(),
              dateDebut: now,
              dateCreation: now,
              dateMiseAJour: now,
            ),
          );
      for (final tagUuid in tagUuids) {
        await _db.into(_db.traitementTagLiens).insert(
              TraitementTagLiensCompanion.insert(
                traitementUuid: uuid,
                tagUuid: tagUuid,
              ),
            );
      }
      return id;
    });
  }

  Future<void> updateTraitement(Traitement t, {List<String>? tagUuids}) async {
    // Écriture ciblée (pas de `replace`) : l'objet [t] peut être périmé et ne
    // doit pas écraser les choix d'export PDF ni la note du Mémo enregistrés
    // entre-temps (la note passe par [updateNotesLibres]).
    await (_db.update(_db.traitements)..where((x) => x.id.equals(t.id))).write(
      TraitementsCompanion(
        titre: Value(t.titre),
        dateFin: Value(t.dateFin),
        dateMiseAJour: Value(DateTime.now()),
      ),
    );
    if (tagUuids != null) await _setTags(t.uuid, tagUuids);
  }

  /// Enregistre la **note** du traitement (carte Note de l'onglet Mémo) ; un
  /// texte vide efface la note. Écriture ciblée : `dateMiseAJour` suit.
  Future<void> updateNotesLibres(String traitementUuid, String? texte) {
    final t = texte?.trim();
    return (_db.update(_db.traitements)
          ..where((x) => x.uuid.equals(traitementUuid)))
        .write(TraitementsCompanion(
      notesLibres: Value(t == null || t.isEmpty ? null : t),
      dateMiseAJour: Value(DateTime.now()),
    ));
  }

  /// `uuid` du patient du traitement [traitementUuid] ; null s'il n'existe pas.
  Future<String?> patientUuidDe(String traitementUuid) async {
    final t = await (_db.select(_db.traitements)
          ..where((x) => x.uuid.equals(traitementUuid)))
        .getSingleOrNull();
    return t?.patientUuid;
  }

  /// Dernier choix d'export PDF du traitement [traitementUuid] ; `null` si le
  /// traitement n'existe pas.
  Future<ChoixExportPdf?> lireChoixExportPdf(String traitementUuid) async {
    final t = await (_db.select(_db.traitements)
          ..where((x) => x.uuid.equals(traitementUuid)))
        .getSingleOrNull();
    if (t == null) return null;
    return ChoixExportPdf(
      texte: t.exportPdfNote ?? '',
      annexesScores: t.exportPdfAnnexesScores,
      ignorerChampsVides: t.exportPdfIgnorerVides,
    );
  }

  /// Enregistre le choix d'export PDF du traitement (note vide = aucune).
  Future<void> enregistrerChoixExportPdf(
      String traitementUuid, ChoixExportPdf choix) {
    return (_db.update(_db.traitements)
          ..where((x) => x.uuid.equals(traitementUuid)))
        .write(TraitementsCompanion(
      exportPdfNote: Value(choix.texte.isEmpty ? null : choix.texte),
      exportPdfAnnexesScores: Value(choix.annexesScores),
      exportPdfIgnorerVides: Value(choix.ignorerChampsVides),
      dateMiseAJour: Value(DateTime.now()),
    ));
  }

  /// Clôture un traitement (date de fin = maintenant).
  Future<int> cloturer(int id) => (_db.update(_db.traitements)
        ..where((t) => t.id.equals(id)))
      .write(TraitementsCompanion(
        dateFin: Value(DateTime.now()),
        dateMiseAJour: Value(DateTime.now()),
      ));

  /// Réouvre un traitement clôturé.
  Future<int> reouvrir(int id) => (_db.update(_db.traitements)
        ..where((t) => t.id.equals(id)))
      .write(TraitementsCompanion(
        dateFin: const Value(null),
        dateMiseAJour: Value(DateTime.now()),
      ));

  /// Supprime le traitement (cascade SQL : bilans, valeurs, notes de suivi,
  /// liens). Les fichiers média de ses bilans sont supprimés ensuite, sauf ceux
  /// que d'autres bilans citent encore, ainsi que les photos de ses notes de
  /// suivi ; les id sont relevés **avant** la suppression.
  Future<int> delete(int id) async {
    final traitement = await (_db.select(_db.traitements)
          ..where((t) => t.id.equals(id)))
        .getSingleOrNull();
    final medias = traitement == null
        ? <String>{}
        : await _bilans?.idsMediasDuTraitement(traitement.uuid) ?? <String>{};
    final photos = traitement == null
        ? <String>{}
        : await _suivi?.idsPhotosDuTraitement(traitement.uuid) ?? <String>{};
    final supprimes =
        await (_db.delete(_db.traitements)..where((t) => t.id.equals(id))).go();
    if (supprimes > 0) {
      await _bilans?.supprimerMediasOrphelins(medias);
      await _suivi?.supprimerFichiers(photos);
    }
    return supprimes;
  }

  /// Remplace l'ensemble des tags d'un traitement.
  Future<void> _setTags(String traitementUuid, List<String> tagUuids) async {
    await _db.transaction(() async {
      await (_db.delete(_db.traitementTagLiens)
            ..where((l) => l.traitementUuid.equals(traitementUuid)))
          .go();
      for (final tagUuid in tagUuids) {
        await _db.into(_db.traitementTagLiens).insert(
              TraitementTagLiensCompanion.insert(
                traitementUuid: traitementUuid,
                tagUuid: tagUuid,
              ),
            );
      }
    });
  }
}

// ── Providers ────────────────────────────────────────────────────────────────

final traitementRepositoryProvider = Provider<TraitementRepository>((ref) {
  return TraitementRepository(ref.watch(appDatabaseProvider),
      bilans: ref.watch(bilanRepositoryProvider),
      suivi: ref.watch(suiviRepositoryProvider));
});

final traitementsByPatientProvider =
    StreamProvider.family<List<TraitementAvecTags>, String>((ref, patientUuid) {
  return ref.watch(traitementRepositoryProvider).watchByPatient(patientUuid);
});

final traitementByIdProvider =
    StreamProvider.family<Traitement?, int>((ref, id) {
  return ref.watch(traitementRepositoryProvider).watchById(id);
});

/// Tags associés à un traitement donné.
final tagsForTraitementProvider =
    StreamProvider.family<List<TraitementTag>, String>((ref, traitementUuid) {
  return ref
      .watch(traitementRepositoryProvider)
      .watchTagsForTraitement(traitementUuid);
});
