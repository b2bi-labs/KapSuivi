// Aide à la saisie rapide : insertion au curseur et espace automatique.
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kapsuivi/features/bilan/presentation/widgets/saisie/insertion_texte.dart';

TextEditingValue valeur(String texte, [int? debut, int? fin]) =>
    TextEditingValue(
      text: texte,
      selection: debut == null
          ? const TextSelection.collapsed(offset: -1)
          : TextSelection(baseOffset: debut, extentOffset: fin ?? debut),
    );

void main() {
  group('espaceNecessaire', () {
    test('entre deux mots : oui', () {
      expect(espaceNecessaire('douleur', 'à droite'), isTrue);
      expect(espaceNecessaire('douleur.', 'Reprise'), isTrue);
    });

    test('rien avant, rien à ajouter, ou blanc d\'un côté : non', () {
      expect(espaceNecessaire('', 'texte'), isFalse);
      expect(espaceNecessaire('texte', ''), isFalse);
      expect(espaceNecessaire('texte ', 'suite'), isFalse);
      expect(espaceNecessaire('ligne\n', 'suite'), isFalse);
      expect(espaceNecessaire('texte', ' suite'), isFalse);
      expect(espaceNecessaire('texte\u00A0', 'suite'), isFalse);
    });

    test('ponctuation sans espace avant : non', () {
      for (final p in ['.', ',', ')', '…', '\'']) {
        expect(espaceNecessaire('mot', p), isFalse, reason: p);
      }
    });

    test('ponctuation française avec espace avant : oui', () {
      for (final p in [':', ';', '!', '?']) {
        expect(espaceNecessaire('mot', p), isTrue, reason: p);
      }
    });

    test('après une ouvrante ou une apostrophe : non', () {
      expect(espaceNecessaire('(', 'texte'), isFalse);
      expect(espaceNecessaire('l\'', 'épaule'), isFalse);
      expect(espaceNecessaire('l’', 'épaule'), isFalse);
    });
  });

  group('insererTexte', () {
    test('au curseur, avec espace avant si besoin', () {
      final r = insererTexte(valeur('Douleur fin', 8), 'à droite');
      // Déjà un blanc avant le curseur : aucune espace de plus.
      // Inséré avant « fin » : une espace évite de coller le mot suivant, le
      // curseur reste à la fin du texte inséré.
      expect(r.texte, 'Douleur à droite fin');
      expect(r.curseur, 16);

      final r2 = insererTexte(valeur('Douleur', 7), 'à droite');
      expect(r2.texte, 'Douleur à droite');
      expect(r2.curseur, r2.texte.length);
    });

    test('au début : pas d\'espace avant, une espace avant le mot suivant', () {
      final r = insererTexte(valeur('suite', 0), 'Début');
      expect(r.texte, 'Début suite');
      expect(r.curseur, 5);
    });

    test('avant une ponctuation : rien de collé ni d\'espace en trop', () {
      final r = insererTexte(valeur('mot.', 3), 'fort');
      expect(r.texte, 'mot fort.');
      expect(r.curseur, 8);
    });

    test('sélection remplacée', () {
      final r = insererTexte(valeur('abc XYZ def', 4, 7), 'ok');
      expect(r.texte, 'abc ok def');
      expect(r.curseur, 6);
    });

    test('sans curseur : en fin de texte', () {
      final r = insererTexte(valeur('abc'), 'def');
      expect(r.texte, 'abc def');
      expect(r.curseur, 7);
    });

    test('deux boutons de suite : une espace entre les deux', () {
      var v = valeur('', 0);
      for (final t in ['Douleur', 'au repos', '.']) {
        final r = insererTexte(v, t);
        v = TextEditingValue(
            text: r.texte, selection: TextSelection.collapsed(offset: r.curseur));
      }
      expect(v.text, 'Douleur au repos.');
    });
  });

  group('EspaceApresInsertion', () {
    TextEditingValue frappe(TextEditingValue v, String c) => TextEditingValue(
          text: v.text.substring(0, v.selection.start) +
              c +
              v.text.substring(v.selection.end),
          selection:
              TextSelection.collapsed(offset: v.selection.start + c.length),
        );

    test('frappe juste après un bouton : espace ajoutée', () {
      final f = EspaceApresInsertion()..armer(7);
      final avant = valeur('Douleur', 7);
      final r = f.formatEditUpdate(avant, frappe(avant, 'a'));
      expect(r.text, 'Douleur a');
      expect(r.selection.baseOffset, 9);
    });

    test('ponctuation sans espace avant : rien', () {
      final f = EspaceApresInsertion()..armer(7);
      final avant = valeur('Douleur', 7);
      expect(f.formatEditUpdate(avant, frappe(avant, ',')).text, 'Douleur,');
    });

    test('espace tapée : rien de plus', () {
      final f = EspaceApresInsertion()..armer(7);
      final avant = valeur('Douleur', 7);
      expect(f.formatEditUpdate(avant, frappe(avant, ' ')).text, 'Douleur ');
    });

    test('désarmé après la première modification', () {
      final f = EspaceApresInsertion()..armer(7);
      final avant = valeur('Douleur', 7);
      final apres = f.formatEditUpdate(avant, frappe(avant, '.'));
      // Le mot suivant n'est plus modifié.
      expect(f.formatEditUpdate(apres, frappe(apres, 'x')).text, 'Douleur.x');
    });

    test('curseur déplacé ailleurs : pas d\'espace', () {
      final f = EspaceApresInsertion()..armer(7);
      final avant = valeur('Douleur nette', 3);
      expect(f.formatEditUpdate(avant, frappe(avant, 'a')).text,
          'Doualeur nette');
    });

    test('écho identique du système : reste armé', () {
      final f = EspaceApresInsertion()..armer(7);
      final avant = valeur('Douleur', 7);
      f.formatEditUpdate(avant, avant);
      expect(f.formatEditUpdate(avant, frappe(avant, 'a')).text, 'Douleur a');
    });

    test('non armé : valeur inchangée', () {
      final f = EspaceApresInsertion();
      final avant = valeur('Douleur', 7);
      expect(f.formatEditUpdate(avant, frappe(avant, 'a')).text, 'Douleura');
    });
  });
}
