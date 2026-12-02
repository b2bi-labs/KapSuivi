import 'dart:convert';
import 'dart:math';
import 'dart:typed_data';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pointycastle/export.dart';
import '../constants/app_constants.dart';

final encryptionServiceProvider = Provider<EncryptionService>(
  (_) => EncryptionService(),
);

/// La base chiffrée existe mais sa clé est introuvable dans le secure storage.
/// Aucune clé n'est créée et rien n'est supprimé : la base reste intacte.
class CleDonneesAbsenteException implements Exception {
  const CleDonneesAbsenteException();

  @override
  String toString() =>
      'Clé de chiffrement introuvable alors que la base de données existe.';
}

/// Service de chiffrement AES-256-GCM et gestion des clés.
class EncryptionService {
  static const _storage = FlutterSecureStorage(
    aOptions: AndroidOptions(encryptedSharedPreferences: true),
    iOptions: IOSOptions(accessibility: KeychainAccessibility.first_unlock),
  );

  // ── Clé DB ──────────────────────────────────────────────────────────────

  /// Génère ou récupère la clé de chiffrement de la base SQLCipher (256 bits).
  ///
  /// **Échoue plutôt que de régénérer** : si [baseExistante] est vrai (un
  /// fichier de base chiffrée est déjà sur le disque) et que la clé est
  /// introuvable, une clé neuve rendrait la base définitivement illisible. On
  /// lève alors [CleDonneesAbsenteException] sans rien écrire. Une clé n'est
  /// créée qu'à la première installation (aucune base).
  Future<List<int>> getOrCreateDbKey({required bool baseExistante}) async {
    final stored = await _storage.read(key: AppConstants.keyDbEncryptionKey);
    if (stored != null) {
      return base64Decode(stored);
    }
    if (baseExistante) throw const CleDonneesAbsenteException();
    final key = _generateRandomBytes(AppConstants.aesKeyLength);
    await _storage.write(
      key: AppConstants.keyDbEncryptionKey,
      value: base64Encode(key),
    );
    return key;
  }

  /// Lit la clé existante, sans jamais en créer. Lève
  /// [CleDonneesAbsenteException] si elle est absente.
  Future<List<int>> lireDbKeyExistante() async {
    final stored = await _storage.read(key: AppConstants.keyDbEncryptionKey);
    if (stored == null) throw const CleDonneesAbsenteException();
    return base64Decode(stored);
  }

  // ── PIN ─────────────────────────────────────────────────────────────────

  /// Enregistre un nouveau PIN (hashé avec PBKDF2 + sel).
  Future<void> setPin(String pin) async {
    final salt = _generateRandomBytes(32);
    final hash = _pbkdf2(pin, salt);
    await _storage.write(key: AppConstants.keyPinSalt, value: base64Encode(salt));
    await _storage.write(key: AppConstants.keyPinHash, value: base64Encode(hash));
  }

  /// Vérifie un PIN saisi par l'utilisateur.
  Future<bool> verifyPin(String pin) async {
    final saltB64 = await _storage.read(key: AppConstants.keyPinSalt);
    final hashB64 = await _storage.read(key: AppConstants.keyPinHash);
    if (saltB64 == null || hashB64 == null) return false;
    final salt = base64Decode(saltB64);
    final expected = base64Decode(hashB64);
    final actual = _pbkdf2(pin, salt);
    return _constantTimeEquals(actual, expected);
  }

  /// Indique si un PIN a déjà été défini.
  Future<bool> hasPinSet() async {
    final hash = await _storage.read(key: AppConstants.keyPinHash);
    return hash != null;
  }

  // ── Chiffrement fichiers ─────────────────────────────────────────────────

  /// Chiffre des données en AES-256-GCM. Retourne [iv (12) + ciphertext + tag (16)].
  ///
  /// [aad] : données associées authentifiées sans être chiffrées (vide par
  /// défaut, comme dans l'ancien format des fichiers .enc).
  Uint8List encryptBytes(Uint8List plaintext, Uint8List key, {Uint8List? aad}) {
    final iv = _generateRandomBytes(12);
    final cipher = GCMBlockCipher(AESEngine())
      ..init(
        true,
        AEADParameters(KeyParameter(key), 128, iv, aad ?? Uint8List(0)),
      );
    final ciphertext = cipher.process(plaintext);
    // Format : iv (12) + ciphertext+tag (n+16)
    return Uint8List.fromList([...iv, ...ciphertext]);
  }

  /// Déchiffre des données AES-256-GCM (format iv+tag+ciphertext).
  Uint8List decryptBytes(Uint8List encrypted, Uint8List key, {Uint8List? aad}) {
    final iv = encrypted.sublist(0, 12);
    final ciphertext = encrypted.sublist(12);
    final cipher = GCMBlockCipher(AESEngine())
      ..init(
        false,
        AEADParameters(KeyParameter(key), 128, iv, aad ?? Uint8List(0)),
      );
    return cipher.process(ciphertext);
  }

  // ── Utilitaires privés ───────────────────────────────────────────────────

  Uint8List _generateRandomBytes(int length) {
    final rng = Random.secure();
    return Uint8List.fromList(List.generate(length, (_) => rng.nextInt(256)));
  }

  Uint8List _pbkdf2(String password, Uint8List salt) {
    final params = Pbkdf2Parameters(salt, AppConstants.pbkdf2Iterations, AppConstants.aesKeyLength);
    final pbkdf2 = PBKDF2KeyDerivator(HMac(SHA256Digest(), 64))..init(params);
    return pbkdf2.process(Uint8List.fromList(utf8.encode(password)));
  }

  bool _constantTimeEquals(Uint8List a, Uint8List b) {
    if (a.length != b.length) return false;
    var result = 0;
    for (var i = 0; i < a.length; i++) {
      result |= a[i] ^ b[i];
    }
    return result == 0;
  }
}
