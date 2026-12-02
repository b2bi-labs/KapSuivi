// Format des fichiers `.enc` (spec sauvegarde-restauration, R16.5, design §14.2) :
// version 2 (ChaCha20-Poly1305) avec octet de version authentifié, lecture des
// versions 1 (AES-GCM versionné) et 0 (historique), double clé.
import 'dart:math';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:kapsuivi/core/security/encryption_service.dart';
import 'package:kapsuivi/core/security/format_enc.dart';
import 'package:pointycastle/export.dart';

Uint8List _octets(int n, int graine) {
  final r = Random(graine);
  return Uint8List.fromList(List<int>.generate(n, (_) => r.nextInt(256)));
}

/// Fichier au format historique (version 0) avec un IV imposé.
Uint8List _versionZero(Uint8List clair, Uint8List cle, Uint8List iv) {
  final aes = GCMBlockCipher(AESEngine())
    ..init(true, AEADParameters(KeyParameter(cle), 128, iv, Uint8List(0)));
  return Uint8List.fromList([...iv, ...aes.process(clair)]);
}

void main() {
  final enc = EncryptionService();
  final cle = _octets(32, 1);
  final autreCle = _octets(32, 2);
  final clair = _octets(1000, 3);

  Uint8List versionUn(Uint8List clair, Uint8List cle) => Uint8List.fromList([
        1,
        ...enc.encryptBytes(clair, cle, aad: Uint8List.fromList([1])),
      ]);

  test('version courante : 2, octet de version en tête, aller-retour', () {
    expect(FormatEnc.versionCourante, 2);
    final f = FormatEnc.chiffrer(enc, clair, cle);
    expect(f[0], 2);
    expect(f.length, clair.length + FormatEnc.surcoutCourant);
    expect(FormatEnc.tailleClairCourante(f.length), clair.length);

    final r = FormatEnc.dechiffrer(enc, f, [cle]);
    expect(r.clair, clair);
    expect(r.version, 2);
    expect(r.indexCle, 0);
  });

  test('deux chiffrements du même clair diffèrent (nonce aléatoire)', () {
    expect(FormatEnc.chiffrer(enc, clair, cle), isNot(FormatEnc.chiffrer(enc, clair, cle)));
  });

  test('version 1 (AES-GCM versionné) : lue, signalée version 1', () {
    final r = FormatEnc.dechiffrer(enc, versionUn(clair, cle), [cle]);
    expect(r.clair, clair);
    expect(r.version, 1);
  });

  test('version 0 (sans octet de version) : lue, signalée version 0', () {
    final ancien = enc.encryptBytes(clair, cle);
    final r = FormatEnc.dechiffrer(enc, ancien, [cle]);
    expect(r.clair, clair);
    expect(r.version, 0);
  });

  test('ancien fichier dont l\'IV commence par 1 ou 2 : relu quand même', () {
    for (final premier in [1, 2]) {
      final iv = Uint8List.fromList([premier, ...List.filled(11, 7)]);
      final ancien = _versionZero(clair, cle, iv);
      expect(ancien[0], premier);
      final r = FormatEnc.dechiffrer(enc, ancien, [cle]);
      expect(r.clair, clair, reason: 'IV commençant par $premier');
      expect(r.version, 0);
    }
  });

  test('octet de version authentifié : le modifier fait échouer', () {
    for (final f in [
      FormatEnc.chiffrer(enc, clair, cle),
      versionUn(clair, cle),
    ]) {
      final modifie = Uint8List.fromList(f);
      modifie[0] = modifie[0] == 2 ? 1 : 2; // 2 ↔ 1 : mauvais algorithme/AAD
      expect(() => FormatEnc.dechiffrer(enc, modifie, [cle]),
          throwsA(isA<FormatEncInvalideException>()));
      modifie[0] = 9;
      expect(() => FormatEnc.dechiffrer(enc, modifie, [cle]),
          throwsA(isA<FormatEncInvalideException>()));
    }
  });

  test('altération d\'un octet du corps : refusée, dans les trois versions', () {
    for (final f in [
      FormatEnc.chiffrer(enc, clair, cle),
      versionUn(clair, cle),
      enc.encryptBytes(clair, cle),
    ]) {
      final copie = Uint8List.fromList(f)..[40] ^= 1;
      expect(() => FormatEnc.dechiffrer(enc, copie, [cle]),
          throwsA(isA<FormatEncInvalideException>()));
    }
  });

  test('double clé : la précédente est essayée après la courante', () {
    final avecAncienne = FormatEnc.chiffrer(enc, clair, autreCle);
    final r = FormatEnc.dechiffrer(enc, avecAncienne, [cle, autreCle]);
    expect(r.clair, clair);
    expect(r.indexCle, 1);
    expect(r.version, 2);

    final courante = FormatEnc.chiffrer(enc, clair, cle);
    expect(FormatEnc.dechiffrer(enc, courante, [cle, autreCle]).indexCle, 0);
  });

  test('aucune clé ne convient, ou fichier trop court : refus', () {
    final f = FormatEnc.chiffrer(enc, clair, cle);
    expect(() => FormatEnc.dechiffrer(enc, f, [autreCle]),
        throwsA(isA<FormatEncInvalideException>()));
    expect(() => FormatEnc.dechiffrer(enc, f, []),
        throwsA(isA<FormatEncInvalideException>()));
    expect(() => FormatEnc.dechiffrer(enc, Uint8List(20), [cle]),
        throwsA(isA<FormatEncInvalideException>()));
    expect(FormatEnc.tailleClairCourante(10), isNull);
  });

  test('clair vide', () {
    final f = FormatEnc.chiffrer(enc, Uint8List(0), cle);
    expect(f.length, FormatEnc.tailleMinVersionne);
    expect(FormatEnc.dechiffrer(enc, f, [cle]).clair, isEmpty);
  });

  test('la version courante est bien plus rapide que l\'AES-GCM de pointycastle',
      () {
    // Garde de non-régression sur le choix de la version 2 : sur 256 Kio,
    // ChaCha20-Poly1305 doit rester plusieurs fois plus rapide.
    final gros = _octets(256 * 1024, 4);
    final v2 = FormatEnc.chiffrer(enc, gros, cle);
    final v1 = versionUn(gros, cle);

    final t2 = Stopwatch()..start();
    FormatEnc.dechiffrer(enc, v2, [cle]);
    final dt2 = t2.elapsedMicroseconds;
    final t1 = Stopwatch()..start();
    FormatEnc.dechiffrer(enc, v1, [cle]);
    final dt1 = t1.elapsedMicroseconds;
    expect(dt2 * 3, lessThan(dt1), reason: 'v2 $dt2 µs, v1 $dt1 µs');
  });
}
