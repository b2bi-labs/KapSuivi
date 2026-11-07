// Répartition des largeurs de colonnes d'un tableau (tâche 6.6f,
// R2.42–R2.42c, design §9.6.2) : fonction Dart pur, trois régimes.
import 'dart:math' as math;

import 'package:flutter_test/flutter_test.dart';
import 'package:kapsuivi/features/bilan/data/models/repartition_colonnes.dart';

void main() {
  /// Exemple chiffré du design §9.6.2 : 3 colonnes, Σmin = 420, Σpref = 760.
  const exemple = <LargeurColonne>[
    (min: 120, pref: 200),
    (min: 120, pref: 320),
    (min: 180, pref: 240),
  ];

  double somme(Iterable<double> v) => v.fold(0, (a, b) => a + b);

  void attendre(List<double> reel, List<double> attendu, {double eps = 0.06}) {
    expect(reel, hasLength(attendu.length));
    for (var i = 0; i < attendu.length; i++) {
      expect(reel[i], closeTo(attendu[i], eps), reason: 'colonne $i');
    }
  }

  group('exemple chiffré du design', () {
    test('L = 900 : Σpref ≤ L, surplus proportionnel à pref', () {
      final r = repartirColonnes(exemple, 900);
      attendre(r.largeurs, [236.8, 379.0, 284.2]);
      expect(somme(r.largeurs), closeTo(900, 1e-9));
      expect(r.defilement, isFalse);
    });

    test('L = 500 : Σmin ≤ L < Σpref, surplus proportionnel à (pref − min)',
        () {
      final r = repartirColonnes(exemple, 500);
      attendre(r.largeurs, [138.8, 167.1, 194.1]);
      expect(somme(r.largeurs), closeTo(500, 1e-9));
      expect(r.defilement, isFalse);
    });

    test('L = 360 : Σmin > L, largeurs minimales et défilement', () {
      final r = repartirColonnes(exemple, 360);
      expect(r.largeurs, [120, 120, 180]);
      expect(somme(r.largeurs), 420);
      expect(r.defilement, isTrue);
    });
  });

  group('frontières et continuité (aucun saut entre régimes)', () {
    test('L = Σpref : chaque colonne vaut exactement pref', () {
      final r = repartirColonnes(exemple, 760);
      attendre(r.largeurs, [200, 320, 240], eps: 1e-9);
      expect(r.defilement, isFalse);
    });

    test('L = Σmin : chaque colonne vaut exactement min, sans défilement', () {
      final r = repartirColonnes(exemple, 420);
      attendre(r.largeurs, [120, 120, 180], eps: 1e-9);
      expect(r.defilement, isFalse);
    });

    test('continuité autour de Σpref et de Σmin', () {
      for (final frontiere in [760.0, 420.0]) {
        final avant = repartirColonnes(exemple, frontiere - 1e-6).largeurs;
        final apres = repartirColonnes(exemple, frontiere + 1e-6).largeurs;
        attendre(avant, apres, eps: 1e-3);
      }
    });

    test('continuité sur un balayage fin de L (pas de saut > pas de balayage)',
        () {
      var precedent = repartirColonnes(exemple, 300).largeurs;
      for (var l = 300.5; l <= 1000; l += 0.5) {
        final courant = repartirColonnes(exemple, l).largeurs;
        // Chaque colonne varie d'au plus le pas de balayage, jamais d'un saut.
        for (var i = 0; i < courant.length; i++) {
          expect((courant[i] - precedent[i]).abs(), lessThanOrEqualTo(0.5 + 1e-9),
              reason: 'L=$l colonne $i');
        }
        precedent = courant;
      }
    });

    test('largeurs croissantes avec L, jamais sous min', () {
      var precedent = repartirColonnes(exemple, 0).largeurs;
      for (var l = 10.0; l <= 1200; l += 10) {
        final courant = repartirColonnes(exemple, l).largeurs;
        for (var i = 0; i < courant.length; i++) {
          expect(courant[i], greaterThanOrEqualTo(precedent[i] - 1e-9));
          expect(courant[i], greaterThanOrEqualTo(exemple[i].min - 1e-9));
        }
        precedent = courant;
      }
    });

    test('somme = L en régimes 1 et 2, somme = Σmin sinon', () {
      for (final l in <double>[420, 421, 500, 600, 759, 760, 761, 1000, 5000]) {
        final r = repartirColonnes(exemple, l);
        expect(somme(r.largeurs), closeTo(l, 1e-9), reason: 'L=$l');
      }
      for (final l in <double>[0, 100, 419.9]) {
        expect(somme(repartirColonnes(exemple, l).largeurs), closeTo(420, 1e-9));
      }
    });
  });

  group('cas particuliers', () {
    test('une seule colonne suit les mêmes règles (R2.42c)', () {
      const une = <LargeurColonne>[(min: 120, pref: 300)];
      expect(repartirColonnes(une, 500).largeurs, [500]);
      expect(repartirColonnes(une, 200).largeurs, [200]);
      expect(repartirColonnes(une, 120).largeurs, [120]);
      final etroit = repartirColonnes(une, 80);
      expect(etroit.largeurs, [120]);
      expect(etroit.defilement, isTrue);
    });

    test('aucune colonne : résultat vide, pas de défilement', () {
      final r = repartirColonnes(const [], 500);
      expect(r.largeurs, isEmpty);
      expect(r.defilement, isFalse);
    });

    test('Σ(pref − min) = 0 en régime 1 : surplus proportionnel à pref', () {
      const fixes = <LargeurColonne>[
        (min: 100, pref: 100),
        (min: 300, pref: 300),
      ];
      final r = repartirColonnes(fixes, 800);
      attendre(r.largeurs, [200, 600], eps: 1e-9);
    });

    test('toutes largeurs nulles : répartition égale de L', () {
      const nulles = <LargeurColonne>[
        (min: 0, pref: 0),
        (min: 0, pref: 0),
        (min: 0, pref: 0),
      ];
      final r = repartirColonnes(nulles, 90);
      attendre(r.largeurs, [30, 30, 30], eps: 1e-9);
      expect(r.defilement, isFalse);
    });

    test('pref < min est relevée à min ; valeurs négatives ramenées à 0', () {
      const bizarres = <LargeurColonne>[
        (min: 150, pref: 100),
        (min: -20, pref: -5),
      ];
      final r = repartirColonnes(bizarres, 400);
      // pref effectives : 150 et 0 → surplus 250 réparti 150/150 sur la
      // première colonne seulement.
      attendre(r.largeurs, [400, 0], eps: 1e-9);
    });

    test('mesures non finies traitées comme 0 (pas de NaN en sortie)', () {
      final r = repartirColonnes(
          const [(min: double.nan, pref: double.infinity), (min: 100, pref: 200)],
          300);
      for (final w in r.largeurs) {
        expect(w.isFinite, isTrue);
      }
      expect(somme(r.largeurs), closeTo(300, 1e-9));
    });

    test('largeur disponible non finie ou négative : minimales + défilement',
        () {
      for (final l in [double.nan, double.infinity, -50.0]) {
        final r = repartirColonnes(exemple, l);
        expect(r.largeurs, [120, 120, 180], reason: 'L=$l');
        expect(r.defilement, isTrue, reason: 'L=$l');
      }
    });
  });

  test('propriétés sur des entrées pseudo-aléatoires', () {
    final rnd = math.Random(42);
    for (var essai = 0; essai < 300; essai++) {
      final n = 1 + rnd.nextInt(6);
      final cols = <LargeurColonne>[
        for (var i = 0; i < n; i++)
          () {
            final m = 120 + rnd.nextDouble() * 120;
            return (min: m, pref: m + rnd.nextDouble() * 200);
          }(),
      ];
      final sMin = somme(cols.map((c) => c.min));
      final sPref = somme(cols.map((c) => c.pref));
      final l = rnd.nextDouble() * (sPref + 300);
      final r = repartirColonnes(cols, l);

      expect(r.largeurs, hasLength(n));
      for (var i = 0; i < n; i++) {
        expect(r.largeurs[i], greaterThanOrEqualTo(cols[i].min - 1e-9));
      }
      if (l >= sMin) {
        expect(r.defilement, isFalse);
        expect(somme(r.largeurs), closeTo(l, 1e-6));
      } else {
        expect(r.defilement, isTrue);
        expect(somme(r.largeurs), closeTo(sMin, 1e-6));
      }
    }
  });
}
