// Format des fichiers `.enc` (spec sauvegarde-restauration, R16.5, design §14.2) :
// version 2 (ChaCha20-Poly1305) avec octet de version authentifié. Les versions
// historiques 0 et 1 (AES-GCM) ne sont plus lues (spec securite-cles, 5.2).
import 'dart:math';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:kapsuivi/core/security/format_enc.dart';

Uint8List _octets(int n, int graine) {
  final r = Random(graine);
  return Uint8List.fromList(List<int>.generate(n, (_) => r.nextInt(256)));
}

void main() {
  final cle = _octets(32, 1);
  final autreCle = _octets(32, 2);
  final clair = _octets(1000, 3);

  test('version courante : 2, octet de version en tête, aller-retour', () {
    expect(FormatEnc.versionCourante, 2);
    final f = FormatEnc.chiffrer(clair, cle);
    expect(f[0], 2);
    expect(f.length, clair.length + FormatEnc.surcout);
    expect(FormatEnc.tailleClair(f.length), clair.length);
    expect(FormatEnc.dechiffrer(f, cle), clair);
  });

  test('deux chiffrements du même clair diffèrent (nonce aléatoire)', () {
    expect(FormatEnc.chiffrer(clair, cle), isNot(FormatEnc.chiffrer(clair, cle)));
  });

  test('octet de version authentifié : le modifier fait échouer', () {
    for (final v in [0, 1, 3, 9]) {
      final modifie = Uint8List.fromList(FormatEnc.chiffrer(clair, cle))..[0] = v;
      expect(() => FormatEnc.dechiffrer(modifie, cle),
          throwsA(isA<FormatEncInvalideException>()),
          reason: 'version $v');
    }
  });

  test('altération de chaque zone du fichier : refusée', () {
    final f = FormatEnc.chiffrer(clair, cle);
    for (final i in [1, 5, 13, 40, f.length - 1]) {
      final copie = Uint8List.fromList(f)..[i] ^= 1;
      expect(() => FormatEnc.dechiffrer(copie, cle),
          throwsA(isA<FormatEncInvalideException>()),
          reason: 'octet $i');
    }
  });

  test('mauvaise clé, fichier trop court : refus', () {
    final f = FormatEnc.chiffrer(clair, cle);
    expect(() => FormatEnc.dechiffrer(f, autreCle),
        throwsA(isA<FormatEncInvalideException>()));
    expect(() => FormatEnc.dechiffrer(Uint8List(20), cle),
        throwsA(isA<FormatEncInvalideException>()));
    expect(() => FormatEnc.dechiffrer(Uint8List(0), cle),
        throwsA(isA<FormatEncInvalideException>()));
    expect(FormatEnc.tailleClair(10), isNull);
  });

  test('clair vide', () {
    final f = FormatEnc.chiffrer(Uint8List(0), cle);
    expect(f.length, FormatEnc.tailleMin);
    expect(FormatEnc.dechiffrer(f, cle), isEmpty);
  });
}
