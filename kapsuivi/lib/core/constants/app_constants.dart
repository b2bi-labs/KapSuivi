/// Constantes globales de l'application KapSuivi.
class AppConstants {
  AppConstants._();

  static const String appName = 'KapSuivi';
  static const String appVersion = '0.1.0';
  static const String packageName = 'fr.kapsuivi.app';

  // Sécurité
  /// Longueur du PIN : 8 chiffres pour tous, pas d'option plus courte.
  static const int pinLength = 8;
  static const int pinMaxAttempts = 5;
  static const int pinLockoutMinutes = 15;
  static const int sessionTimeoutMinutes = 15;
  static const int aesKeyLength = 32; // 256 bits

  // Stockage
  static const String dbName = 'kapsuivi_db';
  static const String mediaDir = 'media';

  /// Fonds de body chart importés — **NON chiffrés** (schémas génériques, aucune
  /// donnée patient). Distinct de [mediaDir] (réservé aux médias chiffrés).
  static const String bodyChartsDir = 'body_charts';
  static const String backupDir = 'backups';
  static const String exportDir = 'exports';
  static const String backupExtension = '.ksbak';
  static const String exchangeExtension = '.ksdata';

  /// Fichier d'échange de la Base Bilan (modèles + scores + fonds) — **non
  /// chiffré**, pour le **partage communautaire** entre kinés (R1.15). Distinct
  /// de [exchangeExtension] (`.ksdata`, données patient, chiffré) et de
  /// [backupExtension] (`.ksbak`).
  static const String bilanExchangeExtension = '.ksmodele';

  // Médias
  static const int videoMaxDurationSeconds = 15;
  static const int imageMaxSizeKb = 5120; // 5 Mo
  static const int videoMaxSizeMb = 50;

  // Clés flutter_secure_storage
  /// Enveloppe de la clé maître (voir `EnveloppeCle`) : seule trace de la clé et
  /// du PIN dans le coffre. `Suivante` n'existe que pendant un changement de PIN.
  static const String keyCleEnveloppe = 'cle_enveloppe';
  static const String keyCleEnveloppeSuivante = 'cle_enveloppe_suivante';
  static const String keyBiometricEnabled = 'biometric_enabled';
  static const String keyLastActivity = 'last_activity';
  static const String keyFailedPinAttempts = 'failed_pin_attempts';
  static const String keyPinLockoutUntil = 'pin_lockout_until';

  /// Marqueur d'une restauration en cours ou à confirmer (dans Application
  /// Support) et préfixe des éléments mis de côté par la bascule (`bak_media`,
  /// `bak_kapsuivi_db.sqlite`…). Tant que l'un d'eux existe, aucune migration de
  /// clé ou de format ne doit s'exécuter (spec sauvegarde-restauration, R16.4).
  static const String restaurationMarqueur = 'restauration_en_cours.json';
  static const String prefixeBak = 'bak_';

  /// `uuid` du pass de sauvegarde confirmé sur cet appareil (local, jamais
  /// synchronisé ni exporté — spec sauvegarde-restauration, design §2.3).
  static const String keyPassVerifieUuid = 'pass_verifie_uuid';

  /// Thème choisi (`system` / `light` / `dark`) — réglage propre à l'appareil.
  static const String keyThemeMode = 'theme_mode';

  /// Correction orthographique activée (`1` / `0`) — réglage propre à l'appareil.
  static const String keyOrthographe = 'orthographe_active';
}
