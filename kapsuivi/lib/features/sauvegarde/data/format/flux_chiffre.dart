import 'dart:async';
import 'dart:typed_data';

import 'package:pointycastle/export.dart';

/// Flux de messages authentifiés détectant altération, réordonnancement,
/// duplication et **troncature**. Prototype P2 (spec sauvegarde-restauration,
/// design §3.2 et §11), construit sur `pointycastle` (Dart pur, sans
/// dépendance native).
///
/// Construction « STREAM » du format `age` (ChaCha20-Poly1305, nonce de 12
/// octets = compteur de 11 octets en gros-boutiste + 1 octet « dernier
/// message »), avec une clé dérivée du pass par HKDF-SHA256 :
///
/// ```
/// cle   = HKDF-SHA256(ikm = pass (16 octets), sel, info = "KSBK v1 flux", 32)
/// nonce = compteur (11 octets, BE) || dernier (0x00 ou 0x01)
/// msg_i = ChaCha20-Poly1305(cle, nonce_i, aad = en-tête complet, clair_i)
/// ```
///
/// - Tous les messages font [tailleMessage] octets de clair, sauf le dernier
///   (de 1 à [tailleMessage] octets, sauf flux vide : un unique message vide).
/// - Le dernier message porte l'indicateur 0x01 dans son nonce : un flux sans
///   lui est tronqué, et l'authentification du dernier message échoue.
/// - L'en-tête (marque, version, `passUuid`, sel, taille) sert de donnée
///   associée à chaque message : il est protégé sans être chiffré.
class FluxChiffre {
  FluxChiffre._();

  /// Taille de clair d'un message (1 Mio par défaut).
  static const tailleMessageDefaut = 1 << 20;

  static const tailleEtiquette = 16;
  static const _info = 'KSBK v1 flux';

  /// Clé du flux : HKDF-SHA256 du pass (16 octets, déjà à haute entropie : pas
  /// de dérivation lente nécessaire) salé par [sel].
  static Uint8List deriverCle(Uint8List pass16, Uint8List sel) {
    final hkdf = HKDFKeyDerivator(SHA256Digest())
      ..init(HkdfParameters(
        pass16,
        32,
        sel,
        Uint8List.fromList(_info.codeUnits),
      ));
    final cle = Uint8List(32);
    hkdf.deriveKey(null, 0, cle, 0);
    return cle;
  }

  /// Chiffre [clair] en messages de [tailleMessage] octets (+16 d'étiquette).
  /// Mémoire bornée : au plus un message en cours plus un message d'avance.
  static Stream<Uint8List> chiffrer(
    Stream<List<int>> clair, {
    required Uint8List cle,
    required Uint8List aad,
    int tailleMessage = tailleMessageDefaut,
  }) async* {
    final tampon = BytesBuilder(copy: false);
    var compteur = 0;
    await for (final morceau in clair) {
      tampon.add(morceau);
      // Un message n'est émis comme « non final » que si des octets le
      // suivent : on garde donc au moins un octet d'avance.
      while (tampon.length > tailleMessage) {
        final tout = tampon.takeBytes();
        yield _sceller(cle, aad, compteur++, false,
            Uint8List.sublistView(tout, 0, tailleMessage));
        tampon.add(Uint8List.sublistView(tout, tailleMessage));
      }
    }
    yield _sceller(cle, aad, compteur, true, tampon.takeBytes());
  }

  /// Déchiffre un flux produit par [chiffrer]. Lève [FluxAltereException] si
  /// un message est altéré, déplacé, dupliqué, si le flux est tronqué, ou si
  /// des octets suivent le dernier message.
  static Stream<Uint8List> dechiffrer(
    Stream<List<int>> chiffre, {
    required Uint8List cle,
    required Uint8List aad,
    int tailleMessage = tailleMessageDefaut,
  }) async* {
    final tailleChiffre = tailleMessage + tailleEtiquette;
    final tampon = BytesBuilder(copy: false);
    var compteur = 0;
    await for (final morceau in chiffre) {
      tampon.add(morceau);
      while (tampon.length > tailleChiffre) {
        final tout = tampon.takeBytes();
        yield _ouvrir(cle, aad, compteur++, false,
            Uint8List.sublistView(tout, 0, tailleChiffre));
        tampon.add(Uint8List.sublistView(tout, tailleChiffre));
      }
    }
    if (tampon.length < tailleEtiquette) {
      throw const FluxAltereException('flux tronqué');
    }
    yield _ouvrir(cle, aad, compteur, true, tampon.takeBytes());
  }

  // ── Primitives ───────────────────────────────────────────────────────────

  static Uint8List _nonce(int compteur, bool dernier) {
    final n = Uint8List(12);
    // Compteur sur 11 octets ; ici < 2^53, donc les octets de poids fort
    // restent nuls.
    var v = compteur;
    for (var i = 10; i >= 3 && v > 0; i--) {
      n[i] = v & 0xFF;
      v >>= 8;
    }
    n[11] = dernier ? 1 : 0;
    return n;
  }

  static Uint8List _sceller(
      Uint8List cle, Uint8List aad, int compteur, bool dernier, Uint8List clair) {
    final aead = ChaCha20Poly1305(ChaCha7539Engine(), Poly1305())
      ..init(
        true,
        AEADParameters(KeyParameter(cle), 128, _nonce(compteur, dernier), aad),
      );
    final sortie = Uint8List(aead.getOutputSize(clair.length));
    var n = aead.processBytes(clair, 0, clair.length, sortie, 0);
    n += aead.doFinal(sortie, n);
    return Uint8List.sublistView(sortie, 0, n);
  }

  static FluxAltereException _refus(bool dernier) => FluxAltereException(
        dernier ? 'dernier message invalide ou flux tronqué' : 'message altéré',
      );

  static Uint8List _ouvrir(
      Uint8List cle, Uint8List aad, int compteur, bool dernier, Uint8List chiffre) {
    final aead = ChaCha20Poly1305(ChaCha7539Engine(), Poly1305())
      ..init(
        false,
        AEADParameters(KeyParameter(cle), 128, _nonce(compteur, dernier), aad),
      );
    try {
      final sortie = Uint8List(aead.getOutputSize(chiffre.length));
      var n = aead.processBytes(chiffre, 0, chiffre.length, sortie, 0);
      n += aead.doFinal(sortie, n);
      return Uint8List.sublistView(sortie, 0, n);
    } on InvalidCipherTextException {
      throw _refus(dernier);
    } on ArgumentError catch (e) {
      // pointycastle signale un échec d'authentification par un ArgumentError.
      if (e.message.toString().contains('mac check')) throw _refus(dernier);
      rethrow;
    }
  }
}

/// Le flux chiffré est altéré, tronqué ou ne correspond pas à la clé.
class FluxAltereException implements Exception {
  const FluxAltereException(this.message);
  final String message;

  @override
  String toString() => 'Flux chiffré invalide : $message';
}
