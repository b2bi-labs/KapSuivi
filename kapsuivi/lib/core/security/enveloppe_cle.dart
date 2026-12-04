import 'dart:convert';
import 'dart:math';
import 'dart:typed_data';

import 'package:pointycastle/export.dart';

import 'derivation_pin.dart';

/// L'enveloppe ne peut pas être utilisée (absente, tronquée, version inconnue,
/// somme de contrôle fausse, itérations sous le plancher) : ce n'est **pas** une
/// erreur de PIN.
class EnveloppeInutilisableException implements Exception {
  const EnveloppeInutilisableException(this.motif);

  final String motif;

  @override
  String toString() => 'Enveloppe de clé inutilisable : $motif';
}

/// Le PIN ne déchiffre pas l'enveloppe (l'enveloppe, elle, est intacte).
class PinIncorrectException implements Exception {
  const PinIncorrectException();

  @override
  String toString() => 'PIN incorrect.';
}

/// Enveloppe de la clé maître : la clé de 256 bits est chiffrée
/// (ChaCha20-Poly1305) par une clé dérivée du PIN (PBKDF2-HMAC-SHA256).
///
/// Format, 98 octets (spec `securite-cles`, tâche 3.1) :
/// `[version 1][dérivation 1][itérations 4, grand-boutiste][sel 32][nonce 12]
/// [clé chiffrée 32 + étiquette 16]`. Les 38 premiers octets (tout sauf le
/// nonce) sont des données associées authentifiées : modifier le nombre
/// d'itérations ou le sel fait échouer le déchiffrement.
class EnveloppeCle {
  EnveloppeCle._();

  static const int version = 1;

  /// Identifiant de dérivation : PBKDF2-HMAC-SHA256.
  static const int derivationPbkdf2Sha256 = 1;

  /// Nombre d'itérations retenu (fixe) : environ 1 s sur la tablette cible.
  static const int iterationsParDefaut = 250000;

  /// Borne haute à la lecture (8 fois la valeur retenue, environ 8 s sur la
  /// tablette) : une valeur falsifiée ne doit pas pouvoir immobiliser l'appareil.
  static const int iterationsMax = 2000000;

  static const int tailleCle = 32;
  static const int _tailleSel = 32;
  static const int _tailleNonce = 12;
  static const int _tailleAad = 1 + 1 + 4 + _tailleSel;
  static const int _tailleEntete = _tailleAad + _tailleNonce;
  static const int _tailleTag = 16;

  /// Taille d'une enveloppe.
  static const int taille = _tailleEntete + tailleCle + _tailleTag;

  /// Enveloppe [cleMaitre] avec [pin]. N'efface ni [cleMaitre] ni [pin] (à la
  /// charge de l'appelant) ; la clé dérivée est effacée ici.
  static Future<Uint8List> sceller({
    required Uint8List cleMaitre,
    required Uint8List pin,
    required DerivationPin derivation,
    int iterations = iterationsParDefaut,
    Random? hasard,
  }) async {
    if (cleMaitre.length != tailleCle) {
      throw ArgumentError('La clé maître doit faire $tailleCle octets.');
    }
    final r = hasard ?? Random.secure();
    final sortie = Uint8List(taille);
    sortie[0] = version;
    sortie[1] = derivationPbkdf2Sha256;
    ByteData.sublistView(sortie).setUint32(2, iterations);
    for (var i = 0; i < _tailleSel + _tailleNonce; i++) {
      sortie[6 + i] = r.nextInt(256);
    }
    final sel = Uint8List.sublistView(sortie, 6, 6 + _tailleSel);
    final nonce = Uint8List.sublistView(sortie, _tailleAad, _tailleEntete);

    final cleDerivee = await derivation(pin, Uint8List.fromList(sel), iterations);
    try {
      final aead = ChaCha20Poly1305(ChaCha7539Engine(), Poly1305())
        ..init(
          true,
          AEADParameters(
            KeyParameter(cleDerivee),
            128,
            nonce,
            Uint8List.sublistView(sortie, 0, _tailleAad),
          ),
        );
      var n = aead.processBytes(
          cleMaitre, 0, cleMaitre.length, sortie, _tailleEntete);
      n += aead.doFinal(sortie, _tailleEntete + n);
      assert(_tailleEntete + n == taille);
    } finally {
      cleDerivee.fillRange(0, cleDerivee.length, 0);
    }
    return sortie;
  }

