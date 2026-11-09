// Écran Base Bilan : onglets de librairie (Modèles par défaut) ; AppBar
// seulement sur écran étroit (sur écran large, le rail indique déjà l'écran).
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kapsuivi/core/database/app_database.dart';
import 'package:kapsuivi/features/bilan/presentation/screens/base_bilan_screen.dart';

Future<void> _monter(WidgetTester tester) async {
  final db = AppDatabase(NativeDatabase.memory());
  addTearDown(db.close);

  await tester.pumpWidget(
    ProviderScope(
      overrides: [appDatabaseProvider.overrideWithValue(db)],
      child: const MaterialApp(home: BaseBilanScreen()),
    ),
  );
  await tester.pumpAndSettle();
}

Future<void> _demonter(WidgetTester tester) async {
  // Démonte l'arbre pour fermer les flux Drift avant la fin du test.
  await tester.pumpWidget(const SizedBox());
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('écran large : 3 onglets et menu de partage, sans AppBar',
      (tester) async {
    await _monter(tester); // surface de test par défaut : 800 px de large

    expect(find.byType(AppBar), findsNothing);
    expect(find.text('Base Bilan'), findsNothing);
    expect(find.text('Modèles'), findsOneWidget);
    expect(find.text('Scores'), findsOneWidget);
    expect(find.text('Body Charts'), findsOneWidget);
    expect(find.byTooltip('Partage'), findsOneWidget);

    // Onglet par défaut : Modèles (librairie vide).
    expect(find.text('Aucun modèle de bilan'), findsOneWidget);

    await _demonter(tester);
  });

  testWidgets('écran étroit : AppBar avec titre et menu de partage',
      (tester) async {
    tester.view.physicalSize = const Size(400, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await _monter(tester);

    expect(find.byType(AppBar), findsOneWidget);
    expect(find.text('Base Bilan'), findsOneWidget);
    expect(find.text('Modèles'), findsOneWidget);
    expect(find.byTooltip('Partage'), findsOneWidget);

    await _demonter(tester);
  });
}
