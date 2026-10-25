import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';
import '../../../../core/database/app_database.dart';

/// Un traitement avec ses tags résolus.
class TraitementAvecTags {
  const TraitementAvecTags({required this.traitement, required this.tags});
  final Traitement traitement;
  final List<TraitementTag> tags;
}

/// Repository CRUD pour les traitements et leurs liens avec les tags.
class TraitementRepository {
  TraitementRepository(this._db);

  final AppDatabase _db;
  static const _uuid = Uuid();

  // ── Lecture ──────────────────────────────────────────────────────────────

  /// Stream des traitements d'un patient, avec leurs tags, triés par date
  /// de début décroissante (plus récent en premier).
  Stream<List<TraitementAvecTags>> watchByPatient(int patientId) {
    final query = _db.select(_db.traitements)
      ..where((t) => t.patientId.equals(patientId))
      ..orderBy([(t) => OrderingTerm.desc(t.dateDebut)]);

    return query.watch().asyncMap((traitements) async {
      final result = <TraitementAvecTags>[];
      for (final t in traitements) {
        final tags = await _tagsForTraitement(t.id);
        result.add(TraitementAvecTags(traitement: t, tags: tags));
      }
      return result;
    });
  }

  Stream<Traitement?> watchById(int id) =>
      (_db.select(_db.traitements)..where((t) => t.id.equals(id)))
          .watchSingleOrNull();

  Future<List<TraitementTag>> _tagsForTraitement(int traitementId) {
    final query = _db.select(_db.traitementTags).join([
      innerJoin(
        _db.traitementTagLiens,
        _db.traitementTagLiens.tagId.equalsExp(_db.traitementTags.id),
      ),
    ])
      ..where(_db.traitementTagLiens.traitementId.equals(traitementId));
    return query
        .map((row) => row.readTable(_db.traitementTags))
        .get();
  }

  Stream<List<TraitementTag>> watchTagsForTraitement(int traitementId) {
    final query = _db.select(_db.traitementTags).join([
      innerJoin(
        _db.traitementTagLiens,
        _db.traitementTagLiens.tagId.equalsExp(_db.traitementTags.id),
      ),
    ])
      ..where(_db.traitementTagLiens.traitementId.equals(traitementId));
    return query.map((row) => row.readTable(_db.traitementTags)).watch();
  }

  // ── Écriture ─────────────────────────────────────────────────────────────

  Future<int> create({
    required int patientId,
    required String titre,
    List<int> tagIds = const [],
  }) async {
    final now = DateTime.now();
    return _db.transaction(() async {
      final id = await _db.into(_db.traitements).insert(
            TraitementsCompanion.insert(
              uuid: _uuid.v4(),
              patientId: patientId,
              titre: titre.trim(),
              dateDebut: now,
              dateCreation: now,
              dateMiseAJour: now,
            ),
          );
      for (final tagId in tagIds) {
        await _db.into(_db.traitementTagLiens).insert(
              TraitementTagLiensCompanion.insert(
                traitementId: id,
                tagId: tagId,
              ),
            );
      }
      return id;
    });
  }

  Future<void> updateTraitement(Traitement t, {List<int>? tagIds}) async {
    await _db.update(_db.traitements).replace(
          t.copyWith(dateMiseAJour: DateTime.now()),
        );
    if (tagIds != null) await _setTags(t.id, tagIds);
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

  Future<int> delete(int id) =>
      (_db.delete(_db.traitements)..where((t) => t.id.equals(id))).go();

  /// Remplace l'ensemble des tags d'un traitement.
  Future<void> _setTags(int traitementId, List<int> tagIds) async {
    await _db.transaction(() async {
      await (_db.delete(_db.traitementTagLiens)
            ..where((l) => l.traitementId.equals(traitementId)))
          .go();
      for (final tagId in tagIds) {
        await _db.into(_db.traitementTagLiens).insert(
              TraitementTagLiensCompanion.insert(
                traitementId: traitementId,
                tagId: tagId,
              ),
            );
      }
    });
  }
}

// ── Providers ────────────────────────────────────────────────────────────────

final traitementRepositoryProvider = Provider<TraitementRepository>((ref) {
  return TraitementRepository(ref.watch(appDatabaseProvider));
});

final traitementsByPatientProvider =
    StreamProvider.family<List<TraitementAvecTags>, int>((ref, patientId) {
  return ref.watch(traitementRepositoryProvider).watchByPatient(patientId);
});

final traitementByIdProvider =
    StreamProvider.family<Traitement?, int>((ref, id) {
  return ref.watch(traitementRepositoryProvider).watchById(id);
});

/// Tags associés à un traitement donné.
final tagsForTraitementProvider =
    StreamProvider.family<List<TraitementTag>, int>((ref, traitementId) {
  return ref
      .watch(traitementRepositoryProvider)
      .watchTagsForTraitement(traitementId);
});
