import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';
import '../../../../core/database/app_database.dart';

/// Repository des informations praticien (singleton, ligne id = 1).
class PraticienRepository {
  PraticienRepository(this._db);

  final AppDatabase _db;
  static const _uuid = Uuid();

  /// Identifiant fixe de la ligne unique.
  static const int _singletonId = 1;

  /// Stream réactif sur les informations praticien (null si jamais renseignées).
  Stream<Praticien?> watch() =>
      (_db.select(_db.praticiens)..where((p) => p.id.equals(_singletonId)))
          .watchSingleOrNull();

  Future<Praticien?> get() =>
      (_db.select(_db.praticiens)..where((p) => p.id.equals(_singletonId)))
          .getSingleOrNull();

  /// Insère ou met à jour la ligne unique.
  Future<void> save({
    required String nomPrenom,
    required String profession,
    String? adresse,
    String? telephone,
    String? messagerieSecurisee,
    String? courriel,
    String? numeroAdeli,
    String? numeroRpps,
    String? signaturePath,
  }) async {
    final now = DateTime.now();
    await _db.transaction(() async {
      final existant = await get();
      if (existant == null) {
        // Première saisie : identité stable (uuid) et date de création.
        await _db.into(_db.praticiens).insert(
              PraticiensCompanion.insert(
                id: const Value(_singletonId),
                uuid: _uuid.v4(),
                nomPrenom: nomPrenom.trim(),
                profession: profession.trim(),
                adresse: Value(_nullIfEmpty(adresse)),
                telephone: Value(_nullIfEmpty(telephone)),
                messagerieSecurisee: Value(_nullIfEmpty(messagerieSecurisee)),
                courriel: Value(_nullIfEmpty(courriel)),
                numeroAdeli: Value(_nullIfEmpty(numeroAdeli)),
                numeroRpps: Value(_nullIfEmpty(numeroRpps)),
                signaturePath: Value(signaturePath),
                dateCreation: now,
                dateMiseAJour: now,
              ),
            );
        return;
      }
      // Mise à jour : `uuid` et `dateCreation` sont conservés.
      await (_db.update(_db.praticiens)
            ..where((p) => p.id.equals(_singletonId)))
          .write(
        PraticiensCompanion(
          nomPrenom: Value(nomPrenom.trim()),
          profession: Value(profession.trim()),
          adresse: Value(_nullIfEmpty(adresse)),
          telephone: Value(_nullIfEmpty(telephone)),
          messagerieSecurisee: Value(_nullIfEmpty(messagerieSecurisee)),
          courriel: Value(_nullIfEmpty(courriel)),
          numeroAdeli: Value(_nullIfEmpty(numeroAdeli)),
          numeroRpps: Value(_nullIfEmpty(numeroRpps)),
          signaturePath: Value(signaturePath),
          dateMiseAJour: Value(now),
        ),
      );
    });
  }

  static String? _nullIfEmpty(String? v) =>
      (v == null || v.trim().isEmpty) ? null : v.trim();
}

// ── Providers ────────────────────────────────────────────────────────────────

final praticienRepositoryProvider = Provider<PraticienRepository>((ref) {
  return PraticienRepository(ref.watch(appDatabaseProvider));
});

final praticienProvider = StreamProvider<Praticien?>((ref) {
  return ref.watch(praticienRepositoryProvider).watch();
});
