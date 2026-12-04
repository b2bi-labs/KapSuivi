import 'dart:math';
import 'dart:typed_data';

import 'package:pointycastle/export.dart';

/// Le contenu n'est pas un fichier `.enc` valide pour la clé fournie.
class FormatEncInvalideException implements Exception {
  const FormatEncInvalideException(this.message);
  final String message;

  @override
  String toString() => 'Fichier chiffré invalide : $message';
}

/// Format des fichiers `.enc` (médias chiffrés au repos) : version 2,
/// `[2][nonce (12)][ciphertext+tag]`, ChaCha20-Poly1305 (RFC 8439), l'octet de
/// version étant la donnée associée authentifiée.
///
/// Les formats historiques (version 0 sans octet de version, version 1, tous deux
/// en AES-GCM) ne sont plus lus : la restauration d'une sauvegarde `.ksbak` a
/// tout réécrit en version 2 (spec `securite-cles`, tâche 5.2). ChaCha20 a été
/// préféré à l'AES-GCM de `pointycastle` (Dart pur, environ 0,8 Mo/s contre
/// environ 35 Mo/s mesurés en JIT).
class FormatEnc {
  FormatEnc._();

  static const versionCourante = 2;

  static const _tailleNonce = 12;
  static const _tailleTag = 16;

  /// Taille minimale d'un fichier (clair vide).
  static const tailleMin = 1 + _tailleNonce + _tailleTag;

  /// Surcoût d'un fichier par rapport au clair.
  static const surcout = tailleMin;

  /// Chiffre [clair] avec [cle].
  static Uint8List chiffrer(Uint8List clair, Uint8List cle) {
    final nonce = _nonceAleatoire();
    final aead = ChaCha20Poly1305(ChaCha7539Engine(), Poly1305())
      ..init(
        true,
        AEADParameters(KeyParameter(cle), 128, nonce, _aad),
      );
    final sortie = Uint8List(1 + _tailleNonce + aead.getOutputSize(clair.length));
    sortie[0] = versionCourante;
    sortie.setRange(1, 1 + _tailleNonce, nonce);
    var n = aead.processBytes(clair, 0, clair.length, sortie, 1 + _tailleNonce);
    n += aead.doFinal(sortie, 1 + _tailleNonce + n);
    return Uint8List.sublistView(sortie, 0, 1 + _tailleNonce + n);
  }

  /// Déchiffre [donnees] avec [cle]. Lève [FormatEncInvalideException] si le
  /// fichier est trop court, d'une autre version, altéré, ou si la clé ne
  /// convient pas.
  static Uint8List dechiffrer(Uint8List donnees, Uint8List cle) {
    if (donnees.length < tailleMin) {
      throw const FormatEncInvalideException('fichier trop court');
    }
    if (donnees[0] != versionCourante) {
      throw FormatEncInvalideException('version ${donnees[0]} non prise en charge');
    }
    final clair = _essayer(() => _ouvrir(Uint8List.sublistView(donnees, 1), cle));
    if (clair == null) {
      throw const FormatEncInvalideException(
        'authentification impossible (clé inconnue ou fichier altéré)',
      );
    }
    return clair;
  }

  /// Taille du clair d'un fichier de [tailleFichier] octets (sans le
  /// déchiffrer), ou `null` s'il est trop court.
  static int? tailleClair(int tailleFichier) =>
      tailleFichier < tailleMin ? null : tailleFichier - surcout;

  static Uint8List _ouvrir(Uint8List corps, Uint8List cle) {
    final nonce = Uint8List.sublistView(corps, 0, _tailleNonce);
    final chiffre = Uint8List.sublistView(corps, _tailleNonce);
    final aead = ChaCha20Poly1305(ChaCha7539Engine(), Poly1305())
      ..init(
        false,
        AEADParameters(KeyParameter(cle), 128, nonce, _aad),
      );
    final sortie = Uint8List(aead.getOutputSize(chiffre.length));
    var n = aead.processBytes(chiffre, 0, chiffre.length, sortie, 0);
    n += aead.doFinal(sortie, n);
    return Uint8List.sublistView(sortie, 0, n);
  }

  static Uint8List _nonceAleatoire() {
    final r = Random.secure();
    return Uint8List.fromList(
      List<int>.generate(_tailleNonce, (_) => r.nextInt(256)),
    );
  }

  static final Uint8List _aad = Uint8List.fromList([versionCourante]);

  /// Exécute un déchiffrement ; `null` si l'authentification échoue.
  static Uint8List? _essayer(Uint8List Function() action) {
    try {
      return action();
    } on InvalidCipherTextException {
      return null;
    } on ArgumentError catch (e) {
      // pointycastle signale parfois l'échec du MAC par un ArgumentError.
      if (e.message.toString().contains('mac check')) return null;
      rethrow;
    }
  }
}
