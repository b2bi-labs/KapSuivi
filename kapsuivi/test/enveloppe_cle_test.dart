// Enveloppe de la clé maître (spec securite-cles, tâches 3.1 et 3.6) : format,
// plancher d'itérations (pas de rétrogradation), altérations, somme de contrôle.
import 'dart:convert';
import 'dart:math';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:kapsuivi/core/security/derivation_pin.dart';
import 'package:kapsuivi/core/security/enveloppe_cle.dart';

import 'helpers_pin.dart';

void main() {
  final cle = cleDeTest(5);
  final bonPin = pin(pinBon);

  Future<Uint8List> sceller({int iterations = iterationsTest, Uint8List? p}) =>
      EnveloppeCle.sceller(
        cleMaitre: cle,
        pin: p ?? bonPin,
        derivation: derivationTest,
        iterations: iterations,
        hasard: Random(1),
      );

  Future<Uint8List> ouvrir(
    Uint8List enveloppe, {
    Uint8List? p,
    int iterationsMin = iterationsTest,
    DerivationPin? derivation,
  }) =>
      EnveloppeCle.ouvrir(
        enveloppe: enveloppe,
        pin: p ?? bonPin,
        derivation: derivation ?? derivationTest,
        iterationsMin: iterationsMin,
      );

  String hex(Uint8List o) =>
      o.map((b) => b.toRadixString(16).padLeft(2, '0')).join();

  group('dérivation PBKDF2-HMAC-SHA256 (vecteurs connus)', () {
    final mdp = Uint8List.fromList(utf8.encode('password'));
    final sel = Uint8List.fromList(utf8.encode('salt'));

    test('1 itération', () {
      expect(
        hex(derivationPinSynchrone(mdp, sel, 1)),
        '120fb6cffcf8b32c43e7225256c4f837a86548c92ccc35480805987cb70be17b',
      );
    });

    test('2 itérations', () {
      expect(
        hex(derivationPinSynchrone(mdp, sel, 2)),
        'ae4d0c95af6b46d32d0adff928f06dd02a303f8ef3c251dfd6e2d85a95474c43',
      );
    });
  });

  group('format', () {
    test('98 octets, version 1, itérations annoncées en clair', () async {
      final e = await sceller(iterations: 4321);
      expect(e, hasLength(EnveloppeCle.taille));
      expect(EnveloppeCle.taille, 98);
      expect(e[0], 1);
      expect(e[1], 1);
      expect(ByteData.sublistView(e).getUint32(2), 4321);
    });

    test('la clé ne figure pas en clair dans l\'enveloppe', () async {
      final e = await sceller();
      expect(hex(e).contains(hex(cle)), isFalse);
    });

    test('deux enveloppes de la même clé diffèrent (sel et nonce aléatoires)',
        () async {
      final a = await EnveloppeCle.sceller(
          cleMaitre: cle, pin: bonPin, derivation: derivationTest,
          iterations: iterationsTest);
      final b = await EnveloppeCle.sceller(
          cleMaitre: cle, pin: bonPin, derivation: derivationTest,
          iterations: iterationsTest);
      expect(a, isNot(b));
    });

    test('aller-retour : la clé est restituée à l\'identique', () async {
      final e = await sceller();
      expect(await ouvrir(e), cle);
    });
  });

  group('PIN', () {
    test('mauvais PIN : PinIncorrectException', () async {
      final e = await sceller();
      await expectLater(
        ouvrir(e, p: pin(pinMauvais)),
        throwsA(isA<PinIncorrectException>()),
      );
    });

    test('PIN qui ne diffère que d\'un chiffre : refusé', () async {
      final e = await sceller();
      await expectLater(
        ouvrir(e, p: pin('12345679')),
        throwsA(isA<PinIncorrectException>()),
      );
    });
  });

  group('plancher d\'itérations (pas de rétrogradation)', () {
    test('une enveloppe qui annonce moins que le plancher est refusée sans '
        'dériver', () async {
      final e = await sceller(iterations: 1000);
      var derivations = 0;
      await expectLater(
        ouvrir(
          e,
          iterationsMin: EnveloppeCle.iterationsParDefaut,
          derivation: (p, s, i) async {
            derivations++;
            return derivationTest(p, s, i);
          },
        ),
        throwsA(isA<EnveloppeInutilisableException>()),
      );
      expect(derivations, 0, reason: 'refus avant tout calcul');
    });

    test('une enveloppe qui annonce davantage est acceptée', () async {
      final e = await sceller(iterations: 2000);
      expect(await ouvrir(e, iterationsMin: 1000), cle);
    });

    test('un nombre d\'itérations démesuré est refusé (déni de service)',
        () async {
      final e = await sceller();
      ByteData.sublistView(e).setUint32(2, EnveloppeCle.iterationsMax + 1);
      await expectLater(
        ouvrir(e),
        throwsA(isA<EnveloppeInutilisableException>()),
      );
    });

    test('abaisser le nombre d\'itérations dans l\'en-tête fait échouer '
        'l\'authentification', () async {
      final e = await sceller(iterations: 2000);
      ByteData.sublistView(e).setUint32(2, 1000);
      // Au-dessus du plancher de ce test, mais plus celui du scellement : la
      // dérivation donne une autre clé, l'étiquette ne correspond pas.
      await expectLater(
        ouvrir(e, iterationsMin: 1000),
        throwsA(isA<PinIncorrectException>()),
      );
    });
  });

  group('altérations', () {
    test('tout octet modifié est détecté', () async {
      final e = await sceller();
      for (var i = 0; i < e.length; i++) {
        final copie = Uint8List.fromList(e)..[i] ^= 0x01;
        await expectLater(
          ouvrir(copie),
          throwsA(anyOf(
            isA<PinIncorrectException>(),
            isA<EnveloppeInutilisableException>(),
          )),
          reason: 'octet $i',
        );
      }
    });

    test('version inconnue, dérivation inconnue, mauvaise taille : '
        'inutilisable', () async {
      final e = await sceller();
      final v = Uint8List.fromList(e)..[0] = 2;
      final d = Uint8List.fromList(e)..[1] = 9;
      await expectLater(
          ouvrir(v), throwsA(isA<EnveloppeInutilisableException>()));
      await expectLater(
          ouvrir(d), throwsA(isA<EnveloppeInutilisableException>()));
      await expectLater(ouvrir(Uint8List.sublistView(e, 0, 97)),
          throwsA(isA<EnveloppeInutilisableException>()));
      await expectLater(ouvrir(Uint8List(0)),
          throwsA(isA<EnveloppeInutilisableException>()));
    });
  });

  group('valeur rangée (enveloppe + somme de contrôle)', () {
    test('aller-retour', () async {
      final e = await sceller();
      expect(
        EnveloppeCle.depuisValeurStockee(EnveloppeCle.versValeurStockee(e)),
        e,
      );
    });

    test('octet de l\'enveloppe modifié : somme de contrôle fausse', () async {
      final e = await sceller();
      final modifiee = Uint8List.fromList(e)..[60] ^= 0xFF;
      final somme = EnveloppeCle.versValeurStockee(e).split(':')[1];
      expect(
        () => EnveloppeCle.depuisValeurStockee(
            '${base64Encode(modifiee)}:$somme'),
        throwsA(isA<EnveloppeInutilisableException>()),
      );
    });

    test('valeur tronquée ou mal formée', () async {
      final v = EnveloppeCle.versValeurStockee(await sceller());
      for (final mauvaise in [
        '',
        'abc',
        v.substring(0, v.length - 3),
        v.split(':')[0],
        '$v:en-trop',
        '!!!:00',
      ]) {
        expect(
          () => EnveloppeCle.depuisValeurStockee(mauvaise),
          throwsA(isA<EnveloppeInutilisableException>()),
          reason: mauvaise,
        );
      }
    });
  });
}
