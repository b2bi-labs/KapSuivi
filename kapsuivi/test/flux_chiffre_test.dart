// Prototype P2 : flux chiffré par messages (spec sauvegarde-restauration,
// design §3.2). Propriétés vérifiées : aller-retour, détection d'altération, de
// réordonnancement, de troncature, d'ajout, mauvaise clé / mauvais en-tête.
import 'dart:math';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:kapsuivi/features/sauvegarde/data/format/flux_chiffre.dart';
import 'package:pointycastle/export.dart' hide Digest;

const _t = 64; // petite taille de message pour couvrir les cas limites

Uint8List _donnees(int n, [int graine = 1]) {
  final r = Random(graine);
  return Uint8List.fromList(List<int>.generate(n, (_) => r.nextInt(256)));
}

Uint8List _cle([int graine = 7]) => FluxChiffre.deriverCle(_donnees(16, graine), _donnees(16, 99));
final _aad = Uint8List.fromList('KSBK-en-tete'.codeUnits);

Future<Uint8List> _chiffrer(Uint8List clair,
    {Uint8List? cle, Uint8List? aad, int morceau = 13}) async {
  final b = BytesBuilder();
  await for (final m in FluxChiffre.chiffrer(
    _morceaux(clair, morceau),
    cle: cle ?? _cle(),
    aad: aad ?? _aad,
    tailleMessage: _t,
  )) {
    b.add(m);
  }
  return b.takeBytes();
}

Future<Uint8List> _dechiffrer(Uint8List chiffre,
    {Uint8List? cle, Uint8List? aad, int morceau = 17}) async {
  final b = BytesBuilder();
  await for (final m in FluxChiffre.dechiffrer(
    _morceaux(chiffre, morceau),
    cle: cle ?? _cle(),
    aad: aad ?? _aad,
    tailleMessage: _t,
  )) {
    b.add(m);
  }
  return b.takeBytes();
}

Stream<List<int>> _morceaux(Uint8List o, int taille) async* {
  for (var i = 0; i < o.length; i += taille) {
    yield Uint8List.sublistView(o, i, min(i + taille, o.length));
  }
}

