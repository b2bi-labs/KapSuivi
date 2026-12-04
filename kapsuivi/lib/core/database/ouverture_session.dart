import 'dart:async';
import 'dart:io';

import 'package:path_provider/path_provider.dart';

import '../security/encryption_service.dart';
import '../security/gestionnaire_cles.dart';
import '../utils/migration_chemins_medias.dart';
import '../utils/migration_format_media.dart';
import 'app_database.dart';

/// Ouvre la base **après le déverrouillage** (la clé est alors en mémoire) puis
/// lance les migrations de médias, qui ont besoin de la base et de la clé.
///
/// Lève [BaseIllisibleException] (rien n'est modifié ni supprimé) et
/// [CleVerrouilleeException] si le PIN n'a pas été saisi.
Future<AppDatabase> ouvrirBaseEtMigrer(
  EncryptionService encryption, {
  Directory? racineSupport,
}) async {
  final db = await openAppDatabase(encryption);

  // Chemins de médias absolus (anciennes versions) → relatifs. Idempotent ;
  // un échec ne doit pas empêcher l'ouverture (les chemins absolus restent
  // lisibles).
  try {
    final support = racineSupport ?? await getApplicationSupportDirectory();
    await MigrationCheminsMedias(db).executer(racineSupport: support.path);
  } catch (_) {}

  // Fichiers .enc de l'ancien format (sans octet de version) → format versionné.
  // En arrière-plan, non destructif et reprenable ; refusé pendant une
  // restauration (spec sauvegarde-restauration, R16.4 et R16.5).
  unawaited(_migrerFormatMedias(encryption, racineSupport));
  return db;
}

Future<void> _migrerFormatMedias(
  EncryptionService encryption,
  Directory? racineSupport,
) async {
  try {
    final support = racineSupport ?? await getApplicationSupportDirectory();
    await MigrationFormatMedias(
      racineSupport: support,
      cles: GestionnaireCles(encryption),
    ).executer();
  } catch (_) {
    // Reprise au prochain lancement ; les anciens fichiers restent lisibles.
  }
}
