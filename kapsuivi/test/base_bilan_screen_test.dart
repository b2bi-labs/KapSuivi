// Vérifie l'écran « Base Bilan » : il se construit et présente ses trois
// onglets de librairie, l'onglet Modèles étant sélectionné par défaut.
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kapsuivi/core/database/app_database.dart';
import 'package:kapsuivi/features/bilan/presentation/screens/base_bilan_screen.dart';

void main() {
  testWidgets('BaseBilanScreen affiche le titre et les 3 onglets',
      (tester) async {
    final db = AppDatabase(NativeDatabase.memory());
    addTearDown(db.close);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [appDatabaseProvider.overrideWithValue(db)],
        child: const MaterialApp(home: BaseBilanScreen()),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Base Bilan'), findsOneWidget);
    expect(find.text('Modèles'), findsOneWidget);
    expect(find.text('Scores'), findsOneWidget);
    expect(find.text('Body Charts'), findsOneWidget);

    // Onglet par défaut : Modèles (librairie vide).
    expect(find.text('Aucun modèle de bilan'), findsOneWidget);

    // Démonte l'arbre pour fermer les flux Drift avant la fin du test.
    await tester.pumpWidget(const SizedBox());
    await tester.pumpAndSettle();
  });
}
