import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:uuid/uuid.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/database/app_database.dart';
import 'pass_sauvegarde.dart';

/// État « pass vérifié » : valeur **locale** à l'appareil (jamais synchronisée,
/// jamais exportée) contenant l'`uuid` du pass que l'utilisateur a confirmé
/// avoir noté ou imprimé. Un pass dont l'`uuid` diffère est non vérifié, ce qui
/// couvre la régénération et la restauration sans traitement particulier
/// (design §2.3).
class StockageVerificationPass {
  const StockageVerificationPass();

  static const _storage = FlutterSecureStorage(
    // resetOnError à false : voir EncryptionService.
    aOptions: AndroidOptions(
      encryptedSharedPreferences: true,
      resetOnError: false,
    ),
    iOptions: IOSOptions(accessibility: KeychainAccessibility.first_unlock),
  );

  Future<String?> lire() => _storage.read(key: AppConstants.keyPassVerifieUuid);

  Future<void> ecrire(String uuid) =>
      _storage.write(key: AppConstants.keyPassVerifieUuid, value: uuid);
}

/// Lecture et écriture de la ligne unique de `pass_sauvegarde`, et état local
/// « vérifié ». Spec `sauvegarde-restauration`, Requirement 1 et 3.
class PassRepository {
  PassRepository(
    this._db, {
    StockageVerificationPass? verification,
    Uuid? uuid,
    PassSauvegarde Function()? generateur,
  })  : _verification = verification ?? const StockageVerificationPass(),
        _uuid = uuid ?? const Uuid(),
        _generateur = generateur ?? PassSauvegarde.generer;

  final AppDatabase _db;
  final StockageVerificationPass _verification;
  final Uuid _uuid;
  final PassSauvegarde Function() _generateur;

  /// Ligne du pass actif, ou `null` tant qu'aucun pass n'a été nécessaire.
  Future<PassSauvegardeLigne?> lire() => _db.select(_db.passSauvegardes).getSingleOrNull();

  Stream<PassSauvegardeLigne?> watch() =>
      _db.select(_db.passSauvegardes).watchSingleOrNull();

  /// Pass actif, généré au premier besoin (Requirement 1.1).
  Future<PassSauvegardeLigne> obtenirOuGenerer() async {
    final existant = await lire();
    if (existant != null) return existant;
    final now = DateTime.now();
    await _db.into(_db.passSauvegardes).insert(
          PassSauvegardesCompanion.insert(
            uuid: _uuid.v4(),
            secret: _generateur().secret,
            dateCreation: now,
            dateMiseAJour: now,
          ),
        );
    return (await lire())!;
  }

  /// Remplace le pass par un nouveau (nouvel `uuid`, nouveau secret) sur la même
  /// ligne ; l'ancien n'est pas conservé (Requirement 1.4). Il devient non
  /// vérifié (l'`uuid` change).
  Future<PassSauvegardeLigne> regenerer() async {
    final existant = await lire();
    if (existant == null) return obtenirOuGenerer();
    await (_db.update(_db.passSauvegardes)..where((t) => t.id.equals(1))).write(
      PassSauvegardesCompanion(
        uuid: Value(_uuid.v4()),
        secret: Value(_generateur().secret),
        dateMiseAJour: Value(DateTime.now()),
      ),
    );
    return (await lire())!;
  }

  /// Remplace le pass par celui d'une sauvegarde restaurée (Requirement 8.10).
  /// Il reste non vérifié sur cet appareil (son `uuid` n'est pas confirmé).
  Future<void> remplacer({required String uuid, required String secret}) async {
    PassSauvegarde.depuisSecret(secret); // refuse un secret mal formé
    final now = DateTime.now();
    final existant = await lire();
    if (existant == null) {
      await _db.into(_db.passSauvegardes).insert(
            PassSauvegardesCompanion.insert(
              uuid: uuid,
              secret: secret,
              dateCreation: now,
              dateMiseAJour: now,
            ),
          );
      return;
    }
    await (_db.update(_db.passSauvegardes)..where((t) => t.id.equals(1))).write(
      PassSauvegardesCompanion(
        uuid: Value(uuid),
        secret: Value(secret),
        dateMiseAJour: Value(now),
      ),
    );
  }

  /// Le pass actif a-t-il été confirmé sur cet appareil ?
  Future<bool> estVerifie() async {
    final ligne = await lire();
    if (ligne == null) return false;
    return await _verification.lire() == ligne.uuid;
  }

  /// Marque le pass actif comme vérifié (case cochée par l'utilisateur,
  /// Requirement 3.3).
  Future<void> marquerVerifie() async {
    final ligne = await obtenirOuGenerer();
    await _verification.ecrire(ligne.uuid);
  }
}

final passRepositoryProvider = Provider<PassRepository>(
  (ref) => PassRepository(ref.watch(appDatabaseProvider)),
);
