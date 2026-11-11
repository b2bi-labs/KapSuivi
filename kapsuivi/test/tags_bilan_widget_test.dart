// Tags de bilan dans l'écran du bilan (tâche 7.7) : sélecteur à écriture
// immédiate et affichage dans l'AppBar.
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kapsuivi/core/database/app_database.dart';
import 'package:kapsuivi/features/bilan/data/models/template_definition.dart';
import 'package:kapsuivi/features/bilan/data/repositories/bilan_repository.dart';
import 'package:kapsuivi/features/bilan/data/repositories/bilan_tag_repository.dart';
import 'package:kapsuivi/features/bilan/data/repositories/template_repository.dart';
import 'package:kapsuivi/features/bilan/presentation/screens/bilan_detail_screen.dart';

void main() {
  late AppDatabase db;
  late String bilan;
  late BilanTagRepository tags;

  setUp(() async {
    db = AppDatabase(NativeDatabase.memory());
    tags = BilanTagRepository(db);
    final repo = BilanRepository(db);
    await db.customStatement(
        "INSERT INTO patients (uuid, nom, prenom, date_naissance, date_creation, date_mise_a_jour) "
        "VALUES ('p1', 'DUPONT', 'Jean', 0, 0, 0)");
    await db.into(db.traitements).insert(TraitementsCompanion.insert(
          uuid: 't1',
          patientUuid: 'p1',
          titre: 'Lombalgie',
          dateDebut: DateTime(2026, 1, 1),
          dateCreation: DateTime(2026, 1, 1),
          dateMiseAJour: DateTime(2026, 1, 1),
        ));
    final modeles = TemplateRepository(db);
    final tpl = await modeles.creer('Épaule');
    await modeles.enregistrer(
      tpl,
      nom: 'Épaule',
      definition: const TemplateDefinition(sections: [
        SectionModele(uuid: 's1', titre: 'S', elements: [
          ChampModele(uuid: 'c1', type: TypeChamp.texteCourt, libelle: 'Note'),
        ]),
      ]),
    );
    bilan =
        await repo.creerDepuisModele(traitementUuid: 't1', templateUuid: tpl);
    await tags.creer(nom: 'Urgent', couleur: 0xFFF44336);
    await tags.creer(nom: 'Contrôle', couleur: 0xFF2196F3);
  });

  tearDown(() => db.close());

  Future<void> attendre(WidgetTester tester) async {
    await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 300)));
    await tester.pump();
  }

  testWidgets('cocher un tag l\'applique tout de suite et l\'affiche',
      (tester) async {
    tester.view.physicalSize = const Size(1000, 1000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [appDatabaseProvider.overrideWithValue(db)],
        child: MaterialApp(
          home: BilanDetailScreen(
              patientId: '1', traitementId: '1', bilanUuid: bilan),
        ),
      ),
    );
    await tester.pump();
    await attendre(tester);
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('Tags du bilan'));
    await tester.pumpAndSettle();
    expect(find.text('Tags du bilan'), findsWidgets);
    await tester.tap(find.widgetWithText(FilterChip, 'Urgent'));
    await attendre(tester);
    await tester.pumpAndSettle();

    // Écrit sans validation.
    final liens = await tester.runAsync(() => db.select(db.bilanTagLiens).get());
    expect(liens, hasLength(1));
    // Affiché dans l'AppBar derrière le modal.
    expect(find.text('Urgent'), findsWidgets);

    await tester.tap(find.widgetWithText(FilterChip, 'Urgent'));
    await attendre(tester);
    final apres = await tester.runAsync(() => db.select(db.bilanTagLiens).get());
    expect(apres, isEmpty);

    await tester.tap(find.byTooltip('Fermer'));
    await tester.pumpAndSettle();
    await tester.pumpWidget(const SizedBox());
    await attendre(tester);
    await tester.pumpAndSettle();
  });
}
