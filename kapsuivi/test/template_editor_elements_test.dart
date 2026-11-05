// Éditeur de modèle — palette, cartes et formulaires d'éléments (tâche 6.4).
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kapsuivi/core/database/app_database.dart';
import 'package:kapsuivi/features/bilan/data/models/template_definition.dart';
import 'package:kapsuivi/features/bilan/data/repositories/template_repository.dart';
import 'package:kapsuivi/features/bilan/presentation/screens/template_detail_screen.dart';
import 'package:kapsuivi/features/bilan/presentation/widgets/modele/element_card.dart';
import 'package:kapsuivi/features/bilan/presentation/widgets/modele/element_form_commun.dart';

void main() {
  late AppDatabase db;
  late TemplateRepository repo;

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
    repo = TemplateRepository(db);
  });

  tearDown(() => db.close());

  /// Grand écran (palette permanente) par défaut ; [etroit] : tiroir.
  Future<String> monter(WidgetTester tester, {bool etroit = false}) async {
    tester.view.physicalSize =
        etroit ? const Size(900, 1000) : const Size(1500, 1000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final uuid = (await tester.runAsync(() => repo.creer('Bilan genou')))!;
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

  /// Entrée de la palette (ListTile), pour ne pas confondre avec les cartes.
  Finder entree(String libelle) => find.widgetWithText(ListTile, libelle);

  Finder cartes() => find.byType(ElementCard);

  Future<void> sauvegarder(WidgetTester tester) async {
    await tester.tap(find.widgetWithText(FilledButton, 'Sauvegarder'));
    await tester.pumpAndSettle();
    if (find.text('Sauvegarder quand même').evaluate().isNotEmpty) {
      await tester.tap(find.text('Sauvegarder quand même'));
      await tester.pumpAndSettle();
    }
  }

  Future<List<ElementModele>> elementsEnBase(
      WidgetTester tester, String uuid) async {
    final t = await tester.runAsync(() => repo.watchByUuid(uuid).first);
    return TemplateDefinition.decode(t!.structure).sections.first.elements;
  }

  testWidgets('clic dans la palette : insertion en dernier, dans le brouillon',
      (tester) async {
    final uuid = await monter(tester);
    expect(find.text('Insérer'), findsOneWidget); // panneau permanent

    await tester.tap(entree('Mesure'));
    await tester.pumpAndSettle();
    await tester.tap(entree('Choix'));
    await tester.pumpAndSettle();

    expect(cartes(), findsNWidgets(2));
    // Le dernier élément inséré a le focus : son en-tête porte le type.
    expect(find.text('Choix unique'), findsOneWidget);
    expect(find.text('Option 1'), findsOneWidget); // rendu réel
    expect(await elementsEnBase(tester, uuid), isEmpty); // pas encore écrit

    // Tableau désormais disponible (6.6a) : une 3e carte au premier niveau.
    await tester.tap(entree('Tableau'));
    await tester.pumpAndSettle();
    expect(cartes(), findsNWidgets(3));

    await sauvegarder(tester);
    final elements = await elementsEnBase(tester, uuid);
    expect(elements[0], isA<ChampModele>());
    expect((elements[0] as ChampModele).type, TypeChamp.mesure);
    expect((elements[1] as ChampModele).type, TypeChamp.choixUnique);
    expect(elements[2], isA<TableauModele>());
    await demonter(tester);
  });

  testWidgets('écran étroit : palette en tiroir, refermée après insertion',
      (tester) async {
    await monter(tester, etroit: true);
    expect(find.text('Insérer'), findsNothing);

    // « + » flottant (pas de palette permanente).
    expect(find.byType(FloatingActionButton), findsOneWidget);
    await tester.tap(find.byTooltip('Insérer un élément'));
    await tester.pumpAndSettle();
    expect(find.text('Insérer'), findsOneWidget);

    await tester.tap(entree('Texte court'));
    await tester.pumpAndSettle();
    expect(find.text('Insérer'), findsNothing);
    expect(cartes(), findsOneWidget);
    await demonter(tester);
  });

  testWidgets(
      'champ à choix : conversion en liste déroulante, options conservées',
      (tester) async {
    final uuid = await monter(tester);
    await tester.tap(entree('Choix'));
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('Modifier'));
    await tester.pumpAndSettle();
    await tester.enterText(
        find.widgetWithText(TextFormField, 'Libellé'), 'Côté douloureux');
    await tester.tap(find.text('Liste déroulante'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Texte modifiable'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Enregistrer'));
    await tester.pumpAndSettle();

    expect(find.text('Liste déroulante'), findsOneWidget); // en-tête de carte
    await sauvegarder(tester);

    final c = (await elementsEnBase(tester, uuid)).single as ChampModele;
    expect(c.type, TypeChamp.listeDeroulante);
    expect(c.libelle, 'Côté douloureux');
    expect(c.options.map((o) => o.libelle), ['Option 1', 'Option 2']);
    expect(c.texteEditable, isTrue);
    expect(c.precision, isFalse);
    await demonter(tester);
  });

  testWidgets('bloc titré : repli, duplication ; suppression d\'un champ',
      (tester) async {
    await monter(tester);
    await tester.tap(entree('Bloc titré'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Bloc vide.'), findsOneWidget);

    await tester.tap(find.byTooltip('Replier'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Bloc vide.'), findsNothing);
    await tester.tap(find.byTooltip('Déplier'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Bloc vide.'), findsOneWidget);

    await tester.tap(find.byTooltip('Dupliquer'));
    await tester.pumpAndSettle();
    expect(cartes(), findsNWidgets(2));

    // Champ ajouté puis supprimé via « Modifier » (avec confirmation).
    await tester.tap(entree('Photo'));
    await tester.pumpAndSettle();
    expect(cartes(), findsNWidgets(3));
    await tester.tap(find.byTooltip('Modifier').last);
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(OutlinedButton, 'Supprimer'));
    await tester.pumpAndSettle();
    expect(find.text('Supprimer ce champ ?'), findsOneWidget);
    await tester.tap(find.widgetWithText(FilledButton, 'Supprimer'));
    await tester.pumpAndSettle();
    expect(cartes(), findsNWidgets(2));
    await demonter(tester);
  });

  testWidgets('focus : en-tête d\'actions sur l\'élément sélectionné seulement',
      (tester) async {
    await monter(tester);
    await tester.tap(entree('Mesure'));
    await tester.pumpAndSettle();
    await tester.tap(entree('Texte court'));
    await tester.pumpAndSettle();

    // Un seul en-tête : celui du dernier inséré.
    expect(find.byTooltip('Modifier'), findsOneWidget);
    expect(find.text('Texte court'), findsWidgets);

    // Clic sur la mesure : le focus passe sur elle.
    await tester.tap(cartes().first);
    await tester.pumpAndSettle();
    expect(find.byTooltip('Modifier'), findsOneWidget);
    expect(
        find.descendant(
            of: cartes().first, matching: find.byTooltip('Modifier')),
        findsOneWidget);

    // Clic dans le vide : plus de focus.
    await tester.tapAt(const Offset(700, 900));
    await tester.pumpAndSettle();
    expect(find.byTooltip('Modifier'), findsNothing);
    await demonter(tester);
  });

  testWidgets('choix compact : un mot par option, bouton segmenté',
      (tester) async {
    final uuid = await monter(tester);
    await tester.tap(entree('Choix'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Modifier'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Compact'));
    await tester.pumpAndSettle();
    // « Option 1 » fait deux mots : refusé en compact.
    await tester.tap(find.text('Enregistrer'));
    await tester.pumpAndSettle();
    expect(find.text('Un seul mot en mode compact'), findsNWidgets(2));

    await tester.enterText(
        find.widgetWithText(TextFormField, 'Option 1'), 'Droite');
    await tester.enterText(
        find.widgetWithText(TextFormField, 'Option 2'), 'Gauche');
    await tester.tap(find.text('Champ de précision'));
    await tester.tap(find.text('Enregistrer'));
    await tester.pumpAndSettle();

    expect(find.byType(SegmentedButton<int>), findsOneWidget);
    expect(find.text('Précision'), findsOneWidget);
    await sauvegarder(tester);
    final c = (await elementsEnBase(tester, uuid)).single as ChampModele;
    expect(c.compact, isTrue);
    expect(c.precision, isTrue);
    expect(c.options.map((o) => o.libelle), ['Droite', 'Gauche']);
    await demonter(tester);
  });

  testWidgets('attributs : boutons bascule de l\'en-tête, selon le type',
      (tester) async {
    final uuid = await monter(tester);
    await tester.tap(entree('Mesure'));
    await tester.pumpAndSettle();

    // Mesure : les 4 attributs ; bascule « Suivi » écrite au brouillon.
    final suivi = find.byTooltip(Attribut.suivi.aide());
    expect(suivi, findsOneWidget);
    expect(find.byTooltip(Attribut.memo.aide()), findsOneWidget);
    await tester.tap(suivi);
    await tester.pumpAndSettle();
    expect(
        tester.widget<IconButton>(
            find.ancestor(of: find.byIcon(Icons.insights), matching: find.byType(IconButton))),
        isA<IconButton>().having((b) => b.isSelected, 'isSelected', isTrue));

    // Texte fixe : invisible PDF seul.
    await tester.tap(entree('Texte fixe'));
    await tester.pumpAndSettle();
    expect(find.byTooltip(Attribut.invisiblePdf.aide()), findsOneWidget);
    expect(find.byTooltip(Attribut.desactive.aide()), findsNothing);
    expect(find.byTooltip(Attribut.memo.aide()), findsNothing);

    await sauvegarder(tester);
    final elements = await elementsEnBase(tester, uuid);
    expect((elements.first as ChampModele).attributs.suivi, isTrue);
    await demonter(tester);
  });

  testWidgets('précision du choix multiple : sur la ligne de chaque option',
      (tester) async {
    await monter(tester);
    await tester.tap(entree('Choix'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Modifier'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Choix multiple'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Champ de précision'));
    await tester.tap(find.text('Enregistrer'));
    await tester.pumpAndSettle();

    // Un champ « Précision » par option, aligné sur sa case.
    final precisions = find.widgetWithText(TextField, 'Précision');
    expect(precisions, findsNWidgets(2));
    expect(tester.getCenter(precisions.first).dy,
        moreOrLessEquals(tester.getCenter(find.text('Option 1')).dy,
            epsilon: 2));
    await demonter(tester);
  });

  testWidgets(
      'bloc titré contenant un champ à choix : rendu sans l\'assertion '
      '« ListTile background may be invisible »', (tester) async {
    tester.view.physicalSize = const Size(1500, 1000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    // Un bloc titré contenant un champ choix unique (RadioListTile) + un choix
    // multiple (CheckboxListTile) : ces ListTile peignent sur le fond du bloc.
    final uuid = (await tester.runAsync(() => repo.creer('Bilan')))!;
    final def = TemplateDefinition(sections: [
      SectionModele(uuid: 's1', titre: 'Examen', elements: [
        BlocModele(uuid: 'b1', titre: 'Épaule', elements: const [
          ChampModele(
            uuid: 'c1',
            type: TypeChamp.choixUnique,
            libelle: 'Côté',
            params: {
              'options': [
                {'libelle': 'Droite'},
                {'libelle': 'Gauche'},
              ],
            },
          ),
          ChampModele(
            uuid: 'c2',
            type: TypeChamp.choixMultiple,
            libelle: 'Signes',
            params: {
              'options': [
                {'libelle': 'Douleur'},
                {'libelle': 'Raideur'},
              ],
            },
          ),
        ]),
      ]),
    ]);
    await tester.runAsync(
        () => repo.enregistrer(uuid, nom: 'Bilan', definition: def));

    await tester.pumpWidget(
      ProviderScope(
        overrides: [appDatabaseProvider.overrideWithValue(db)],
        child: MaterialApp(home: TemplateDetailScreen(templateUuid: uuid)),
      ),
    );
    await tester.pumpAndSettle();

    // Les aperçus sont rendus dans le bloc…
    expect(find.text('Droite'), findsOneWidget);
    expect(find.text('Douleur'), findsOneWidget);
    // …sans qu'aucune assertion Flutter n'ait été levée au rendu.
    expect(tester.takeException(), isNull);
    await demonter(tester);
  });
}
