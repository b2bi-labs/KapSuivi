// Vérifie la coquille de navigation « Base Bilan » (tâche #3) : l'écran se
// construit et présente ses trois onglets de librairie.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kapsuivi/features/bilan/presentation/screens/base_bilan_screen.dart';

void main() {
  testWidgets('BaseBilanScreen affiche le titre et les 3 onglets',
      (tester) async {
    await tester.pumpWidget(
      const MaterialApp(home: BaseBilanScreen()),
    );

    expect(find.text('Base Bilan'), findsOneWidget);
    expect(find.text('Modèles'), findsOneWidget);
    expect(find.text('Scores'), findsOneWidget);
    expect(find.text('Body Charts'), findsOneWidget);

    // Onglet par défaut : Modèles.
    expect(find.text('Modèles — Phase 2a'), findsOneWidget);
  });

  testWidgets('la sélection d\'un onglet coquille change le contenu',
      (tester) async {
    await tester.pumpWidget(
      const MaterialApp(home: BaseBilanScreen()),
    );

    // Onglet Scores : toujours une coquille (tâche #5).
    await tester.tap(find.text('Scores'));
    await tester.pumpAndSettle();
    expect(find.text('Scores — Phase 2a'), findsOneWidget);
    // L'onglet Body Charts (tâche #4) n'est plus une coquille : son contenu
    // dépend de la base, il est couvert par les tests du repository/vue.
  });
}
