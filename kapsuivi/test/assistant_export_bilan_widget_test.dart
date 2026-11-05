import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kapsuivi/core/database/app_database.dart';
import 'package:kapsuivi/features/bilan/data/models/score_definition.dart';
import 'package:kapsuivi/features/bilan/presentation/widgets/echange/assistant_export_bilan.dart';

/// Assistant d'export : groupes réductibles + « Tout sélectionner /
/// désélectionner » par groupe (#6b, amélioration UI).
void main() {
  testWidgets('groupe réductible + tout sélectionner / désélectionner',
      (tester) async {
    final db = AppDatabase(NativeDatabase.memory());
    addTearDown(db.close);

    // Deux scores dans la librairie (aucun modèle ni fond).
    final now = DateTime.now();
    for (final (uuid, nom) in [('sc1', 'Constant'), ('sc2', 'EVA')]) {
      await db.into(db.scores).insert(ScoresCompanion.insert(
            uuid: uuid,
            nom: nom,
            definition: ScoreDefinition.empty.encode(),
            dateCreation: now,
            dateMiseAJour: now,
          ));
    }

    await tester.pumpWidget(
      ProviderScope(
        overrides: [appDatabaseProvider.overrideWithValue(db)],
        child: const MaterialApp(
          home: Scaffold(body: AssistantExportBilan()),
        ),
      ),
    );
    await tester.pumpAndSettle();

    CheckboxListTile tile(String nom) => tester.widget<CheckboxListTile>(
        find.widgetWithText(CheckboxListTile, nom));

    // Rien de coché au départ → bouton « Tout sélectionner » (groupe Scores).
    expect(find.text('Tout sélectionner'), findsOneWidget);
    expect(tile('Constant').value, isFalse);
    expect(tile('EVA').value, isFalse);

    // Tout sélectionner : les deux scores se cochent.
    await tester.tap(find.text('Tout sélectionner'));
    await tester.pumpAndSettle();
    expect(tile('Constant').value, isTrue);
    expect(tile('EVA').value, isTrue);
    expect(find.text('Tout désélectionner'), findsOneWidget);

    // Repli du groupe Scores : les lignes disparaissent.
    await tester.tap(find.text('Scores'));
    await tester.pumpAndSettle();
    expect(find.widgetWithText(CheckboxListTile, 'Constant'), findsNothing);

    await tester.pumpWidget(const SizedBox());
    await tester.pumpAndSettle();
  });
}
