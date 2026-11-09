/// Constantes globales de l'application KapSuivi.
class AppConstants {
  AppConstants._();

  static const String appName = 'KapSuivi';
  static const String appVersion = '0.1.0';
  static const String packageName = 'fr.kapsuivi.app';

  // Sécurité
  static const int pinLength = 6;
  static const int pinMaxAttempts = 5;
  static const int pinLockoutMinutes = 15;
  static const int sessionTimeoutMinutes = 15;
  static const int pbkdf2Iterations = 100000;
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
  static const String keyDbEncryptionKey = 'db_encryption_key';
  static const String keyPinHash = 'pin_hash';
  static const String keyPinSalt = 'pin_salt';
  static const String keyBiometricEnabled = 'biometric_enabled';
  static const String keyLastActivity = 'last_activity';
  static const String keyFailedPinAttempts = 'failed_pin_attempts';
  static const String keyPinLockoutUntil = 'pin_lockout_until';

  /// Thème choisi (`system` / `light` / `dark`) — réglage propre à l'appareil.
  static const String keyThemeMode = 'theme_mode';
}
