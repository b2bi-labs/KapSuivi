import 'dart:io' show File;

import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';
import 'package:path/path.dart' as p;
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
import '../../features/sauvegarde/data/models/pass_sauvegarde_table.dart';
import '../security/encryption_service.dart';
import '../security/gestionnaire_cles.dart';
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

/// Expression SQL produisant un UUID v4 (pour remplir une colonne `uuid` lors
/// d'une migration, SQLite n'ayant pas de fonction native).
const String _sqlUuidV4 = "lower(hex(randomblob(4)) || '-' || "
    "hex(randomblob(2)) || '-4' || substr(hex(randomblob(2)), 2) || '-' || "
    "substr('89ab', abs(random()) % 4 + 1, 1) || "
    "substr(hex(randomblob(2)), 2) || '-' || hex(randomblob(6)))";

/// Horodatage courant en secondes Unix (stockage Drift des `DateTime`).
const String _sqlMaintenant = "CAST(strftime('%s', 'now') AS INTEGER)";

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
    // ── Sauvegarde et restauration ────────────────────────────────────────
    PassSauvegardes,
    Instances,
  ],
)
class AppDatabase extends _$AppDatabase {
  AppDatabase(super.e);

  /// Version du schéma, accessible sans instance (contrôle d'une sauvegarde
  /// avant d'ouvrir la base).
  static const int versionSchema = 6;

  @override
  int get schemaVersion => versionSchema;

  /// Crée la ligne unique de `instance` (identité de cette installation) si
  /// elle n'existe pas. Idempotent. Une restauration en attribue un nouveau
  /// (spec sauvegarde-restauration, R8.11).
  Future<void> _creerInstance() {
    return customStatement(
      'INSERT OR IGNORE INTO instance '
      '(id, instance_id, date_creation, date_mise_a_jour) '
      'VALUES (1, $_sqlUuidV4, $_sqlMaintenant, $_sqlMaintenant)',
    );
  }

  /// Ajoute `uuid`, `dateCreation` et `dateMiseAJour` à `bilan_tag_liens`
  /// (reconstruction de la table, lignes existantes conservées).
  Future<void> _migrerLiensTagsBilan(Migrator m) {
    return m.alterTable(TableMigration(
      bilanTagLiens,
      newColumns: [
        bilanTagLiens.uuid,
        bilanTagLiens.dateCreation,
        bilanTagLiens.dateMiseAJour,
      ],
      columnTransformer: {
        bilanTagLiens.uuid: const CustomExpression<String>(_sqlUuidV4),
        bilanTagLiens.dateCreation:
            const CustomExpression<int>(_sqlMaintenant),
        bilanTagLiens.dateMiseAJour:
            const CustomExpression<int>(_sqlMaintenant),
      },
    ));
  }

  @override
  MigrationStrategy get migration => MigrationStrategy(
        onCreate: (m) async {
          await m.createAll();
          await customStatement(_createVValeursIndicateur);
          await _creerInstance();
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
          if (from < 4) {
            // Dette sync-ready : liens par `uuid` (traitements, liens de tags)
            // et identité stable du praticien. Reconstruction des tables avec
            // remplissage des nouvelles colonnes (Drift désactive les FK
            // pendant la migration et contrôle leur intégrité à la fin).
            await m.alterTable(TableMigration(
              praticiens,
              newColumns: [praticiens.uuid, praticiens.dateCreation],
              columnTransformer: {
                praticiens.uuid: const CustomExpression<String>(_sqlUuidV4),
                praticiens.dateCreation:
                    const CustomExpression<int>('praticiens.date_mise_a_jour'),
              },
            ));
            await m.alterTable(TableMigration(
              traitements,
              newColumns: [traitements.patientUuid],
              columnTransformer: {
                traitements.patientUuid: const CustomExpression<String>(
                  '(SELECT p.uuid FROM patients p '
                  'WHERE p.id = traitements.patient_id)',
                ),
              },
            ));
            await m.alterTable(TableMigration(
              traitementTagLiens,
              newColumns: [
                traitementTagLiens.traitementUuid,
                traitementTagLiens.tagUuid,
              ],
              columnTransformer: {
                traitementTagLiens.traitementUuid:
                    const CustomExpression<String>(
                  '(SELECT t.uuid FROM traitements t '
                  'WHERE t.id = traitement_tag_liens.traitement_id)',
                ),
                traitementTagLiens.tagUuid: const CustomExpression<String>(
                  '(SELECT g.uuid FROM traitement_tags g '
                  'WHERE g.id = traitement_tag_liens.tag_id)',
                ),
              },
            ));
            if (from >= 2) {
              // Liens de tags de bilan : identité stable + dates (design
              // §10.13, point 8). Depuis la v1, la table vient d'être créée
              // avec ce schéma par l'étape `from < 2` ci-dessus.
              await _migrerLiensTagsBilan(m);
            }
          }
          if (from == 4) {
            // Réparation : des bases déjà en v4 (build intermédiaire du
            // schéma 4) ont une table `bilan_tag_liens` sans `uuid` ni dates,
            // l'étape v4 ne se rejouant pas. On ne la rejoue que si la
            // colonne manque (les bases saines ne sont pas touchées).
            final colonnes =
                await customSelect('PRAGMA table_info(bilan_tag_liens)').get();
            final aUuid = colonnes.any((c) => c.read<String>('name') == 'uuid');
            if (!aUuid) await _migrerLiensTagsBilan(m);
          }
          if (from < 6) {
            // Sauvegarde et restauration : pass de sauvegarde (aucune ligne
            // tant qu'il n'est pas nécessaire, R15.4) et identité d'instance.
            await m.createTable(passSauvegardes);
            await m.createTable(instances);
            await _creerInstance();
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
  final key = await GestionnaireCles(encryption).clePourBase(
    baseExistante: await baseDeDonneesExiste(),
  );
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

/// Vrai si le fichier de la base existe déjà (dossier de support de l'app).
Future<bool> baseDeDonneesExiste() async {
  final dossier = await getApplicationSupportDirectory();
  return File(p.join(dossier.path, '${AppConstants.dbName}.sqlite')).exists();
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
