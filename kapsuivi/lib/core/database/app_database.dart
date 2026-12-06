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
import '../../features/documents/data/models/requete_document.dart';
import '../../features/patients/data/models/patient.dart';
import '../../features/settings/data/models/praticien.dart';
import '../../features/traitements/data/models/suivi_note.dart';
import '../../features/traitements/data/models/traitement.dart';
import '../../features/traitements/data/models/traitement_memo_patient.dart';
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
    // ── Documents ─────────────────────────────────────────────────────────
    RequetesDocuments,
    // ── Mémo et suivi du traitement ───────────────────────────────────────
    TraitementMemoPatient,
    SuiviNotes,
  ],
)
class AppDatabase extends _$AppDatabase {
  AppDatabase(super.e);

  /// Version du schéma, accessible sans instance (contrôle d'une sauvegarde
  /// avant d'ouvrir la base).
  static const int versionSchema = 9;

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

  /// Index de la liste des documents (jointures et filtres par tag). Les FK
  /// par `uuid` n'ont pas d'index automatique. Idempotent.
  Future<void> _creerIndexDocuments() async {
    for (final sql in const [
      'CREATE INDEX IF NOT EXISTS idx_bilans_traitement '
          'ON bilans (traitement_uuid)',
      'CREATE INDEX IF NOT EXISTS idx_traitements_patient '
          'ON traitements (patient_uuid)',
      'CREATE INDEX IF NOT EXISTS idx_bilan_tag_liens_tag '
          'ON bilan_tag_liens (tag_uuid)',
      'CREATE INDEX IF NOT EXISTS idx_traitement_tag_liens_tag '
          'ON traitement_tag_liens (tag_uuid)',
    ]) {
      await customStatement(sql);
    }
  }

  /// Index du fil de suivi (notes d'un traitement par date). Idempotent.
  Future<void> _creerIndexSuivi() => customStatement(
        'CREATE INDEX IF NOT EXISTS idx_suivi_notes_traitement '
        'ON suivi_notes (traitement_uuid, date_note)',
      );

  @override
  MigrationStrategy get migration => MigrationStrategy(
        onCreate: (m) async {
          await m.createAll();
          await customStatement(_createVValeursIndicateur);
          await _creerIndexDocuments();
          await _creerIndexSuivi();
          await _creerInstance();
        },
        // Les migrations des schémas 1 à 5 ont été retirées (décembre 2026) : toutes
        // les données sont en schéma 6. **À partir de la version 7, toute évolution
        // de schéma ajoute ici une étape `if (from < N)` rétrocompatible, avec
        // migration des données existantes et test depuis le schéma précédent**
        // (`.kiro/steering/evolution-donnees.md`). Le rituel de décembre 2026
        // (sauvegarde, réinitialisation, réimport) ne se refera pas.
        onUpgrade: (m, from, to) async {
          if (from < 6) {
            throw SchemaTropAncienException(from);
          }
          if (from < 7) {
            // v7 : choix d'export PDF mémorisés par traitement. Lignes
            // existantes : note absente, annexes de scores à faux, champs non
            // remplis omis (`exportPdfIgnorerVides` à vrai, défaut de la colonne).
            await m.addColumn(traitements, traitements.exportPdfNote);
            await m.addColumn(traitements, traitements.exportPdfAnnexesScores);
            await m.addColumn(traitements, traitements.exportPdfIgnorerVides);
          }
          if (from < 8) {
            // v8 : requêtes favorites du module Documents (table vide) et index
            // de lecture de la liste des documents (additifs).
            await m.createTable(requetesDocuments);
            await _creerIndexDocuments();
          }
          if (from < 9) {
            // v9 : mémo et suivi du traitement. Deux tables neuves, vides, et
            // un index : aucune donnée existante n'est touchée (l'absence de
            // ligne vaut « aucun champ mémo » et « aucune note »).
            await m.createTable(traitementMemoPatient);
            await m.createTable(suiviNotes);
            await _creerIndexSuivi();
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
  // La clé n'existe en mémoire qu'après la saisie du PIN (CleVerrouilleeException
  // sinon). Aucune copie : on garde la référence de l'exemplaire unique.
  final key = await GestionnaireCles(encryption).clePourBase();

  final db = AppDatabase(
    driftDatabase(
      name: AppConstants.dbName,
      native: DriftNativeOptions(
        // Stocke la base dans le dossier de support de l'application
        // (non visible/synchronisé, contrairement à Documents).
        databaseDirectory: getApplicationSupportDirectory,
        // Applique la clé SQLCipher dès l'ouverture, avant toute requête.
        // Format x'...' = clé brute hexadécimale (pas de dérivation KDF SQLCipher).
        setup: (rawDb) {
          // La chaîne hexadécimale n'existe que le temps de cet appel (une
          // chaîne Dart ne peut pas être effacée : limite assumée).
          rawDb.execute("PRAGMA key = \"x'${_toHex(key)}'\";");
          // Force une lecture pour valider que la clé est correcte.
          rawDb.execute('PRAGMA user_version;');
        },
      ),
    ),
  );

  // Drift n'ouvre la base qu'à la première requête : sans ce contrôle, une clé
  // qui ne convient pas ou un fichier endommagé n'apparaîtraient que plus tard,
  // écran par écran. On ouvre donc la base maintenant, sans rien modifier ni
  // supprimer en cas d'échec.
  try {
    await db.customSelect('SELECT 1').get();
  } catch (e) {
    try {
      await db.close();
    } catch (_) {}
    throw BaseIllisibleException('$e');
  }
  return db;
}

/// Base d'un schéma antérieur à la version 6 : plus de migration disponible.
/// Restaurer une sauvegarde récente (schéma 6 ou plus).
class SchemaTropAncienException implements Exception {
  const SchemaTropAncienException(this.version);

  final int version;

  @override
  String toString() =>
      'Schéma de base trop ancien (version $version) : plus de migration disponible.';
}

/// La base de données n'a pas pu être ouverte avec la clé de l'appareil :
/// fichier endommagé, ou clé qui ne lui correspond pas (SQLCipher renvoie la même
/// erreur dans les deux cas). Rien n'est supprimé ni remplacé : la récupération
/// passe par la restauration d'une sauvegarde `.ksbak`.
class BaseIllisibleException implements Exception {
  const BaseIllisibleException(this.detail);

  /// Message technique de l'erreur d'ouverture.
  final String detail;

  @override
  String toString() => 'Base de données illisible : $detail';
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

/// Base ouverte **après** le déverrouillage (la clé n'existe pas avant). `null`
/// tant que le PIN n'a pas été saisi depuis le lancement.
final baseOuverteProvider = StateProvider<AppDatabase?>((_) => null);

final appDatabaseProvider = Provider<AppDatabase>((ref) {
  final db = ref.watch(baseOuverteProvider);
  if (db == null) {
    throw StateError('La base de données ne s\'ouvre qu\'après le déverrouillage.');
  }
  return db;
});
