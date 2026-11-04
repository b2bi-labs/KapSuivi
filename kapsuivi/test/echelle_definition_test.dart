import 'package:flutter_test/flutter_test.dart';
import 'package:kapsuivi/features/bilan/data/models/echelle_definition.dart';

void main() {
  group('GrilleEchelle', () {
    const g = GrilleEchelle(min: 0, max: 10, pas: 1);

    test('nombre d\'intervalles et indice', () {
      expect(g.nbIntervalles, 10);
      expect(g.indice(3.4), 3);
      expect(g.indice(-5), 0);
      expect(g.indice(99), 10);
    });

    test('arrondi au pas (pas décimal, sans erreur flottante)', () {
      const demi = GrilleEchelle(min: 0, max: 5, pas: 0.5);
      expect(demi.nbIntervalles, 10);
      expect(demi.arrondir(1.3), 1.5);
      expect(demi.surGrille(1.5), isTrue);
      expect(demi.surGrille(1.4), isFalse);
    });
  });

  group('validation', () {
    test('paramètres valides / invalides', () {
      expect(
          EchelleOps.valider(min: 0, max: 10, pas: 1, plages: const []), isNull);
      expect(EchelleOps.valider(min: 10, max: 0, pas: 1, plages: const []),
          ErreurEchelle.minMax);
      expect(EchelleOps.valider(min: 0, max: 10, pas: 0, plages: const []),
          ErreurEchelle.pas);
      expect(EchelleOps.valider(min: 0, max: 10, pas: 3, plages: const []),
          ErreurEchelle.multiple);
      expect(EchelleOps.valider(min: 0, max: 1000, pas: 1, plages: const []),
          ErreurEchelle.tropDIntervalles);
    });

    test('plages contiguës requises', () {
      // Première plage ne commence pas au minimum → invalide.
      expect(
        EchelleOps.valider(min: 0, max: 10, pas: 1, plages: const [
          PlageEchelle(debut: 2, couleur: 0xFF000000),
        ]),
        ErreurEchelle.plages,
      );
      // Valide : commence au min, débuts croissants sur la grille.
      expect(
        EchelleOps.valider(min: 0, max: 10, pas: 1, plages: const [
          PlageEchelle(debut: 0, couleur: 0xFF000000),
          PlageEchelle(debut: 5, couleur: 0xFF111111),
        ]),
        isNull,
      );
    });
  });

  group('opérations sur les plages', () {
    test('ajouter découpe la dernière plage', () {
      final p0 = EchelleOps.ajouter(const [],
          min: 0, max: 10, pas: 1, couleur: 0xFFAAAAAA);
      expect(p0, hasLength(1));
      expect(p0.first.debut, 0);

      final p1 = EchelleOps.ajouter(p0,
          min: 0, max: 10, pas: 1, couleur: 0xFFBBBBBB);
      expect(p1, hasLength(2));
      expect(p1[1].debut, 5); // milieu aligné sur la grille
    });

    test('supprimer fusionne dans la précédente', () {
      const plages = [
        PlageEchelle(debut: 0, couleur: 0xFF000000),
        PlageEchelle(debut: 5, couleur: 0xFF111111),
      ];
      final apres = EchelleOps.supprimer(plages, 1);
      expect(apres, hasLength(1));
      expect(apres.first.debut, 0);
      // Supprimer la dernière restante → échelle sans couleur.
      expect(EchelleOps.supprimer(apres, 0), isEmpty);
    });

    test('plageDe trouve la plage contenant la valeur', () {
      const plages = [
        PlageEchelle(debut: 0, couleur: 0xFF000000, libelle: 'Bas'),
        PlageEchelle(debut: 5, couleur: 0xFF111111, libelle: 'Haut'),
      ];
      expect(EchelleOps.plageDe(plages, 3)?.libelle, 'Bas');
      expect(EchelleOps.plageDe(plages, 5)?.libelle, 'Haut');
      expect(EchelleOps.plageDe(plages, 10)?.libelle, 'Haut');
    });

    test('recaler supprime les coupures devenues invalides', () {
      const plages = [
        PlageEchelle(debut: 0, couleur: 0xFF000000),
        PlageEchelle(debut: 5, couleur: 0xFF111111),
        PlageEchelle(debut: 8, couleur: 0xFF222222),
      ];
      // Nouveau max = 6 : la coupure à 8 sort de l'intervalle → supprimée.
      final r = EchelleOps.recaler(plages, min: 0, max: 6, pas: 1);
      expect(r.supprimees, 1);
      expect(r.plages, hasLength(2));
      expect(r.plages.last.debut, 5);
    });
  });

  group('contraste', () {
    test('couleurLisible renforce le contraste faible', () {
      // Jaune clair sur fond blanc : contraste faible → assombri.
      const jaune = 0xFFFFEB3B;
      const blanc = 0xFFFFFFFF;
      final lisible = couleurLisible(jaune, blanc);
      expect(lisible, isNot(jaune));
    });

    test('couleur déjà contrastée inchangée', () {
      const noir = 0xFF000000;
      const blanc = 0xFFFFFFFF;
      expect(couleurLisible(noir, blanc), noir);
    });
  });
}
