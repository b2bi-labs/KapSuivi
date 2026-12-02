// Format `.ksbak` (spec sauvegarde-restauration, Requirement 7 et 8, design §3) :
// aller-retour, confidentialité de l'en-tête, pass incorrect, altération,
// troncature, chemins refusés, tailles incohérentes.
import 'dart:convert';
import 'dart:math';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:kapsuivi/features/sauvegarde/data/format/format_ksbak.dart';
import 'package:kapsuivi/features/sauvegarde/data/format/metadonnees_ksbak.dart';
import 'package:kapsuivi/features/sauvegarde/data/pass_sauvegarde.dart';
import 'package:kapsuivi/features/sauvegarde/data/recensement.dart';

const _tm = 1024; // petite taille de message : nombreux messages, cas limites
final _pass = PassSauvegarde.depuisOctets(List<int>.generate(16, (i) => i + 1));
final _autrePass = PassSauvegarde.depuisOctets(List<int>.generate(16, (i) => 200 - i));
final _sel = Uint8List.fromList(List<int>.generate(16, (i) => i * 3));
const _uuid = 'uuid-du-pass-0001';

Uint8List _octets(int n, int graine) {
  final r = Random(graine);
  return Uint8List.fromList(List<int>.generate(n, (_) => r.nextInt(256)));
}

MetadonneesKsbak _meta({int taille = 0}) => MetadonneesKsbak(
      schemaVersion: 6,
      appVersion: '0.1.0',
      dateCreation: DateTime.utc(2026, 12, 2, 10, 30),
      nomPraticien: 'DUPONT Jean',
      nomAppareil: 'Tablette cabinet',
      tailleDonnees: taille,
      compteurs: const CompteursSauvegarde(
        patients: 2, traitements: 3, bilans: 4, modeles: 1, scores: 1, fonds: 1, medias: 2,
      ),
    );

EntreeAEcrire _entree(String chemin, Uint8List contenu, {int? tailleMax}) => EntreeAEcrire(
      chemin: chemin,
      tailleMax: tailleMax ?? contenu.length,
      contenu: () => Stream.value(contenu),
    );

Future<Uint8List> _fichier(
  List<EntreeAEcrire> entrees, {
  PassSauvegarde? pass,
  int tailleMessage = _tm,
}) async {
  final b = BytesBuilder();
  await for (final m in FormatKsbak.ecrire(
    pass: pass ?? _pass,
    passUuid: _uuid,
    metadonnees: _meta(),
    entrees: entrees,
    sel: _sel,
    tailleMessage: tailleMessage,
  )) {
    b.add(m);
  }
  return b.takeBytes();
}

/// Fichier au contenu en clair arbitraire (pour fabriquer des fichiers invalides).
Future<Uint8List> _fichierBrut(Stream<List<int>> clair, {int tailleMessage = _tm}) async {
  final b = BytesBuilder();
  await for (final m in FormatKsbak.ecrireBrutPourTests(
    pass: _pass,
    passUuid: _uuid,
    sel: _sel,
    tailleMessage: tailleMessage,
    clair: clair,
  )) {
    b.add(m);
  }
  return b.takeBytes();
}

/// Ouvre le fichier par petits morceaux irréguliers (lecture fragmentée).
Stream<List<int>> Function() _ouvrir(Uint8List f, {int morceau = 333}) => () async* {
      for (var i = 0; i < f.length; i += morceau) {
        yield Uint8List.sublistView(f, i, min(i + morceau, f.length));
      }
    };

Future<({MetadonneesKsbak? meta, Map<String, Uint8List> entrees})> _lire(
  Uint8List fichier, {
  PassSauvegarde? pass,
}) async {
  final ouvrir = _ouvrir(fichier);
  final entete = await FormatKsbak.lireEntete(ouvrir);
  MetadonneesKsbak? meta;
  final entrees = <String, Uint8List>{};
  String? courant;
  final b = BytesBuilder();
  await for (final e in FormatKsbak.lireEntrees(ouvrir, entete, pass ?? _pass)) {
    switch (e) {
      case ElementMetadonnees(:final metadonnees):
        meta = metadonnees;
      case DebutEntreeKsbak(:final chemin):
        courant = chemin;
        b.clear();
      case OctetsEntreeKsbak(:final octets):
        b.add(octets);
      case FinEntreeKsbak():
        entrees[courant!] = b.takeBytes();
    }
  }
  return (meta: meta, entrees: entrees);
}