void main() {
  test('aller-retour sur les tailles limites', () async {
    for (final n in [0, 1, _t - 1, _t, _t + 1, 2 * _t, 2 * _t + 1, 5 * _t + 7]) {
      final clair = _donnees(n);
      final chiffre = await _chiffrer(clair);
      expect(await _dechiffrer(chiffre), clair, reason: 'taille $n');
    }
  });

  test('taille chiffrée : 16 octets d\'étiquette par message', () async {
    expect((await _chiffrer(_donnees(0))).length, 16);
    expect((await _chiffrer(_donnees(_t))).length, _t + 16);
    expect((await _chiffrer(_donnees(_t + 1))).length, _t + 16 + 1 + 16);
  });

  test('le découpage en entrée ne change pas le résultat', () async {
    final clair = _donnees(3 * _t + 5);
    final a = await _chiffrer(clair, morceau: 1);
    final b = await _chiffrer(clair, morceau: 1000);
    expect(a, b);
  });

  test('un octet altéré est détecté, quel que soit l\'emplacement', () async {
    final chiffre = await _chiffrer(_donnees(3 * _t + 5));
    for (final i in [0, 5, _t + 16, chiffre.length ~/ 2, chiffre.length - 1]) {
      final copie = Uint8List.fromList(chiffre)..[i] ^= 0x01;
      await expectLater(_dechiffrer(copie), throwsA(isA<FluxAltereException>()),
          reason: 'octet $i');
    }
  });

  test('troncature : dernier message retiré, ou flux coupé', () async {
    final clair = _donnees(3 * _t + 5);
    final chiffre = await _chiffrer(clair);
    final dernier = 5 + 16;

    // Dernier message retiré : le précédent n'est pas marqué « final ».
    await expectLater(
      _dechiffrer(Uint8List.sublistView(chiffre, 0, chiffre.length - dernier)),
      throwsA(isA<FluxAltereException>()),
    );
    // Coupé au milieu d'un message.
    await expectLater(
      _dechiffrer(Uint8List.sublistView(chiffre, 0, chiffre.length - 3)),
      throwsA(isA<FluxAltereException>()),
    );
    // Réduit à moins d'une étiquette.
    await expectLater(
      _dechiffrer(Uint8List.sublistView(chiffre, 0, 10)),
      throwsA(isA<FluxAltereException>()),
    );
    await expectLater(
        _dechiffrer(Uint8List(0)), throwsA(isA<FluxAltereException>()));
  });

  test('troncature à une frontière de message, flux de taille multiple', () async {
    final chiffre = await _chiffrer(_donnees(2 * _t));
    // Premier message seul : serait « final » s'il n'était pas marqué non final.
    await expectLater(
      _dechiffrer(Uint8List.sublistView(chiffre, 0, _t + 16)),
      throwsA(isA<FluxAltereException>()),
    );
  });

  test('octets ajoutés après le dernier message : refusés', () async {
    final chiffre = await _chiffrer(_donnees(2 * _t + 3));
    final plus = Uint8List.fromList([...chiffre, 1, 2, 3]);
    await expectLater(_dechiffrer(plus), throwsA(isA<FluxAltereException>()));
    final autreMessage =
        Uint8List.fromList([...chiffre, ...await _chiffrer(_donnees(10))]);
    await expectLater(
        _dechiffrer(autreMessage), throwsA(isA<FluxAltereException>()));
  });

  test('messages échangés ou dupliqués : refusés', () async {
    final chiffre = await _chiffrer(_donnees(4 * _t));
    const m = _t + 16;
    Uint8List msg(int i) => Uint8List.sublistView(chiffre, i * m, (i + 1) * m);

    // Le flux de 4 messages pleins a un dernier message plein (m octets).
    final echange = Uint8List.fromList([...msg(1), ...msg(0), ...msg(2), ...msg(3)]);
    await expectLater(_dechiffrer(echange), throwsA(isA<FluxAltereException>()));

    final duplique = Uint8List.fromList([...msg(0), ...msg(0), ...msg(1), ...msg(2), ...msg(3)]);
    await expectLater(_dechiffrer(duplique), throwsA(isA<FluxAltereException>()));
  });

  test('mauvaise clé et en-tête modifié : refusés', () async {
    final chiffre = await _chiffrer(_donnees(2 * _t));
    await expectLater(_dechiffrer(chiffre, cle: _cle(8)),
        throwsA(isA<FluxAltereException>()));
    final aad2 = Uint8List.fromList('KSBK-en-tetE'.codeUnits);
    await expectLater(_dechiffrer(chiffre, aad: aad2),
        throwsA(isA<FluxAltereException>()));
  });

  test('dérivation : dépend du pass et du sel', () {
    final p = _donnees(16, 1);
    final s = _donnees(16, 2);
    final k = FluxChiffre.deriverCle(p, s);
    expect(k, hasLength(32));
    expect(FluxChiffre.deriverCle(p, s), k);
    expect(FluxChiffre.deriverCle(_donnees(16, 3), s), isNot(k));
    expect(FluxChiffre.deriverCle(p, _donnees(16, 4)), isNot(k));
  });

  test('vecteur ChaCha20-Poly1305 (RFC 8439 §2.8.2) : primitive correcte', () {
    // Valide l'implémentation de pointycastle contre le vecteur officiel.
    Uint8List h(String s) => Uint8List.fromList(
        [for (var i = 0; i < s.length; i += 2) int.parse(s.substring(i, i + 2), radix: 16)]);
    final cle = h('808182838485868788898a8b8c8d8e8f909192939495969798999a9b9c9d9e9f');
    final nonce = h('070000004041424344454647');
    final aad = h('50515253c0c1c2c3c4c5c6c7');
    final clair = Uint8List.fromList(
        ("Ladies and Gentlemen of the class of '99: If I could offer you only one tip for the future, sunscreen would be it.")
            .codeUnits);
    final aead = ChaCha20Poly1305(ChaCha7539Engine(), Poly1305())
      ..init(true, AEADParameters(KeyParameter(cle), 128, nonce, aad));
    final c = Uint8List(aead.getOutputSize(clair.length));
    final n = aead.processBytes(clair, 0, clair.length, c, 0) + 0;
    aead.doFinal(c, n);
    expect(c.sublist(c.length - 16),
        h('1ae10b594f09e26a7e902ecbd0600691')); // étiquette attendue
    expect(c.sublist(0, 16), h('d31a8d34648e60db7b86afbc53ef7ec2'));
  });
}
