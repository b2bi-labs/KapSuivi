// Pass de sauvegarde : encodage Crockford Base32, somme de contrôle, saisie
// tolérante (spec sauvegarde-restauration, Requirement 1).
import 'dart:math';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:kapsuivi/features/sauvegarde/data/pass_sauvegarde.dart';

void main() {
  test('vecteur connu : 16 octets nuls', () {
    final p = PassSauvegarde.depuisOctets(List.filled(16, 0));
    expect(p.secret, '0' * 26);
    // SHA-256(16 octets nuls) = 3747 08ff… : 10 premiers bits 0011011101.
    expect(p.somme, '6X');
    expect(p.affichage, '0000-0000-0000-0000-0000-0000-006X');
  });

  test('génération : 16 octets, 26 + 2 caractères, 7 groupes de 4', () {
    final p = PassSauvegarde.generer();
    expect(p.octets, hasLength(16));
    expect(p.secret, hasLength(26));
    expect(p.somme, hasLength(2));
    final groupes = p.affichage.split('-');
    expect(groupes, hasLength(7));
    expect(groupes.every((g) => g.length == 4), isTrue);
    expect(p.pourQr, p.affichage);
  });

  test('aller-retour sur de nombreux secrets aléatoires', () {
    final alea = Random(42);
    for (var i = 0; i < 500; i++) {
      final p = PassSauvegarde.generer(alea: alea);
      expect(PassSauvegarde.decoder(p.affichage), p);
      expect(PassSauvegarde.depuisSecret(p.secret), p);
    }
  });

  test('saisie tolérante : minuscules, espaces, sans tirets', () {
    final p = PassSauvegarde.generer(alea: Random(7));
    expect(PassSauvegarde.decoder(p.affichage.toLowerCase()), p);
    expect(PassSauvegarde.decoder(p.affichage.replaceAll('-', ' ')), p);
    expect(PassSauvegarde.decoder(p.secret + p.somme), p);
    expect(PassSauvegarde.decoder('  ${p.affichage}\n'), p);
  });

  test('confusions Crockford : O lu 0, I et L lus 1', () {
    final p = PassSauvegarde.depuisOctets(List.filled(16, 0));
    final saisie = p.affichage.replaceAll('0', 'O');
    expect(PassSauvegarde.decoder(saisie), p);
    final un = PassSauvegarde.depuisSecret('1${'0' * 25}');
    expect(PassSauvegarde.decoder('L${'0' * 25}${un.somme}'), un);
    expect(PassSauvegarde.decoder('i${'0' * 25}${un.somme}'), un);
  });

  test('somme de contrôle incorrecte : refus avant toute dérivation', () {
    final p = PassSauvegarde.generer(alea: Random(1));
    final s = p.secret;
    final fausse = p.somme[0] == '0' ? '1${p.somme[1]}' : '0${p.somme[1]}';
    expect(
      () => PassSauvegarde.decoder(s + fausse),
      throwsA(isA<PassInvalideException>()),
    );
  });

  test('une faute de frappe est détectée', () {
    final p = PassSauvegarde.generer(alea: Random(3));
    final s = p.secret + p.somme;
    final c = s[5] == 'A' ? 'B' : 'A';
    final altere = s.replaceRange(5, 6, c);
    expect(
      () => PassSauvegarde.decoder(altere),
      throwsA(isA<PassInvalideException>()),
    );
  });

  test('longueur et caractères invalides', () {
    expect(() => PassSauvegarde.decoder(''), throwsA(isA<PassInvalideException>()));
    expect(
      () => PassSauvegarde.decoder('0' * 27),
      throwsA(isA<PassInvalideException>()),
    );
    expect(
      () => PassSauvegarde.decoder('0' * 29),
      throwsA(isA<PassInvalideException>()),
    );
    expect(
      () => PassSauvegarde.decoder('U${'0' * 27}'), // U exclu de l'alphabet
      throwsA(isA<PassInvalideException>()),
    );
    expect(
      () => PassSauvegarde.decoder('!${'0' * 27}'),
      throwsA(isA<PassInvalideException>()),
    );
  });

  test('représentation canonique : bits de bourrage non nuls refusés', () {
    // Le dernier caractère ne porte que 3 bits utiles (+ 2 bits de bourrage).
    expect(
      () => PassSauvegarde.depuisSecret('${'0' * 25}1'),
      throwsA(isA<PassInvalideException>()),
    );
    expect(PassSauvegarde.depuisSecret('${'0' * 25}8').octets.last, 2);
  });

  test('octets : taille imposée', () {
    expect(
      () => PassSauvegarde.depuisOctets(Uint8List(15)),
      throwsA(isA<PassInvalideException>()),
    );
  });
}
