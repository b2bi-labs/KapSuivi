import 'dart:math';
import 'dart:typed_data';

import 'package:pointycastle/digests/sha256.dart';

/// Saisie de pass refusée (longueur, caractère ou somme de contrôle).
class PassInvalideException implements FormatException {
  const PassInvalideException(this.message);

  @override
  final String message;

  @override
  dynamic get source => null;

  @override
  int? get offset => null;

  @override
  String toString() => 'Pass invalide : $message';
}

/// Pass de sauvegarde : secret de 128 bits, encodé en Crockford Base32
/// (26 caractères) suivi d'une somme de contrôle de 2 caractères. Dart pur,
/// sans accès base ni plateforme. Spec `sauvegarde-restauration`, Requirement
/// 1 et design §2.1.
///
/// - Affichage : 28 caractères en 7 groupes de 4 séparés par `-`.
/// - Saisie : insensible à la casse, `-` et espaces ignorés, `O` lu `0`, `I`
///   et `L` lus `1` ; la somme est vérifiée avant toute dérivation de clé.
/// - La clé de chiffrement se dérive des **16 octets**, pas de la chaîne.
class PassSauvegarde {
  PassSauvegarde._(this.octets);

  /// 16 octets aléatoires issus d'une source cryptographique.
  factory PassSauvegarde.generer({Random? alea}) {
    final r = alea ?? Random.secure();
    return PassSauvegarde._(
      Uint8List.fromList(List<int>.generate(tailleOctets, (_) => r.nextInt(256))),
    );
  }

  /// Reconstruit un pass depuis ses 16 octets.
  factory PassSauvegarde.depuisOctets(List<int> octets) {
    if (octets.length != tailleOctets) {
      throw const PassInvalideException('le secret doit faire 16 octets');
    }
    return PassSauvegarde._(Uint8List.fromList(octets));
  }

  /// Reconstruit un pass depuis son secret normalisé (26 caractères, sans
  /// somme de contrôle), tel que stocké en base.
  factory PassSauvegarde.depuisSecret(String secret) {
    return PassSauvegarde._(_decoder(_normaliser(secret), tailleSecret));
  }

  /// Décode une saisie utilisateur (28 caractères avec somme de contrôle).
  /// Lève [PassInvalideException] si la longueur, un caractère ou la somme est
  /// incorrect.
  factory PassSauvegarde.decoder(String saisie) {
    final n = _normaliser(saisie);
    if (n.length != tailleSecret + tailleSomme) {
      throw PassInvalideException(
        'il faut ${tailleSecret + tailleSomme} caractères '
        '(${n.length} saisis)',
      );
    }
    final pass = PassSauvegarde._(_decoder(n.substring(0, tailleSecret), tailleSecret));
    if (n.substring(tailleSecret) != pass.somme) {
      throw const PassInvalideException('somme de contrôle incorrecte');
    }
    return pass;
  }

  static const tailleOctets = 16;
  static const tailleSecret = 26;
  static const tailleSomme = 2;
  static const _alphabet = '0123456789ABCDEFGHJKMNPQRSTVWXYZ';

  /// Les 16 octets du secret (matière première de la dérivation de clé).
  final Uint8List octets;

  /// Secret normalisé de 26 caractères, sans somme (stockage en base).
  String get secret => _encoder(octets);

  /// Somme de contrôle : 2 caractères, issus des 10 premiers bits du SHA-256
  /// des 16 octets.
  String get somme {
    final h = SHA256Digest().process(octets);
    final v = (h[0] << 2) | (h[1] >> 6); // 10 bits
    return _alphabet[(v >> 5) & 31] + _alphabet[v & 31];
  }

  /// Affichage : 28 caractères en 7 groupes de 4 (`XXXX-XXXX-…`).
  String get affichage {
    final s = secret + somme;
    return [for (var i = 0; i < s.length; i += 4) s.substring(i, i + 4)]
        .join('-');
  }

  /// Chaîne sans séparateur, à encoder dans le QR code (même texte que
  /// l'affichage, Requirement 12.3).
  String get pourQr => affichage;

  @override
  bool operator ==(Object other) =>
      other is PassSauvegarde && _egal(octets, other.octets);

  @override
  int get hashCode => Object.hashAll(octets);

  // ── Encodage ───────────────────────────────────────────────────────────

  static String _encoder(Uint8List o) {
    final sb = StringBuffer();
    var tampon = 0;
    var bits = 0;
    for (final b in o) {
      tampon = (tampon << 8) | b;
      bits += 8;
      while (bits >= 5) {
        sb.write(_alphabet[(tampon >> (bits - 5)) & 31]);
        bits -= 5;
      }
      tampon &= (1 << bits) - 1;
    }
    if (bits > 0) sb.write(_alphabet[(tampon << (5 - bits)) & 31]);
    return sb.toString();
  }

  static Uint8List _decoder(String s, int attendu) {
    if (s.length != attendu) {
      throw PassInvalideException('il faut $attendu caractères');
    }
    final sortie = <int>[];
    var tampon = 0;
    var bits = 0;
    for (var i = 0; i < s.length; i++) {
      final v = _alphabet.indexOf(s[i]);
      if (v < 0) {
        throw PassInvalideException('caractère « ${s[i]} » non valide');
      }
      tampon = (tampon << 5) | v;
      bits += 5;
      if (bits >= 8) {
        sortie.add((tampon >> (bits - 8)) & 0xFF);
        bits -= 8;
        tampon &= (1 << bits) - 1;
      }
    }
    // 26 × 5 = 130 bits : les 2 derniers sont du bourrage et doivent être nuls
    // (représentation canonique unique).
    if (tampon != 0 || sortie.length != tailleOctets) {
      throw const PassInvalideException('secret non canonique');
    }
    return Uint8List.fromList(sortie);
  }

  static String _normaliser(String s) {
    final sb = StringBuffer();
    for (final unit in s.toUpperCase().runes) {
      final c = String.fromCharCode(unit);
      if (c == '-' || c.trim().isEmpty) continue;
      sb.write(switch (c) { 'O' => '0', 'I' || 'L' => '1', _ => c });
    }
    return sb.toString();
  }

  static bool _egal(Uint8List a, Uint8List b) {
    if (a.length != b.length) return false;
    var r = 0;
    for (var i = 0; i < a.length; i++) {
      r |= a[i] ^ b[i];
    }
    return r == 0;
  }
}
