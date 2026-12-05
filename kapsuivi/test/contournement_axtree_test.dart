// Contournement des erreurs « ui::AXTree » sous Windows : l'arbre de
// sémantique est retiré, l'affichage et les gestes restent inchangés.
import 'package:flutter/gestures.dart' show PointerDeviceKind;
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kapsuivi/core/widgets/contournement_axtree.dart';

void main() {
  Widget app({required bool actif}) => MaterialApp(
        home: Scaffold(
          body: ContournementAxTree(
            actif: actif,
            child: Center(
              child: Tooltip(
                message: 'Infobulle',
                child: ElevatedButton(
                  onPressed: () {},
                  child: const Text('Bouton'),
                ),
              ),
            ),
          ),
        ),
      );

  testWidgets('actif : plus aucun nœud de sémantique, le bouton reste cliquable',
      (tester) async {
    final semantique = tester.ensureSemantics();
    await tester.pumpWidget(app(actif: true));
    expect(find.bySemanticsLabel('Bouton'), findsNothing);
    expect(find.text('Bouton'), findsOneWidget);
    await tester.tap(find.text('Bouton'));
    await tester.pump();
    semantique.dispose();
  });

  testWidgets('inactif : sémantique normale', (tester) async {
    final semantique = tester.ensureSemantics();
    await tester.pumpWidget(app(actif: false));
    expect(find.bySemanticsLabel('Bouton'), findsOneWidget);
    semantique.dispose();
  });

  testWidgets('l\'infobulle s\'affiche toujours au survol', (tester) async {
    await tester.pumpWidget(app(actif: true));
    final souris = await tester.createGesture(kind: PointerDeviceKind.mouse);
    await souris.addPointer(location: Offset.zero);
    await souris.moveTo(tester.getCenter(find.text('Bouton')));
    await tester.pump(const Duration(seconds: 2));
    await tester.pumpAndSettle();
    expect(find.text('Infobulle'), findsOneWidget);
    await souris.removePointer();
  });
}
