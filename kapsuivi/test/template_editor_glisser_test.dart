// Éditeur de modèle — glisser-déposer (tâche 6.5, R2.17 / R2.18).
import 'package:drift/native.dart';
import 'package:flutter/foundation.dart'
    show debugDefaultTargetPlatformOverride, TargetPlatform;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kapsuivi/core/database/app_database.dart';
import 'package:kapsuivi/features/bilan/data/models/template_definition.dart';
import 'package:kapsuivi/features/bilan/data/repositories/template_repository.dart';
import 'package:kapsuivi/features/bilan/presentation/screens/template_detail_screen.dart';
import 'package:kapsuivi/features/bilan/presentation/widgets/modele/element_card.dart';

void main() {
  late AppDatabase db;
  late TemplateRepository repo;

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
    repo = TemplateRepository(db);
  });

  tearDown(() => db.close());

  /// Grand écran : rail de sections + palette permanente (glisser immédiat à
  /// la souris — les tests tournent sur l'hôte desktop).
  Future<String> monter(WidgetTester tester) async {
    tester.view.physicalSize = const Size(1500, 1000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final uuid = (await tester.runAsync(() => repo.creer('Bilan')))!;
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

  Finder entree(String libelle) => find.widgetWithText(ListTile, libelle);
  Finder cartes() => find.byType(ElementCard);
  Finder poignee() => find.byTooltip('Glisser pour déplacer');
  const blocVide = 'Bloc vide. Glissez-y des éléments.';

  Future<void> cliquer(WidgetTester tester, String libelle) async {
    await tester.tap(entree(libelle));
    await tester.pumpAndSettle();
  }

  /// Glisse de [depuis] jusqu'au point [vers] (coordonnées globales).
  Future<void> glisser(WidgetTester tester, Finder depuis, Offset vers) async {
    final g = await tester.startGesture(tester.getCenter(depuis));
    await g.moveBy(const Offset(-30, 0)); // dépasse le seuil de glisser
    await tester.pump();
    await g.moveTo(vers);
    await tester.pump();
    await g.moveTo(vers + const Offset(1, 1)); // survol (onMove)
    await tester.pump();
    await g.up();
    await tester.pumpAndSettle();
  }

  Future<TemplateDefinition> brouillonSauvegarde(
      WidgetTester tester, String uuid) async {
    await tester.tap(find.widgetWithText(FilledButton, 'Sauvegarder'));
    await tester.pumpAndSettle();
    if (find.text('Sauvegarder quand même').evaluate().isNotEmpty) {
      await tester.tap(find.text('Sauvegarder quand même'));
      await tester.pumpAndSettle();
    }
    final t = await tester.runAsync(() => repo.watchByUuid(uuid).first);
    return TemplateDefinition.decode(t!.structure);
  }

  testWidgets('palette → section vide, puis → fin de section', (tester) async {
    final uuid = await monter(tester);

    await glisser(tester, entree('Mesure'),
        tester.getCenter(find.textContaining('Cette section est vide')));
    expect(cartes(), findsOneWidget);

    // Dans l'espace libre sous le contenu : en fin de section.
    await glisser(tester, entree('Texte court'), const Offset(700, 700));
    expect(cartes(), findsNWidgets(2));

    final def = await brouillonSauvegarde(tester, uuid);
    expect([for (final e in def.sections.single.elements) (e as ChampModele).type],
        [TypeChamp.mesure, TypeChamp.texteCourt]);
    await demonter(tester);
  });

  testWidgets('poignée : déplacement avant un autre élément', (tester) async {
    final uuid = await monter(tester);
    await cliquer(tester, 'Mesure');
    await cliquer(tester, 'Texte court'); // a le focus → poignée visible

    // Moitié haute de la mesure : insertion avant elle.
    await glisser(tester, poignee(),
        tester.getTopLeft(cartes().first) + const Offset(200, 10));

    final def = await brouillonSauvegarde(tester, uuid);
    expect([for (final e in def.sections.single.elements) (e as ChampModele).type],
        [TypeChamp.texteCourt, TypeChamp.mesure]);
    await demonter(tester);
  });

  testWidgets('dépôt dans un bloc (palette et élément existant)',
      (tester) async {
    final uuid = await monter(tester);
    await cliquer(tester, 'Bloc titré');
    await glisser(tester, entree('Texte court'),
        tester.getCenter(find.text(blocVide)));
    expect(find.text(blocVide), findsNothing);

    // Mesure insérée à la racine, puis glissée sur la moitié basse du champ
    // du bloc : elle entre dans le bloc, après lui.
    await cliquer(tester, 'Mesure');
    final champDuBloc = cartes().at(1);
    await glisser(tester, poignee(),
        tester.getBottomLeft(champDuBloc) + const Offset(200, -10));

    final def = await brouillonSauvegarde(tester, uuid);
    final racine = def.sections.single.elements;
    expect(racine, hasLength(1));
    final bloc = racine.single as BlocModele;
    expect([for (final e in bloc.elements) (e as ChampModele).type],
        [TypeChamp.texteCourt, TypeChamp.mesure]);
    await demonter(tester);
  });

  testWidgets('profondeur max : 5e niveau de bloc refusé (R2.7)',
      (tester) async {
    final uuid = await monter(tester);
    await cliquer(tester, 'Bloc titré');
    for (var i = 0; i < 3; i++) {
      // Le bloc vide le plus profond reçoit un nouveau bloc.
      await glisser(
          tester, entree('Bloc titré'), tester.getCenter(find.text(blocVide)));
    }
    expect(find.text('Bloc'), findsNWidgets(4));

    // Un 5e niveau est refusé : rien n'est inséré.
    await glisser(
        tester, entree('Bloc titré'), tester.getCenter(find.text(blocVide)));
    expect(find.text('Bloc'), findsNWidgets(4));
    expect(find.text(blocVide), findsOneWidget);

    final def = await brouillonSauvegarde(tester, uuid);
    expect(def.sections.single.elements.single.hauteurBlocs, 4);
    await demonter(tester);
  });

  testWidgets('dépôt sur une section du rail : en fin de cette section',
      (tester) async {
    final uuid = await monter(tester);
    await tester.tap(find.byTooltip('Ajouter une section'));
    await tester.pumpAndSettle();
    await cliquer(tester, 'Mesure'); // dans la section 2 (active)

    // Entrée « 1 » du rail.
    await glisser(tester, poignee(), tester.getCenter(find.text('1')));
    expect(cartes(), findsNothing); // a quitté la section 2
    expect(find.text('Ajouté à la fin de la section « Section 1 »'),
        findsOneWidget);

    final def = await brouillonSauvegarde(tester, uuid);
    expect(def.sections[0].elements, hasLength(1));
    expect(def.sections[1].elements, isEmpty);
    await demonter(tester);
  });

  // Palette permanente (paysage) — mode tablette Android forcé.
  //
  // Le simple glisser (sans appui long) depuis la palette doit fonctionner :
  //  - **sans défilement** (toute la liste tient) : la ligne entière glisse
  //    **directement** ;
  //  - **avec défilement** (palette plus haute que l'écran) : la ligne exige
  //    un appui long (non simulable de façon fiable en test), mais l'**icône
  //    poignée** `drag_indicator` permet un glisser **direct**.
  //
  // Ces deux cas valident le correctif sans dépendre de l'appui long.

  testWidgets(
      'paysage sans défilement : glisser direct de la ligne → insertion',
      (tester) async {
    debugDefaultTargetPlatformOverride = TargetPlatform.android;
    // Grand écran haut : la palette tient sans défiler.
    tester.view.physicalSize = const Size(1500, 1400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final uuid = (await tester.runAsync(() => repo.creer('Bilan')))!;
    await tester.pumpWidget(
      ProviderScope(
        overrides: [appDatabaseProvider.overrideWithValue(db)],
        child: MaterialApp(home: TemplateDetailScreen(templateUuid: uuid)),
      ),
    );
    await tester.pumpAndSettle();

    // Sans défilement : pas de poignée d'icône, la ligne glisse directement.
    expect(find.byTooltip('Glisser pour insérer'), findsNothing);
    await glisser(tester, entree('Mesure'),
        tester.getCenter(find.textContaining('Cette section est vide')));

    expect(cartes(), findsOneWidget);
    final def = await brouillonSauvegarde(tester, uuid);
    expect(def.sections.single.elements, hasLength(1));
    await demonter(tester);
    debugDefaultTargetPlatformOverride = null;
  });

  testWidgets(
      'paysage avec défilement : poignée d\'icône → glisser direct → insertion',
      (tester) async {
    debugDefaultTargetPlatformOverride = TargetPlatform.android;
    // Écran large mais court : la palette défile → poignées d'icône présentes.
    tester.view.physicalSize = const Size(1500, 500);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final uuid = (await tester.runAsync(() => repo.creer('Bilan')))!;
    await tester.pumpWidget(
      ProviderScope(
        overrides: [appDatabaseProvider.overrideWithValue(db)],
        child: MaterialApp(home: TemplateDetailScreen(templateUuid: uuid)),
      ),
    );
    await tester.pumpAndSettle();

    // Avec défilement : chaque entrée porte une poignée de glisser direct.
    final poignees = find.byTooltip('Glisser pour insérer');
    expect(poignees, findsWidgets);

    // Glisse la poignée de la 1re entrée vers la section vide (drag direct).
    await glisser(tester, poignees.first,
        tester.getCenter(find.textContaining('Cette section est vide')));

    expect(cartes(), findsOneWidget);
    final def = await brouillonSauvegarde(tester, uuid);
    expect(def.sections.single.elements, hasLength(1));
    await demonter(tester);
    debugDefaultTargetPlatformOverride = null;
  });
}
