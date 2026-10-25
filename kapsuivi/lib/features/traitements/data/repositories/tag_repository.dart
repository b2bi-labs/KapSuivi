import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';
import '../../../../core/database/app_database.dart';

/// Repository CRUD pour les tags de traitement.
class TagRepository {
  TagRepository(this._db);

  final AppDatabase _db;
  static const _uuid = Uuid();

  Stream<List<TraitementTag>> watchAll() {
    return (_db.select(_db.traitementTags)
          ..orderBy([(t) => OrderingTerm.asc(t.nom)]))
        .watch();
  }

  Future<List<TraitementTag>> getAll() {
    return (_db.select(_db.traitementTags)
          ..orderBy([(t) => OrderingTerm.asc(t.nom)]))
        .get();
  }

  Future<int> create({required String nom, required int couleur}) {
    return _db.into(_db.traitementTags).insert(
          TraitementTagsCompanion.insert(
            uuid: _uuid.v4(),
            nom: nom.trim(),
            couleur: couleur,
            dateCreation: DateTime.now(),
          ),
        );
  }

  Future<bool> update(TraitementTag tag) =>
      _db.update(_db.traitementTags).replace(tag);

  Future<int> delete(int id) =>
      (_db.delete(_db.traitementTags)..where((t) => t.id.equals(id))).go();
}

final tagRepositoryProvider = Provider<TagRepository>((ref) {
  return TagRepository(ref.watch(appDatabaseProvider));
});

final tagsStreamProvider = StreamProvider<List<TraitementTag>>((ref) {
  return ref.watch(tagRepositoryProvider).watchAll();
});
