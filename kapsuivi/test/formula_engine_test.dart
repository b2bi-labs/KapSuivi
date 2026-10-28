import 'package:flutter_test/flutter_test.dart';
import 'package:kapsuivi/core/common/formula/formula.dart';

void main() {
  const engine = FormulaEngine();

  double evalOk(String src, [Map<String, double> vals = const {}]) {
    final r = engine.evaluate(src, vals);
    expect(r.isSuccess, isTrue, reason: 'attendu succès pour "$src" : ${r.error}');
    return r.value!;
  }

  FormulaError evalErr(String src, [Map<String, double> vals = const {}]) {
    final r = engine.evaluate(src, vals);
    expect(r.isSuccess, isFalse, reason: 'attendu erreur pour "$src"');
    return r.error!;
  }

  group('arithmétique', () {
    test('littéraux et opérateurs de base', () {
      expect(evalOk('1 + 2'), 3);
      expect(evalOk('10 - 4'), 6);
      expect(evalOk('3 * 4'), 12);
      expect(evalOk('12 / 4'), 3);
      expect(evalOk('3.5 + 1.5'), 5);
    });

    test('priorités et parenthèses', () {
      expect(evalOk('2 + 3 * 4'), 14);
      expect(evalOk('(2 + 3) * 4'), 20);
      expect(evalOk('2 * 3 + 4 * 5'), 26);
    });

    test('négation unaire', () {
      expect(evalOk('-5 + 2'), -3);
      expect(evalOk('-(2 + 3)'), -5);
      expect(evalOk('--3'), 3);
    });

    test('MOD (insensible à la casse)', () {
      expect(evalOk('10 MOD 3'), 1);
      expect(evalOk('10 mod 4'), 2);
      expect(evalOk('9 MOD 3'), 0);
    });
  });

  group('références de sous-champs', () {
    test('substitution des valeurs', () {
      expect(evalOk('q1 + q2', {'q1': 2, 'q2': 5}), 7);
      expect(evalOk('(a + b) / 2', {'a': 4, 'b': 6}), 5);
    });

    test('référence inconnue → erreur dédiée', () {
      final e = evalErr('q1 + q2', {'q1': 2});
      expect(e.kind, FormulaErrorKind.unknownReference);
    });
  });

  group('fonctions', () {
    test('MIN / MAX variadiques', () {
      expect(evalOk('MIN(3, 1, 2)'), 1);
      expect(evalOk('MAX(3, 1, 2)'), 3);
      expect(evalOk('min(a, b)', {'a': 7, 'b': 4}), 4);
    });

    test('IF ternaire', () {
      expect(evalOk('IF(1, 10, 20)'), 10);
      expect(evalOk('IF(0, 10, 20)'), 20);
      expect(evalOk('IF(a > 5, 100, 0)', {'a': 7}), 100);
      expect(evalOk('IF(a > 5, 100, 0)', {'a': 3}), 0);
    });

    test('IF court-circuite la branche non prise (pas de div par zéro)', () {
      // La branche fausse contient une division par zéro mais n'est pas prise.
      expect(evalOk('IF(1, 42, 1 / 0)'), 42);
      expect(evalOk('IF(0, 1 / 0, 42)'), 42);
    });

    test('IF imbriqués', () {
      expect(evalOk('IF(s >= 20, 3, IF(s >= 10, 2, 1))', {'s': 25}), 3);
      expect(evalOk('IF(s >= 20, 3, IF(s >= 10, 2, 1))', {'s': 15}), 2);
      expect(evalOk('IF(s >= 20, 3, IF(s >= 10, 2, 1))', {'s': 5}), 1);
    });
  });

  group('comparaisons et logique', () {
    test('comparateurs → 1/0', () {
      expect(evalOk('3 = 3'), 1);
      expect(evalOk('3 != 4'), 1);
      expect(evalOk('3 <> 4'), 1);
      expect(evalOk('3 < 4'), 1);
      expect(evalOk('4 <= 4'), 1);
      expect(evalOk('5 > 4'), 1);
      expect(evalOk('4 >= 5'), 0);
    });

    test('AND / OR / NOT', () {
      expect(evalOk('1 AND 1'), 1);
      expect(evalOk('1 AND 0'), 0);
      expect(evalOk('0 OR 1'), 1);
      expect(evalOk('NOT 0'), 1);
      expect(evalOk('NOT 5'), 0);
      expect(evalOk('(a > 0) AND (b > 0)', {'a': 1, 'b': 2}), 1);
    });
  });

  group('erreurs (R4.9 — sans planter)', () {
    test('division par zéro', () {
      expect(evalErr('1 / 0').kind, FormulaErrorKind.evaluation);
    });

    test('modulo par zéro', () {
      expect(evalErr('5 MOD 0').kind, FormulaErrorKind.evaluation);
    });

    test('syntaxe invalide', () {
      expect(evalErr('1 +').kind, FormulaErrorKind.syntax);
      expect(evalErr('(1 + 2').kind, FormulaErrorKind.syntax);
      expect(evalErr('1 2').kind, FormulaErrorKind.syntax);
      expect(evalErr('IF(1, 2)').kind, FormulaErrorKind.syntax); // mauvaise arité
      expect(evalErr('MIN(1)').kind, FormulaErrorKind.syntax);
      expect(evalErr('1 & 2').kind, FormulaErrorKind.syntax); // caractère inconnu
    });
  });

  group('check (validation à l\'édition)', () {
    test('formule valide retourne ses références', () {
      final c = engine.check('q1 + q2 * 2');
      expect(c.isValid, isTrue);
      expect(c.references, {'q1', 'q2'});
    });

    test('syntaxe invalide signalée', () {
      final c = engine.check('q1 +');
      expect(c.isValid, isFalse);
      expect(c.error!.kind, FormulaErrorKind.syntax);
    });

    test('référence inconnue signalée via knownReferences', () {
      final c = engine.check('q1 + q3', knownReferences: {'q1', 'q2'});
      expect(c.isValid, isFalse);
      expect(c.error!.kind, FormulaErrorKind.unknownReference);
    });

    test('toutes références connues → valide', () {
      final c = engine.check('q1 + q2', knownReferences: {'q1', 'q2'});
      expect(c.isValid, isTrue);
    });
  });

  group('compile + évaluations multiples', () {
    test('réutilisation de la formule compilée', () {
      final f = engine.compile('(a + b) / 2');
      expect(f.references, {'a', 'b'});
      expect(engine.evaluateCompiled(f, {'a': 2, 'b': 4}).value, 3);
      expect(engine.evaluateCompiled(f, {'a': 10, 'b': 20}).value, 15);
    });
  });
}
