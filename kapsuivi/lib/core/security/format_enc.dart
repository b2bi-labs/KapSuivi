import 'dart:math';
import 'dart:typed_data';

import 'package:pointycastle/export.dart';

import 'encryption_service.dart';

/// Résultat d'un déchiffrement de fichier `.enc` : le clair, la version du
/// format lue et le rang de la clé qui a réussi (0 = clé courante).
class ResultatEnc {
  const ResultatEnc(this.clair, this.version, this.indexCle);

  final Uint8List clair;

  /// 0 = ancien format sans octet de version ; 1 et plus = formats versionnés.
  final int version;

  /// Rang dans la liste de clés fournie (0 = courante, 1 = précédente…).
  final int indexCle;
}

/// Le contenu n'est pas un fichier `.enc` valide pour aucune des clés fournies.
class FormatEncInvalideException implements Exception {
  const FormatEncInvalideException(this.message);
  final String message;

  @override
  String toString() => 'Fichier chiffré invalide : $message';
}

/// Format des fichiers `.enc` (médias chiffrés au repos). Spec
/// `sauvegarde-restauration`, Requirement 16.5 et design §14.2.
///
/// - **Version 0** (historique, sans octet de version) :
///   `[iv (12)][ciphertext+tag]`, AES-256-GCM, sans donnée associée.
/// - **Version 1** : `[1][iv (12)][ciphertext+tag]`, AES-256-GCM, avec l'octet
///   de version comme donnée associée.
/// - **Version 2** (courante) : `[2][nonce (12)][ciphertext+tag]`,
///   ChaCha20-Poly1305 (RFC 8439), avec l'octet de version comme donnée
///   associée.
///
/// **Pourquoi la version 2.** L'AES-GCM de `pointycastle` (Dart pur) ne
/// déchiffre qu'à environ 0,8 Mo/s (mesuré, JIT) ; ChaCha20-Poly1305 atteint
/// environ 35 Mo/s dans les mêmes conditions. Le temps d'une sauvegarde, d'une
/// restauration ou d'une migration de plusieurs centaines de photos en dépend.
///
/// La lecture accepte les trois versions, l'écriture produit toujours la
/// version courante. Un fichier est reconnu **par essai** : si le premier octet
/// vaut 1 ou 2, la version correspondante est tentée d'abord, puis la version 0
/// (un ancien fichier dont l'IV commence par 1 ou 2 est ainsi relu
/// correctement ; l'essai raté ne coûte qu'un déchiffrement).
class FormatEnc {
  FormatEnc._();

  static const versionCourante = 2;

  static const _tailleNonce = 12;
  static const _tailleTag = 16;

  /// Taille minimale d'un fichier de version 0.
  static const tailleMinV0 = _tailleNonce + _tailleTag;

  /// Taille minimale d'un fichier versionné (versions 1 et 2).
  static const tailleMinVersionne = 1 + _tailleNonce + _tailleTag;

  /// Surcoût d'un fichier de la version courante par rapport au clair.
  static const surcoutCourant = 1 + _tailleNonce + _tailleTag;

  /// Chiffre [clair] avec [cle] au format de la version courante.
  /// [chiffreur] n'est utilisé que pour les anciennes versions (AES-GCM) ; il
  /// reste en paramètre pour que les appelants n'aient pas à changer.
  static Uint8List chiffrer(
    EncryptionService chiffreur,
    Uint8List clair,
    Uint8List cle,
  ) {
    final nonce = _nonceAleatoire();
    final aead = ChaCha20Poly1305(ChaCha7539Engine(), Poly1305())
      ..init(
        true,
        AEADParameters(KeyParameter(cle), 128, nonce, _aad(versionCourante)),
      );
    final sortie = Uint8List(1 + _tailleNonce + aead.getOutputSize(clair.length));
    sortie[0] = versionCourante;
    sortie.setRange(1, 1 + _tailleNonce, nonce);
    var n = aead.processBytes(clair, 0, clair.length, sortie, 1 + _tailleNonce);
    n += aead.doFinal(sortie, 1 + _tailleNonce + n);
    return Uint8List.sublistView(sortie, 0, 1 + _tailleNonce + n);
  }

  /// Déchiffre [donnees] avec la première clé de [cles] qui convient (rang 0 =
  /// clé courante). Lève [FormatEncInvalideException] si aucune ne convient.
  static ResultatEnc dechiffrer(
    EncryptionService chiffreur,
    Uint8List donnees,
    List<Uint8List> cles,
  ) {
    if (donnees.length < tailleMinV0) {
      throw const FormatEncInvalideException('fichier trop court');
    }
    if (donnees.length >= tailleMinVersionne) {
      final corps = Uint8List.sublistView(donnees, 1);
      switch (donnees[0]) {
        case 2:
          for (var i = 0; i < cles.length; i++) {
            final clair = _essayer(() => _ouvrirChaCha(corps, cles[i], 2));
            if (clair != null) return ResultatEnc(clair, 2, i);
          }
        case 1:
          for (var i = 0; i < cles.length; i++) {
            final clair = _essayer(
              () => chiffreur.decryptBytes(corps, cles[i], aad: _aad(1)),
            );
            if (clair != null) return ResultatEnc(clair, 1, i);
          }
      }
    }
    for (var i = 0; i < cles.length; i++) {
      final clair = _essayer(() => chiffreur.decryptBytes(donnees, cles[i]));
      if (clair != null) return ResultatEnc(clair, 0, i);
    }
    throw const FormatEncInvalideException(
      'authentification impossible (clé inconnue ou fichier altéré)',
    );
  }

  /// Taille du clair d'un fichier **de la version courante** de [tailleFichier]
  /// octets (sans le déchiffrer), ou `null` s'il est trop court.
  static int? tailleClairCourante(int tailleFichier) =>
      tailleFichier < tailleMinVersionne ? null : tailleFichier - surcoutCourant;

  static Uint8List _ouvrirChaCha(Uint8List corps, Uint8List cle, int version) {
    final nonce = Uint8List.sublistView(corps, 0, _tailleNonce);
    final chiffre = Uint8List.sublistView(corps, _tailleNonce);
    final aead = ChaCha20Poly1305(ChaCha7539Engine(), Poly1305())
      ..init(
        false,
        AEADParameters(KeyParameter(cle), 128, nonce, _aad(version)),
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

  static Uint8List _aad(int version) => Uint8List.fromList([version]);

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
