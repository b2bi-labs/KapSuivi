import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';

import '../../../../core/database/app_database.dart';
import '../../../../core/utils/text_utils.dart';
import '../models/filtre_documents.dart';

/// Repository des **requêtes favorites** du module Documents (spec
/// `documents`, R5). Table sync-ready : `uuid`, `dateCreation` et
/// `dateMiseAJour` à chaque écriture.
///
/// La suppression est un `DELETE` physique : **dette D14** (tombstone à poser
/// avant la Phase 3, voir `.kiro/steering/sync-ready.md`).
class RequeteDocumentRepository {
  RequeteDocumentRepository(this._db);

  final AppDatabase _db;
  static const _uuid = Uuid();

  /// Longueur maximale d'un nom de requête (après `trim`).
  static const longueurNomMax = 60;

  /// Requêtes triées par nom (insensible à la casse et aux accents).
  Stream<List<RequeteDocument>> watchAll() =>
      _db.select(_db.requetesDocuments).watch().map(_trier);

  Future<List<RequeteDocument>> getAll() async =>
      _trier(await _db.select(_db.requetesDocuments).get());

  static List<RequeteDocument> _trier(List<RequeteDocument> l) {
    final copie = [...l];
    copie.sort((a, b) {
      final c = TextUtils.normaliserRecherche(a.nom)
          .compareTo(TextUtils.normaliserRecherche(b.nom));
      return c != 0 ? c : a.id.compareTo(b.id);
    });
    return copie;
  }

  /// Crée une requête. Retourne son `uuid`.
  Future<String> creer(String nom, FiltreDocuments filtre) async {
    final uuid = _uuid.v4();
    final now = DateTime.now();
    await _db.into(_db.requetesDocuments).insert(
          RequetesDocumentsCompanion.insert(
            uuid: uuid,
            nom: _nomValide(nom),
            filtre: filtre.encode(),
            dateCreation: now,
            dateMiseAJour: now,
          ),
        );
    return uuid;
  }

  /// Remplace le filtre (et le tri) d'une requête, en gardant son nom.
  Future<void> remplacerFiltre(String uuid, FiltreDocuments filtre) =>
      (_db.update(_db.requetesDocuments)..where((r) => r.uuid.equals(uuid)))
          .write(RequetesDocumentsCompanion(
        filtre: Value(filtre.encode()),
        dateMiseAJour: Value(DateTime.now()),
      ));

  Future<void> renommer(String uuid, String nom) =>
      (_db.update(_db.requetesDocuments)..where((r) => r.uuid.equals(uuid)))
          .write(RequetesDocumentsCompanion(
        nom: Value(_nomValide(nom)),
        dateMiseAJour: Value(DateTime.now()),
      ));

  Future<void> supprimer(String uuid) => (_db.delete(_db.requetesDocuments)
        ..where((r) => r.uuid.equals(uuid)))
      .go();

  /// Requête portant déjà ce nom (casse et accents ignorés), hors
  /// [sauf] (uuid à ne pas compter, pour un renommage).
  Future<RequeteDocument?> trouverParNom(String nom, {String? sauf}) async {
    final cible = TextUtils.normaliserRecherche(nom);
    for (final r in await getAll()) {
      if (r.uuid != sauf && TextUtils.normaliserRecherche(r.nom) == cible) {
        return r;
      }
    }
    return null;
  }

  static String _nomValide(String nom) {
    final n = nom.trim();
    if (n.isEmpty || n.length > longueurNomMax) {
      throw ArgumentError('Nom de requête invalide : 1 à $longueurNomMax caractères.');
    }
    return n;
  }
}

final requeteDocumentRepositoryProvider =
    Provider<RequeteDocumentRepository>((ref) {
  return RequeteDocumentRepository(ref.watch(appDatabaseProvider));
});

/// Requêtes favorites, triées par nom.
final requetesDocumentsProvider =
    StreamProvider<List<RequeteDocument>>((ref) {
  return ref.watch(requeteDocumentRepositoryProvider).watchAll();
});
