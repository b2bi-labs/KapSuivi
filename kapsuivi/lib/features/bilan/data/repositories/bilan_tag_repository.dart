import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';
import '../../../../core/database/app_database.dart';

/// Repository des **tags de bilan** (R7.8, R7.20, design §10.13) : librairie
/// distincte des tags de traitement, et liens bilan ↔ tag **par `uuid`**.
///
/// Les tags et leurs liens sont sync-ready : `uuid`, `dateCreation` et
/// `dateMiseAJour` sont renseignés à l'insertion. Supprimer un tag supprime
/// ses liens (cascade SQL, `PRAGMA foreign_keys` actif).
class BilanTagRepository {
  BilanTagRepository(this._db);

  final AppDatabase _db;
  static const _uuid = Uuid();

  // ── Librairie ─────────────────────────────────────────────────────────────

  Stream<List<BilanTag>> watchAll() => (_db.select(_db.bilanTags)
        ..orderBy([(t) => OrderingTerm.asc(t.nom)]))
      .watch();

  Future<List<BilanTag>> getAll() => (_db.select(_db.bilanTags)
        ..orderBy([(t) => OrderingTerm.asc(t.nom)]))
      .get();

  /// Crée un tag. Retourne son `uuid`.
  Future<String> creer({required String nom, required int couleur}) async {
    final uuid = _uuid.v4();
    final now = DateTime.now();
    await _db.into(_db.bilanTags).insert(BilanTagsCompanion.insert(
          uuid: uuid,
          nom: nom.trim(),
          couleur: couleur,
          dateCreation: now,
          dateMiseAJour: now,
        ));
    return uuid;
  }

  Future<void> modifier(String uuid,
      {required String nom, required int couleur}) async {
    await (_db.update(_db.bilanTags)..where((t) => t.uuid.equals(uuid))).write(
      BilanTagsCompanion(
        nom: Value(nom.trim()),
        couleur: Value(couleur),
        dateMiseAJour: Value(DateTime.now()),
      ),
    );
  }

  /// Supprime le tag ; ses liens disparaissent de tous les bilans (cascade).
  Future<void> supprimer(String uuid) =>
      (_db.delete(_db.bilanTags)..where((t) => t.uuid.equals(uuid))).go();

  // ── Liens ─────────────────────────────────────────────────────────────────

  /// Tags d'un bilan, par nom.
  Stream<List<BilanTag>> watchTagsDuBilan(String bilanUuid) {
    final requete = _db.select(_db.bilanTags).join([
      innerJoin(
        _db.bilanTagLiens,
        _db.bilanTagLiens.tagUuid.equalsExp(_db.bilanTags.uuid),
      ),
    ])
      ..where(_db.bilanTagLiens.bilanUuid.equals(bilanUuid))
      ..orderBy([OrderingTerm.asc(_db.bilanTags.nom)]);
    return requete.map((r) => r.readTable(_db.bilanTags)).watch();
  }

  /// Applique ou retire le tag [tagUuid] sur le bilan, **immédiatement**
  /// (R7.20). Idempotent : appliquer deux fois ne crée qu'un lien.
  Future<void> definirLien(
    String bilanUuid,
    String tagUuid, {
    required bool applique,
  }) async {
    if (!applique) {
      await (_db.delete(_db.bilanTagLiens)
            ..where((l) =>
                l.bilanUuid.equals(bilanUuid) & l.tagUuid.equals(tagUuid)))
          .go();
      return;
    }
    final now = DateTime.now();
    await _db.into(_db.bilanTagLiens).insert(
          BilanTagLiensCompanion.insert(
            uuid: _uuid.v4(),
            bilanUuid: bilanUuid,
            tagUuid: tagUuid,
            dateCreation: now,
            dateMiseAJour: now,
          ),
          mode: InsertMode.insertOrIgnore,
        );
  }
}

final bilanTagRepositoryProvider = Provider<BilanTagRepository>((ref) {
  return BilanTagRepository(ref.watch(appDatabaseProvider));
});

/// Librairie des tags de bilan, par nom.
final bilanTagsProvider = StreamProvider<List<BilanTag>>((ref) {
  return ref.watch(bilanTagRepositoryProvider).watchAll();
});

/// Tags appliqués à un bilan (par `uuid`).
final tagsDuBilanProvider =
    StreamProvider.family<List<BilanTag>, String>((ref, bilanUuid) {
  return ref.watch(bilanTagRepositoryProvider).watchTagsDuBilan(bilanUuid);
});
