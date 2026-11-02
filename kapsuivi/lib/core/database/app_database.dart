import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path_provider/path_provider.dart';
import '../../features/bilan/data/models/bilan.dart';
import '../../features/bilan/data/models/bilan_tag.dart';
import '../../features/bilan/data/models/fond_body_chart.dart';
import '../../features/bilan/data/models/score.dart';
import '../../features/bilan/data/models/session_suivi.dart';
import '../../features/bilan/data/models/template.dart';
import '../../features/patients/data/models/patient.dart';
import '../../features/settings/data/models/praticien.dart';
import '../../features/traitements/data/models/traitement.dart';
import '../security/encryption_service.dart';
import '../constants/app_constants.dart';

part 'app_database.g.dart';

/// Vue `v_valeurs_indicateur` — source **unique** de lecture du suivi
/// d'indicateurs (design §5/§7). `UNION ALL` des valeurs de bilan et des
/// valeurs de suivi hors bilan, réexposant `traitementUuid` par jointure.
///
/// Déclarée en SQL brut (les vues `UNION` ne sont pas exprimables via l'API de
/// vues Dart de Drift). Le code de suivi (Phases 2b/2c) la lira via
/// `customSelect`.
const String _createVValeursIndicateur = '''
CREATE VIEW IF NOT EXISTS v_valeurs_indicateur AS
  SELECT b.traitement_uuid AS traitement_uuid,
         v.lignee_uuid      AS lignee_uuid,
         v.valeur_num       AS valeur_num,
         b.date             AS date,
         'bilan'            AS origine
    FROM bilan_valeurs v
    JOIN bilans b ON b.uuid = v.bilan_uuid
  UNION ALL
  SELECT s.traitement_uuid AS traitement_uuid,
         v.lignee_uuid      AS lignee_uuid,
         v.valeur_num       AS valeur_num,
         v.date             AS date,
         'suivi'            AS origine
    FROM suivi_valeurs v
    JOIN sessions_suivi s ON s.uuid = v.session_suivi_uuid;
''';

@DriftDatabase(
  tables: [
    Patients,
    Traitements,
    TraitementTags,
    TraitementTagLiens,
    Praticiens,
    // ── Bilan (Phase 2a) ──────────────────────────────────────────────────
    Templates,
    Scores,
    FondsBodyChart,
    TraitementChampsBilan,
    Bilans,
    BilanValeurs,
    SessionsSuivi,
    SuiviValeurs,
    BilanTags,
    BilanTagLiens,
  ],
)
class AppDatabase extends _$AppDatabase {
  AppDatabase(super.e);

  @override
  int get schemaVersion => 3;

  @override
  MigrationStrategy get migration => MigrationStrategy(
        onCreate: (m) async {
          await m.createAll();
          await customStatement(_createVValeursIndicateur);
        },
        onUpgrade: (m, from, to) async {
          if (from < 2) {
            // Phase 2a : ajout des tables du Bilan + la vue de suivi.
            await m.createTable(templates);
            await m.createTable(scores);
            await m.createTable(fondsBodyChart);
            await m.createTable(traitementChampsBilan);
            await m.createTable(bilans);
            await m.createTable(bilanValeurs);
            await m.createTable(sessionsSuivi);
            await m.createTable(suiviValeurs);
            await m.createTable(bilanTags);
            await m.createTable(bilanTagLiens);
            await customStatement(_createVValeursIndicateur);
          }
          if (from >= 2 && from < 3) {
            // Tâche #6 : favori des modèles de bilan (R1.11–R1.14).
            // Uniquement depuis la v2 : en partant de la v1, `createTable`
            // ci-dessus crée déjà `templates` avec la colonne `favori`.
            await m.addColumn(templates, templates.favori);
          }
        },
        beforeOpen: (details) async {
          // Les FK par uuid des tables du Bilan exigent l'application des
          // contraintes de clé étrangère (désactivées par défaut en SQLite).
          await customStatement('PRAGMA foreign_keys = ON;');
        },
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