  /// Ouvre [enveloppe] avec [pin] et retourne la clé maître (une copie exacte,
  /// seul exemplaire que l'appelant doit conserver).
  ///
  /// Lève [EnveloppeInutilisableException] (format, version, plancher
  /// d'itérations : [iterationsMin], pas de rétrogradation) ou
  /// [PinIncorrectException] (l'authentification échoue).
  static Future<Uint8List> ouvrir({
    required Uint8List enveloppe,
    required Uint8List pin,
    required DerivationPin derivation,
    int iterationsMin = iterationsParDefaut,
  }) async {
    if (enveloppe.length != taille) {
      throw const EnveloppeInutilisableException('taille inattendue');
    }
    if (enveloppe[0] != version) {
      throw EnveloppeInutilisableException('version ${enveloppe[0]} inconnue');
    }
    if (enveloppe[1] != derivationPbkdf2Sha256) {
      throw EnveloppeInutilisableException(
          'dérivation ${enveloppe[1]} inconnue');
    }
    final iterations = ByteData.sublistView(enveloppe).getUint32(2);
    if (iterations < iterationsMin) {
      throw EnveloppeInutilisableException(
          'itérations insuffisantes ($iterations < $iterationsMin)');
    }
    if (iterations > iterationsMax) {
      throw EnveloppeInutilisableException(
          'itérations démesurées ($iterations)');
    }
    final sel = Uint8List.fromList(
        Uint8List.sublistView(enveloppe, 6, 6 + _tailleSel));
    final nonce = Uint8List.sublistView(enveloppe, _tailleAad, _tailleEntete);
    final aad = Uint8List.sublistView(enveloppe, 0, _tailleAad);
    final chiffre = Uint8List.sublistView(enveloppe, _tailleEntete);

    final cleDerivee = await derivation(pin, sel, iterations);
    final tampon = Uint8List(tailleCle + _tailleTag);
    try {
      final aead = ChaCha20Poly1305(ChaCha7539Engine(), Poly1305())
        ..init(
          false,
          AEADParameters(KeyParameter(cleDerivee), 128, nonce, aad),
        );
      var n = aead.processBytes(chiffre, 0, chiffre.length, tampon, 0);
      n += aead.doFinal(tampon, n);
      if (n != tailleCle) {
        throw const EnveloppeInutilisableException('contenu inattendu');
      }
      return Uint8List.fromList(Uint8List.sublistView(tampon, 0, tailleCle));
    } on InvalidCipherTextException {
      throw const PinIncorrectException();
    } on ArgumentError {
      // ChaCha20Poly1305 de pointycastle signale une étiquette fausse par une
      // ArgumentError (« mac check failed »). Les tailles ayant été contrôlées
      // plus haut, c'est bien un échec d'authentification.
      throw const PinIncorrectException();
    } finally {
      cleDerivee.fillRange(0, cleDerivee.length, 0);
      tampon.fillRange(0, tampon.length, 0);
    }
  }

  // ── Rangement : `<base64 de l'enveloppe>:<SHA-256 en hexadécimal>` ─────────
  //
  // Une seule valeur : l'enveloppe et sa somme de contrôle s'écrivent d'un coup
  // (jamais l'une sans l'autre).

  /// Valeur à ranger dans le coffre pour [enveloppe].
  static String versValeurStockee(Uint8List enveloppe) =>
      '${base64Encode(enveloppe)}:${_hex(_sha256(enveloppe))}';

  /// Relit une valeur du coffre et en vérifie la somme de contrôle. Lève
  /// [EnveloppeInutilisableException] si elle est mal formée ou altérée.
  static Uint8List depuisValeurStockee(String valeur) {
    final parties = valeur.split(':');
    if (parties.length != 2) {
      throw const EnveloppeInutilisableException('valeur mal formée');
    }
    final Uint8List octets;
    try {
      octets = base64Decode(parties[0]);
    } on FormatException {
      throw const EnveloppeInutilisableException('base64 invalide');
    }
    if (_hex(_sha256(octets)) != parties[1].toLowerCase()) {
      throw const EnveloppeInutilisableException('somme de contrôle fausse');
    }
    return octets;
  }

  static Uint8List _sha256(Uint8List donnees) =>
      SHA256Digest().process(donnees);

  static String _hex(Uint8List o) =>
      o.map((b) => b.toRadixString(16).padLeft(2, '0')).join();
}
