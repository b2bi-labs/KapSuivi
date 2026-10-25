import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path_provider/path_provider.dart';
import '../../features/patients/data/models/patient.dart';
import '../../features/settings/data/models/praticien.dart';
import '../../features/traitements/data/models/traitement.dart';
import '../security/encryption_service.dart';
import '../constants/app_constants.dart';

part 'app_database.g.dart';

@DriftDatabase(
  tables: [
    Patients,
    Traitements,
    TraitementTags,
    TraitementTagLiens,
    Praticiens,
  ],
)
class AppDatabase extends _$AppDatabase {
  AppDatabase(super.e);

  @override
  int get schemaVersion => 1;

  @override
  MigrationStrategy get migration => MigrationStrategy(
        onCreate: (m) => m.createAll(),
      );
}

/// Ouvre la base SQLite **chiffrée via SQLCipher**.
///
/// La clé AES-256 est générée/récupérée depuis le secure storage de l'appareil
/// (Keystore Android / Keychain iOS) et appliquée à SQLCipher via le pragma
/// `key` au moment de l'ouverture de chaque connexion.
Future<AppDatabase> openAppDatabase(EncryptionService encryption) async {
  final key = await encryption.getOrCreateDbKey();
  final hexKey = _toHex(key);

  return AppDatabase(
    driftDatabase(
      name: AppConstants.dbName,
      native: DriftNativeOptions(
        // Stocke la base dans le dossier de support de l'application
        // (non visible/synchronisé, contrairement à Documents).
        databaseDirectory: getApplicationSupportDirectory,
        // Applique la clé SQLCipher dès l'ouverture, avant toute requête.
        // Format x'...' = clé brute hexadécimale (pas de dérivation KDF SQLCipher).
        setup: (rawDb) {
          rawDb.execute("PRAGMA key = \"x'$hexKey'\";");
          // Force une lecture pour valider que la clé est correcte.
          rawDb.execute('PRAGMA user_version;');
        },
      ),
    ),
  );
}

String _toHex(List<int> bytes) =>
    bytes.map((b) => b.toRadixString(16).padLeft(2, '0')).join();

// ── Extensions métier sur les data classes générées ──────────────────────────

extension PatientX on Patient {
  String get nomComplet => '$prenom $nom';

  /// Affichage liste/annuaire : « NOM Prénom » (nom déjà stocké en majuscules).
  String get nomAffichage => '$nom $prenom';

  String get initiales {
    final p = prenom.isNotEmpty ? prenom[0].toUpperCase() : '';
    final n = nom.isNotEmpty ? nom[0].toUpperCase() : '';
    return '$p$n';
  }
}

extension TraitementX on Traitement {
  /// Traitement actif tant qu'il n'a pas de date de fin.
  bool get estActif => dateFin == null;
}

// ── Provider ────────────────────────────────────────────────────────────────

final appDatabaseProvider = Provider<AppDatabase>((ref) {
  throw UnimplementedError('appDatabaseProvider must be overridden at startup');
});
