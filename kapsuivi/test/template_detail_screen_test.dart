// Squelette de l'éditeur de modèle de bilan (tâche 6.3) : brouillon +
// Sauvegarder, navigateur de sections (onglets / rail), précédente / suivante.
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kapsuivi/core/database/app_database.dart';
import 'package:kapsuivi/features/bilan/data/models/template_definition.dart';
import 'package:kapsuivi/features/bilan/data/repositories/template_repository.dart';
import 'package:kapsuivi/features/bilan/presentation/screens/template_detail_screen.dart';

void main() {
  late AppDatabase db;
  late TemplateRepository repo;

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
    repo = TemplateRepository(db);
  });

  tearDown(() => db.close());

  Future<String> monter(WidgetTester tester, {Size? taille}) async {
    if (taille != null) {
      tester.view.physicalSize = taille;
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
    }
    final uuid = (await tester.runAsync(() => repo.creer('Bilan épaule')))!;
    await tester.pumpWidget(
      ProviderScope(
        overrides: [appDatabaseProvider.overrideWithValue(db)],
        child: MaterialApp(home: TemplateDetailScreen(templateUuid: uuid)),
      ),
    );
    await tester.pumpAndSettle();
    return uuid;
  }

  Future<void> demonter(WidgetTester tester) async {
    await tester.pumpWidget(const SizedBox());
    await tester.pumpAndSettle();
  }

  bool sauvegardeActive(WidgetTester tester) => tester
      .widget<FilledButton>(find.widgetWithText(FilledButton, 'Sauvegarder'))
      .enabled;

  Future<TemplateDefinition> structureEnBase(
          WidgetTester tester, String uuid) async =>
      TemplateDefinition.decode(
          (await tester.runAsync(() => repo.watchByUuid(uuid).first))!
              .structure);

  testWidgets('modèle neuf : une section, pas de pager, rien à sauvegarder',
      (tester) async {
    await monter(tester);
    expect(find.text('Bilan épaule'), findsOneWidget);
    expect(find.text('Section 1'), findsWidgets);
    expect(find.textContaining('Cette section est vide.'), findsOneWidget);
    expect(find.byTooltip('Section suivante'), findsNothing);
    expect(find.byTooltip('Section précédente'), findsNothing);
    expect(sauvegardeActive(tester), isFalse);
    await demonter(tester);
  });

  testWidgets('ajout de section, précédente / suivante, sauvegarde',
      (tester) async {
    final uuid = await monter(tester);

    await tester.tap(find.byTooltip('Ajouter une section'));
    await tester.pumpAndSettle();

    // La nouvelle section est active ; le pager (haut + bas) mène à la 1re.
    expect(find.text('Section 2'), findsWidgets);
    expect(find.byTooltip('Section précédente'), findsNWidgets(2));
    expect(find.byTooltip('Section suivante'), findsNothing);
    expect(sauvegardeActive(tester), isTrue);
    expect(find.text('Modèle de bilan · modifications non sauvegardées'),
        findsOneWidget);

    await tester.tap(find.byTooltip('Section précédente').first);
    await tester.pumpAndSettle();
    expect(find.byTooltip('Section suivante'), findsNWidgets(2));
    expect(find.byTooltip('Section précédente'), findsNothing);

    // Rien n'est écrit avant « Sauvegarder ».
    expect((await structureEnBase(tester, uuid)).sections, hasLength(1));

    // Sections vides → avertissement, sauvegarde quand même.
    await tester.tap(find.widgetWithText(FilledButton, 'Sauvegarder'));
    await tester.pumpAndSettle();
    expect(find.text('Modèle incomplet'), findsOneWidget);
    await tester.tap(find.text('Sauvegarder quand même'));
    await tester.pumpAndSettle();

    final def = await structureEnBase(tester, uuid);
    expect(def.sections.map((s) => s.titre), ['Section 1', 'Section 2']);
    expect(sauvegardeActive(tester), isFalse);
    await demonter(tester);
  });

  testWidgets('renommer puis supprimer la section active', (tester) async {
    await monter(tester);
    await tester.tap(find.byTooltip('Ajouter une section'));
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('Actions de la section'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Renommer la section'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextFormField), 'Examen clinique');
    await tester.tap(find.text('Enregistrer'));
    await tester.pumpAndSettle();
    expect(find.text('Examen clinique'), findsWidgets);

    // Section vide : suppression sans confirmation, la précédente s'active.
    await tester.tap(find.byTooltip('Actions de la section'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Supprimer la section'));
    await tester.pumpAndSettle();
    expect(find.text('Examen clinique'), findsNothing);
    expect(find.text('Section 1'), findsWidgets);
    await demonter(tester);
  });

  testWidgets('rail par défaut sur grand écran, bascule en onglets',
      (tester) async {
    await monter(tester, taille: const Size(1400, 900));

    // Rail : bouton texte d'ajout et numéro de section.
    expect(find.widgetWithText(TextButton, 'Ajouter une section'),
        findsOneWidget);
    expect(find.text('1'), findsOneWidget);

    await tester.tap(find.descendant(
        of: find.byType(AppBar),
        matching: find.byType(PopupMenuButton<String>)));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(
        CheckedPopupMenuItem<String>, 'Sections en onglets'));
    await tester.pumpAndSettle();

    // Onglets : bouton « + » en icône, plus de numéro.
    expect(find.widgetWithText(TextButton, 'Ajouter une section'),
        findsNothing);
    expect(find.byTooltip('Ajouter une section'), findsOneWidget);
    expect(find.text('1'), findsNothing);
    await demonter(tester);
  });

  testWidgets(
      'pager : boutons sur une même ligne, aux bords du contenu ; '
      'pager du bas en bas de l\'écran', (tester) async {
    await monter(tester, taille: const Size(1400, 900));
    // Trois sections, la deuxième active : les deux boutons sont affichés.
    await tester.tap(find.text('Ajouter une section'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Ajouter une section'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Section précédente').first);
    await tester.pumpAndSettle();

    final prec = find.byTooltip('Section précédente');
    final suiv = find.byTooltip('Section suivante');
    expect(prec, findsNWidgets(2));
    expect(suiv, findsNWidgets(2));

    // Même ligne (haut et bas).
    for (var i = 0; i < 2; i++) {
      expect(tester.getCenter(prec.at(i)).dy,
          moreOrLessEquals(tester.getCenter(suiv.at(i)).dy));
    }

    // Aux bords de la zone de contenu (860 px, centrée entre le rail et la
    // palette : 260 px + séparateur de 1 px).
    const rail = 220.0, palette = 261.0, contenu = 860.0;
    final gauche = rail + (1400 - rail - palette - contenu) / 2;
    expect(tester.getTopLeft(prec.first).dx, moreOrLessEquals(gauche));
    expect(tester.getTopRight(suiv.first).dx,
        moreOrLessEquals(gauche + contenu));

    // Section courte : pager du bas collé en bas de l'écran (marge 16 px).
    expect(tester.getBottomLeft(prec.last).dy, moreOrLessEquals(900 - 16));
    await demonter(tester);
  });
}