// Fabrication manuelle du flux en clair.
Uint8List _u16(int v) => (ByteData(2)..setUint16(0, v)).buffer.asUint8List();
Uint8List _u32(int v) => (ByteData(4)..setUint32(0, v)).buffer.asUint8List();

/// Entrée écrite à la main : contenu en morceaux délimités.
/// [morceaux] : longueurs annoncées + octets réellement fournis ; [terminer]
/// ajoute le morceau final de longueur 0.
typedef _EntreeBrute = ({
  String chemin,
  List<({int annonce, Uint8List octets})> morceaux,
  bool terminer,
});

_EntreeBrute _brute(String chemin, Uint8List contenu, {bool terminer = true}) => (
      chemin: chemin,
      morceaux: contenu.isEmpty
          ? const []
          : [(annonce: contenu.length, octets: contenu)],
      terminer: terminer,
    );

Stream<List<int>> _clair(MetadonneesKsbak meta, List<_EntreeBrute> entrees) async* {
  final m = meta.encode();
  yield _u32(m.length);
  yield m;
  for (final e in entrees) {
    final c = utf8.encode(e.chemin);
    yield _u16(c.length);
    yield c;
    for (final p in e.morceaux) {
      yield _u32(p.annonce);
      yield p.octets;
    }
    if (e.terminer) yield _u32(0);
  }
}
void main() {
  final db = _octets(3000, 1);
  final media = _octets(5000, 2);
  final fond = _octets(10, 3);

  List<EntreeAEcrire> entreesTypes() => [
        _entree('db/kapsuivi_db.sqlite', db),
        _entree('media/avatars/a.enc', Uint8List(0)), // entrée vide
        _entree('media/bilans/b.enc', media),
        _entree('body_charts/f.png', fond),
      ];

  test('aller-retour : métadonnées et entrées identiques', () async {
    final f = await _fichier(entreesTypes());
    final r = await _lire(f);

    expect(r.entrees.keys.toList(), [
      'db/kapsuivi_db.sqlite',
      'media/avatars/a.enc',
      'media/bilans/b.enc',
      'body_charts/f.png',
    ]);
    expect(r.entrees['db/kapsuivi_db.sqlite'], db);
    expect(r.entrees['media/avatars/a.enc'], isEmpty);
    expect(r.entrees['media/bilans/b.enc'], media);
    expect(r.entrees['body_charts/f.png'], fond);

    final m = r.meta!;
    expect(m.tailleDonnees, db.length + media.length + fond.length);
    expect(m.nomPraticien, 'DUPONT Jean');
    expect(m.compteurs.patients, 2);
    expect(m.schemaVersion, 6);
    expect(m.dateCreation.toUtc(), DateTime.utc(2026, 12, 2, 10, 30));
  });

  test('taille de message par défaut (1 Mio) : fichier de plusieurs messages',
      () async {
    final gros = _octets(3 * 1024 * 1024 + 17, 9);
    final f = await _fichier(
      [_entree('media/gros.enc', gros), _entree('db/kapsuivi_db.sqlite', db)],
      tailleMessage: FormatKsbak.tailleMessageDefaut,
    );
    final r = await _lire(f);
    expect(r.entrees['media/gros.enc'], gros);
    expect(r.entrees['db/kapsuivi_db.sqlite'], db);
  });

  test('sauvegarde sans aucune entrée', () async {
    final f = await _fichier([]);
    final r = await _lire(f);
    expect(r.entrees, isEmpty);
    expect(r.meta!.tailleDonnees, 0);
  });

  test('en-tête : uuid du pass et sel seuls ; rien de personnel en clair',
      () async {
    final f = await _fichier(entreesTypes());
    final entete = await FormatKsbak.lireEntete(_ouvrir(f));
    expect(entete.passUuid, _uuid);
    expect(entete.sel, _sel);
    expect(entete.tailleMessage, _tm);
    expect(entete.formatVersion, FormatKsbak.versionFormat);

    final texte = latin1.decode(f);
    for (final secret in [
      'DUPONT',
      'Tablette cabinet',
      'kapsuivi_db',
      'avatars',
      'compteurs',
      'nomPraticien',
    ]) {
      expect(texte.contains(secret), isFalse, reason: secret);
    }
    expect(f.sublist(0, 4), FormatKsbak.marque);
  });

  test('pass incorrect : refus sans révéler la cause', () async {
    final f = await _fichier(entreesTypes());
    final entete = await FormatKsbak.lireEntete(_ouvrir(f));

    await expectLater(
      FormatKsbak.lireMetadonnees(_ouvrir(f), entete, _autrePass),
      throwsA(isA<KsbakAltereException>()),
    );
    await expectLater(_lire(f, pass: _autrePass), throwsA(isA<KsbakAltereException>()));

    final bonnes = await FormatKsbak.lireMetadonnees(_ouvrir(f), entete, _pass);
    expect(bonnes.nomAppareil, 'Tablette cabinet');
  });

  test('lireMetadonnees ne lit que le début du fichier', () async {
    final f = await _fichier([_entree('media/gros.enc', _octets(200000, 4))]);
    final entete = await FormatKsbak.lireEntete(_ouvrir(f));
    var lus = 0;
    Stream<List<int>> ouvrirCompte() async* {
      await for (final m in _ouvrir(f, morceau: 500)()) {
        lus += m.length;
        yield m;
      }
    }

    await FormatKsbak.lireMetadonnees(ouvrirCompte, entete, _pass);
    expect(lus, lessThan(f.length ~/ 10));
  });

  test('en-tête modifié (uuid du pass) : le corps refuse de se déchiffrer',
      () async {
    final f = await _fichier(entreesTypes());
    final texte = latin1.decode(f.sublist(0, 200));
    final i = texte.indexOf(_uuid);
    expect(i, greaterThan(0));
    final copie = Uint8List.fromList(f)..[i] ^= 0x01; // « u » → « t »
    final entete = await FormatKsbak.lireEntete(_ouvrir(copie));
    expect(entete.passUuid, isNot(_uuid));
    await expectLater(
      FormatKsbak.lireMetadonnees(_ouvrir(copie), entete, _pass),
      throwsA(isA<KsbakAltereException>()),
    );
  });

  test('marque, version, longueur d\'en-tête invalides', () async {
    final f = await _fichier(entreesTypes());

    final autreMarque = Uint8List.fromList(f)..[0] = 0x58;
    await expectLater(FormatKsbak.lireEntete(_ouvrir(autreMarque)),
        throwsA(isA<KsbakVersionInconnueException>()));

    final autreVersion = Uint8List.fromList(f)..[4] = 2;
    await expectLater(FormatKsbak.lireEntete(_ouvrir(autreVersion)),
        throwsA(isA<KsbakVersionInconnueException>()));

    final longueurFolle = Uint8List.fromList(f)..setRange(5, 9, _u32(0x7FFFFFFF));
    await expectLater(FormatKsbak.lireEntete(_ouvrir(longueurFolle)),
        throwsA(isA<KsbakInvalideException>()));

    await expectLater(FormatKsbak.lireEntete(_ouvrir(Uint8List.sublistView(f, 0, 5))),
        throwsA(isA<KsbakInvalideException>()));
    await expectLater(FormatKsbak.lireEntete(_ouvrir(Uint8List.sublistView(f, 0, 30))),
        throwsA(isA<KsbakInvalideException>()));
    await expectLater(FormatKsbak.lireEntete(_ouvrir(Uint8List(0))),
        throwsA(isA<KsbakInvalideException>()));
  });

  test('en-tête : taille de message hors bornes ou sel invalide', () async {
    Uint8List avec(Map<String, Object?> json) {
      final j = utf8.encode(jsonEncode(json));
      return Uint8List.fromList([...FormatKsbak.marque, 1, ..._u32(j.length), ...j]);
    }

    final base = {
      'formatVersion': 1,
      'passUuid': 'x',
      'sel': base64Encode(_sel),
      'tailleMessage': 1024,
    };
    await FormatKsbak.lireEntete(_ouvrir(avec(base))); // référence valide

    for (final cas in [
      {...base, 'tailleMessage': 10},
      {...base, 'tailleMessage': 1 << 30},
      {...base, 'sel': base64Encode([1, 2, 3])},
      {...base, 'passUuid': ''},
      {...base, 'formatVersion': 2},
    ]) {
      await expectLater(FormatKsbak.lireEntete(_ouvrir(avec(cas))),
          throwsA(isA<KsbakInvalideException>()),
          reason: '$cas');
    }
  });

  test('un octet altéré dans le corps est détecté', () async {
    final f = await _fichier(entreesTypes());
    final entete = await FormatKsbak.lireEntete(_ouvrir(f));
    for (final i in [
      entete.octets.length + 3,
      entete.octets.length + _tm + 20,
      f.length ~/ 2,
      f.length - 1,
    ]) {
      final copie = Uint8List.fromList(f)..[i] ^= 0x01;
      await expectLater(_lire(copie), throwsA(isA<KsbakAltereException>()),
          reason: 'octet $i');
    }
  });

  test('troncature à n\'importe quel endroit du corps : détectée', () async {
    final f = await _fichier(entreesTypes());
    final entete = await FormatKsbak.lireEntete(_ouvrir(f));
    final debutCorps = entete.octets.length;
    const m = _tm + 16;
    final coupes = <int>{
      debutCorps + 1,
      debutCorps + 15,
      debutCorps + m, // exactement à la frontière du premier message
      debutCorps + m + 1,
      debutCorps + 2 * m,
      f.length - 17, // retire le dernier message
      f.length - 16,
      f.length - 1,
    };
    for (final c in coupes) {
      await expectLater(_lire(Uint8List.sublistView(f, 0, c)), throwsA(isA<KsbakInvalideException>()),
          reason: 'coupé à $c');
    }
  });

  test('octets ajoutés après le dernier message : refusés', () async {
    final f = await _fichier(entreesTypes());
    await expectLater(_lire(Uint8List.fromList([...f, 1, 2, 3])),
        throwsA(isA<KsbakInvalideException>()));
    final autre = await _fichier([_entree('db/kapsuivi_db.sqlite', db)]);
    final entete = await FormatKsbak.lireEntete(_ouvrir(autre));
    // Corps d'un autre fichier collé à la suite.
    await expectLater(
      _lire(Uint8List.fromList([...f, ...autre.sublist(entete.octets.length)])),
      throwsA(isA<KsbakInvalideException>()),
    );
  });

  group('chemins refusés à la lecture', () {
    for (final chemin in [
      '../evil.enc',
      '/etc/passwd',
      'media/../db/kapsuivi_db.sqlite',
      'media/../../x.enc',
      r'media\a.enc',
      'C:/x.enc',
      'media/a.txt', // un média finit par .enc
      'media/.enc/..',
      'media//a.enc',
      'db/autre.sqlite',
      'body_charts/sous/f.png',
      'body_charts',
      'autre/f.png',
      './media/a.enc',
      'media/a\u0000.enc',
    ]) {
      test('« ${chemin.replaceAll('\u0000', '\\0')} »', () async {
        final contenu = _octets(10, 5);
        final f = await _fichierBrut(_clair(
          _meta(taille: contenu.length),
          [_brute(chemin, contenu)],
        ));
        await expectLater(_lire(f), throwsA(isA<KsbakInvalideException>()));
      });
    }
  });

  test('chemin en double refusé', () async {
    final c = _octets(5, 1);
    final f = await _fichierBrut(_clair(_meta(taille: 10), [
      _brute('media/a.enc', c),
      _brute('media/a.enc', c),
    ]));
    await expectLater(_lire(f), throwsA(isA<KsbakInvalideException>()));
  });

  group('contenu délimité et majorant de taille', () {
    test('contenu cumulé supérieur au majorant des métadonnées', () async {
      final f = await _fichierBrut(_clair(
        _meta(taille: 50),
        [_brute('media/a.enc', _octets(100, 1))],
      ));
      await expectLater(_lire(f), throwsA(isA<KsbakInvalideException>()));
    });

    test('majorant au total de plusieurs entrées dépassé par la dernière',
        () async {
      final f = await _fichierBrut(_clair(_meta(taille: 150), [
        _brute('media/a.enc', _octets(100, 1)),
        _brute('media/b.enc', _octets(100, 2)),
      ]));
      await expectLater(_lire(f), throwsA(isA<KsbakInvalideException>()));
    });

    test('majorant supérieur au contenu réel : accepté (c\'est un majorant)',
        () async {
      final c = _octets(100, 1);
      final f = await _fichierBrut(_clair(
        _meta(taille: 100000),
        [_brute('media/a.enc', c)],
      ));
      final r = await _lire(f);
      expect(r.entrees['media/a.enc'], c);
    });

    test('morceau annoncé plus long que les octets fournis : fichier tronqué',
        () async {
      final f = await _fichierBrut(_clair(_meta(taille: 100), [
        (
          chemin: 'media/a.enc',
          morceaux: [(annonce: 100, octets: _octets(60, 1))],
          terminer: false,
        ),
      ]));
      await expectLater(_lire(f), throwsA(isA<KsbakInvalideException>()));
    });

    test('terminateur d\'entrée absent : fichier tronqué', () async {
      final f = await _fichierBrut(_clair(
        _meta(taille: 100),
        [_brute('media/a.enc', _octets(60, 1), terminer: false)],
      ));
      await expectLater(_lire(f), throwsA(isA<KsbakInvalideException>()));
    });

    test('morceau démesuré (4 Gio annoncés)', () async {
      final f = await _fichierBrut(_clair(_meta(taille: 100), [
        (
          chemin: 'media/a.enc',
          morceaux: [(annonce: 0xFFFFFFFF, octets: Uint8List(0))],
          terminer: false,
        ),
      ]));
      await expectLater(_lire(f), throwsA(isA<KsbakInvalideException>()));
    });

    test('plusieurs morceaux par entrée, y compris un grand contenu', () async {
      final a = _octets(10, 1);
      final b = _octets(20, 2);
      final f = await _fichierBrut(_clair(_meta(taille: 100), [
        (
          chemin: 'media/a.enc',
          morceaux: [
            (annonce: a.length, octets: a),
            (annonce: b.length, octets: b),
          ],
          terminer: true,
        ),
      ]));
      final r = await _lire(f);
      expect(r.entrees['media/a.enc'], Uint8List.fromList([...a, ...b]));
    });

    test('métadonnées absentes ou illisibles', () async {
      final f = await _fichierBrut(Stream.value(_u32(5)));
      await expectLater(_lire(f), throwsA(isA<KsbakInvalideException>()));
      final g = await _fichierBrut(Stream.value([..._u32(3), 0x7B, 0x7D, 0x7D]));
      await expectLater(_lire(g), throwsA(isA<KsbakInvalideException>()));
    });
  });

  group('écriture', () {
    Future<void> ecrire(List<EntreeAEcrire> e) => FormatKsbak.ecrire(
          pass: _pass,
          passUuid: _uuid,
          metadonnees: _meta(),
          entrees: e,
          sel: _sel,
          tailleMessage: _tm,
        ).drain<void>();

    test('chemin refusé', () async {
      await expectLater(ecrire([_entree('../x.enc', Uint8List(1))]),
          throwsA(isA<KsbakEcritureException>()));
    });

    test('chemin en double', () async {
      await expectLater(
        ecrire([_entree('media/a.enc', Uint8List(1)), _entree('media/a.enc', Uint8List(1))]),
        throwsA(isA<KsbakEcritureException>()),
      );
    });

    test('contenu plus grand que le majorant : erreur ; plus petit : accepté',
        () async {
      await expectLater(ecrire([_entree('media/a.enc', Uint8List(9), tailleMax: 8)]),
          throwsA(isA<KsbakEcritureException>()));
      await ecrire([_entree('media/a.enc', Uint8List(5), tailleMax: 8)]);
    });

    test('un contenu plus petit que son majorant se relit à l\'identique',
        () async {
      final c = _octets(300, 7);
      final f = await _fichier([_entree('media/a.enc', c, tailleMax: 100000)]);
      final r = await _lire(f);
      expect(r.entrees['media/a.enc'], c);
      expect(r.meta!.tailleDonnees, 100000);
    });
  });
  test('deux écritures identiques diffèrent (sel aléatoire par défaut)', () async {
    Future<Uint8List> une() async {
      final b = BytesBuilder();
      await for (final m in FormatKsbak.ecrire(
        pass: _pass,
        passUuid: _uuid,
        metadonnees: _meta(),
        entrees: [_entree('db/kapsuivi_db.sqlite', db)],
      )) {
        b.add(m);
      }
      return b.takeBytes();
    }

    expect(await une(), isNot(await une()));
  });
}
