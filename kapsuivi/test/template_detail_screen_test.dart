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
import 'package:kapsuivi/features/bilan/presentation/widgets/rappel_sauvegarde.dart';

void main() {
  late AppDatabase db;
  late TemplateRepository repo;

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
    repo = TemplateRepository(db);
  });

  tearDown(() => db.close());

  Future<String> monter(WidgetTester tester,
      {Size? taille, DateTime Function()? horloge}) async {
    if (taille != null) {
      tester.view.physicalSize = taille;
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
    }
    final uuid = (await tester.runAsync(() => repo.creer('Bilan épaule')))!;
    await tester.pumpWidget(
      ProviderScope(
        overrides: [appDatabaseProvider.overrideWithValue(db)],
        child: MaterialApp(
            home: TemplateDetailScreen(templateUuid: uuid, horloge: horloge)),
      ),
    );
    await tester.pumpAndSettle();
    return uuid;
  }

  /// Onglets : « Ajouter une section » est dans le menu des sections.
  Future<void> ajouterParMenu(WidgetTester tester) async {
    await tester.tap(find.byTooltip('Actions sur les sections'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Ajouter une section'));
    await tester.pumpAndSettle();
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

    await ajouterParMenu(tester);

    // La nouvelle section est active ; le pager (haut + bas) mène à la 1re.
    expect(find.text('Section 2'), findsWidgets);
    expect(find.byTooltip('Section précédente'), findsNWidgets(2));
    expect(find.byTooltip('Section suivante'), findsNothing);
    expect(sauvegardeActive(tester), isTrue);
    expect(
        find.text('Modèle de bilan · Dernier enregistrement il y a '
            'moins d\'une minute'),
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
    await ajouterParMenu(tester);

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

    // Rail : boutons icône (ajout, import, réorganiser) et numéro de section.
    expect(find.byTooltip('Ajouter une section'), findsOneWidget);
    expect(find.byTooltip('Importer des sections'), findsOneWidget);
    expect(find.byTooltip('Réorganiser les sections'), findsOneWidget);
    expect(find.text('1'), findsOneWidget);

    await tester.tap(find.descendant(
        of: find.byType(AppBar),
        matching: find.byType(PopupMenuButton<String>)));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(
        CheckedPopupMenuItem<String>, 'Sections en onglets'));
    await tester.pumpAndSettle();

    // Onglets : menu des sections (pas de boutons du rail), plus de numéro.
    expect(find.byTooltip('Actions sur les sections'), findsOneWidget);
    expect(find.byTooltip('Importer des sections'), findsNothing);
    expect(find.byTooltip('Réorganiser les sections'), findsNothing);
    expect(find.byTooltip('Ajouter une section'), findsNothing);
    expect(find.text('1'), findsNothing);
    await demonter(tester);
  });

  test('durée écoulée : moins d\'une minute, minutes, heures', () {
    expect(formaterDureeEcoulee(const Duration(seconds: 59)),
        'moins d\'une minute');
    expect(formaterDureeEcoulee(const Duration(minutes: 1)), '1 minute');
    expect(formaterDureeEcoulee(const Duration(minutes: 12)), '12 minutes');
    expect(formaterDureeEcoulee(const Duration(minutes: 60)), '1 h');
    expect(formaterDureeEcoulee(const Duration(minutes: 65)), '1 h 05');
  });

  testWidgets('rappel : durée depuis la 1re modification, bouton qui pulse '
      'après 10 min, arrêt à la sauvegarde', (tester) async {
    var maintenant = DateTime(2026, 1, 1, 10, 0);
    await monter(tester, horloge: () => maintenant);
    expect(find.textContaining('Dernier enregistrement'), findsNothing);

    await ajouterParMenu(tester); // 1re modification non enregistrée
    expect(find.textContaining('il y a moins d\'une minute'), findsOneWidget);
    expect(tester.hasRunningAnimations, isFalse);

    // 4 minutes : durée mise à jour, pas encore de rappel.
    maintenant = maintenant.add(const Duration(minutes: 4));
    await tester.pump(const Duration(seconds: 15));
    expect(find.textContaining('il y a 4 minutes'), findsOneWidget);
    expect(tester.hasRunningAnimations, isFalse);

    // 10 minutes : le bouton pulse.
    maintenant = maintenant.add(const Duration(minutes: 6));
    await tester.pump(const Duration(seconds: 15));
    expect(find.textContaining('il y a 10 minutes'), findsOneWidget);
    await tester.pump(const Duration(milliseconds: 300));
    expect(tester.hasRunningAnimations, isTrue);

    // Sauvegarde : plus de rappel ni de durée.
    await tester.tap(find.widgetWithText(FilledButton, 'Sauvegarder'));
    await tester.pump(const Duration(milliseconds: 400));
    await tester.tap(find.text('Sauvegarder quand même'));
    await tester.pump(const Duration(milliseconds: 400));
    await tester.pumpAndSettle();
    expect(find.textContaining('Dernier enregistrement'), findsNothing);
    expect(tester.hasRunningAnimations, isFalse);
    await demonter(tester);
  });
  testWidgets('rail : réorganiser remplace les numéros par des poignées et '
      'grise l\'éditeur ; Importer prévient', (tester) async {
    await monter(tester, taille: const Size(1400, 900));
    await tester.tap(find.byTooltip('Ajouter une section'));
    await tester.pumpAndSettle();

    // Hors mode : numéros, pas de poignée, éditeur actif.
    expect(find.text('1'), findsOneWidget);
    expect(find.byIcon(Icons.drag_indicator), findsNothing);

    await tester.tap(find.byTooltip('Réorganiser les sections'));
    await tester.pumpAndSettle();
    expect(find.text('1'), findsNothing);
    expect(find.byIcon(Icons.drag_indicator), findsNWidgets(2));
    // Éditeur grisé et inactif ; Ajouter / Importer désactivés.
    final voile = find.byWidgetPredicate(
        (w) => w is IgnorePointer && w.child is AnimatedOpacity);
    expect(tester.widget<IgnorePointer>(voile).ignoring, isTrue);
    expect(tester.widget<AnimatedOpacity>(find.byType(AnimatedOpacity)).opacity,
        lessThan(1));
    expect(
        tester
            .widget<IconButton>(find.widgetWithIcon(IconButton, Icons.add))
            .onPressed,
        isNull);

    // Réorganiser : la seconde section passe en tête.
    await tester.drag(find.byIcon(Icons.drag_indicator).last,
        const Offset(0, -80));
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('Réorganiser les sections'));
    await tester.pumpAndSettle();
    expect(find.text('1'), findsOneWidget);
    expect(find.byIcon(Icons.drag_indicator), findsNothing);

    await tester.tap(find.byTooltip('Importer des sections'));
    await tester.pumpAndSettle();
    expect(find.textContaining('import de sections'), findsOneWidget);
    await demonter(tester);
  });

  testWidgets('onglets : menu Ajouter / Importer / Réorganiser (poignées, '
      'éditeur grisé)', (tester) async {
    await monter(tester);
    await ajouterParMenu(tester);
    expect(find.text('Section 2'), findsWidgets);

    await tester.tap(find.byTooltip('Actions sur les sections'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Réorganiser les sections'));
    await tester.pumpAndSettle();
    expect(find.byIcon(Icons.drag_indicator), findsNWidgets(2));
    final voile = find.byWidgetPredicate(
        (w) => w is IgnorePointer && w.child is AnimatedOpacity);
    expect(tester.widget<IgnorePointer>(voile).ignoring, isTrue);

    // Ajouter / Importer grisés ; on quitte le mode par le même menu.
    await tester.tap(find.byTooltip('Actions sur les sections'));
    await tester.pumpAndSettle();
    expect(
        tester
            .widget<PopupMenuItem<String>>(find.widgetWithText(
                PopupMenuItem<String>, 'Ajouter une section'))
            .enabled,
        isFalse);
    await tester.tap(find.text('Terminer la réorganisation'));
    await tester.pumpAndSettle();
    expect(find.byIcon(Icons.drag_indicator), findsNothing);
    expect(tester.widget<IgnorePointer>(voile).ignoring, isFalse);

    await tester.tap(find.byTooltip('Actions sur les sections'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Importer des sections'));
    await tester.pumpAndSettle();
    expect(find.textContaining('import de sections'), findsOneWidget);
    await demonter(tester);
  });

  testWidgets(
      'pager : boutons sur une même ligne, aux bords du contenu ; '
      'pager du bas en bas de l\'écran', (tester) async {
    await monter(tester, taille: const Size(1400, 900));
    // Trois sections, la deuxième active : les deux boutons sont affichés.
    await tester.tap(find.byTooltip('Ajouter une section'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Ajouter une section'));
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
