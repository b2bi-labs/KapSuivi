// Échelle : valeur + unité longue + libellé de plage ne débordent pas.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kapsuivi/features/bilan/data/models/echelle_definition.dart';
import 'package:kapsuivi/features/bilan/presentation/widgets/modele/champ_echelle.dart';

void main() {
  testWidgets('unité longue : le libellé de plage passe à la ligne', (tester) async {
    for (final interactif in [true, false]) {
      await tester.pumpWidget(MaterialApp(
        home: Scaffold(
          body: Center(
            child: SizedBox(
              width: 397,
              child: ChampEchelle(
                min: 0,
                max: 10,
                pas: 1,
                unite: 'millimètres de mercure par seconde',
                valeur: 7,
                plages: const [
                  PlageEchelle(
                      debut: 0,
                      couleur: 0xFF4CAF50,
                      libelle: 'Interprétation assez longue'),
                ],
                onChanged: interactif ? (_) {} : null,
              ),
            ),
          ),
        ),
      ));
      expect(tester.takeException(), isNull, reason: 'interactif=$interactif');
      expect(find.text('Interprétation assez longue'), findsOneWidget);
    }
  });
}
