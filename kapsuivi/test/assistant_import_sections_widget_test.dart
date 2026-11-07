// Import de sections dans l'éditeur de modèle de bilan (tâche #6a-import,
// R2.52–R2.59, design §9.6.7) : assistant à deux pages + aperçu en lecture
// seule, ajout en fin de modèle de copies à uuids neufs.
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

  /// Ouvre l'éditeur du modèle « Bilan épaule » (une section vide).
  Future<String> monter(WidgetTester tester) async {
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

  /// Crée en base un modèle source « Bilan genou » à deux sections :
  /// « Palpation » (champ « Douleur ») puis « Mobilité » (champ « Flexion »).
  ///
  /// À appeler **avant** [monter] : une écriture sous `runAsync` pendant qu'un
  /// flux Drift est écouté dans la zone du test ne se termine jamais.
  Future<TemplateDefinition> creerSource(WidgetTester tester) async {
    return (await tester.runAsync(() async {
      final uuid = await repo.creer('Bilan genou');
      var def = TemplateDefinition.nouveau();
      def = def.renommerSection(def.sections.first.uuid, 'Palpation');
      def = def.insererEnDernier(
          ChampModele.nouveau(TypeChamp.texteCourt).copyWith(libelle: 'Douleur'),
          def.sections.first.uuid);
      def = def.ajouterSection('Mobilité');
      def = def.insererEnDernier(
          ChampModele.nouveau(TypeChamp.mesure).copyWith(libelle: 'Flexion'),
          def.sections.last.uuid);
      await repo.enregistrer(uuid, nom: 'Bilan genou', definition: def);
      return def;
    }))!;
  }

  Future<void> ouvrirAssistant(WidgetTester tester) async {
    // 800 px de large : sections en onglets, import via le menu « ⋮ ».
    await tester.tap(find.byTooltip('Actions sur les sections'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Importer des sections'));
    await tester.pumpAndSettle();
  }

  Finder dansDialogue(Finder f) =>
      find.descendant(of: find.byType(Dialog), matching: f);

  bool sauvegardeActive(WidgetTester tester) => tester
      .widget<FilledButton>(find.widgetWithText(FilledButton, 'Sauvegarder'))
      .enabled;

  Future<void> demonter(WidgetTester tester) async {
    await tester.pumpWidget(const SizedBox());
    await tester.pumpAndSettle();
  }

  testWidgets('page 1 : le modèle courant est exclu, la recherche filtre',
      (tester) async {
    await creerSource(tester);
    await monter(tester);
    await ouvrirAssistant(tester);

    expect(dansDialogue(find.text('Bilan genou')), findsOneWidget);
    expect(dansDialogue(find.text('2 sections')), findsOneWidget);
    // Le modèle en cours d'édition n'est pas proposé (R2.53).
    expect(dansDialogue(find.text('Bilan épaule')), findsNothing);

    await tester.enterText(dansDialogue(find.byType(TextField)), 'xyz');
    await tester.pumpAndSettle();
    expect(find.text('Aucun résultat pour « xyz ».'), findsOneWidget);

    // Insensible à la casse et aux accents.
    await tester.enterText(dansDialogue(find.byType(TextField)), 'GENOU');
    await tester.pumpAndSettle();
    expect(dansDialogue(find.text('Bilan genou')), findsOneWidget);
    await demonter(tester);
  });

  testWidgets('import de deux sections : ajoutées en fin, ordre d\'origine, '
      'première importée active, uuids neufs', (tester) async {
    final source = await creerSource(tester);
    final uuid = await monter(tester);
    await ouvrirAssistant(tester);

    await tester.tap(dansDialogue(find.text('Bilan genou')));
    await tester.pumpAndSettle();
    expect(dansDialogue(find.text('Palpation')), findsOneWidget);
    expect(dansDialogue(find.text('Mobilité')), findsOneWidget);

    // Rien de coché : validation impossible.
    final bouton = find.widgetWithText(FilledButton, 'Importer');
    expect(tester.widget<FilledButton>(bouton).enabled, isFalse);

    // Cochées dans l'ordre inverse : l'ordre du modèle d'origine l'emporte.
    await tester.tap(find.widgetWithText(CheckboxListTile, 'Mobilité'));
    await tester.tap(find.widgetWithText(CheckboxListTile, 'Palpation'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, 'Importer 2 sections'));
    await tester.pumpAndSettle();

    // Dialogue fermé, onglets ajoutés en fin, première importée active.
    expect(find.byType(Dialog), findsNothing);
    expect(find.text('Section 1'), findsWidgets);
    expect(find.text('Palpation'), findsWidgets);
    expect(find.text('Mobilité'), findsWidgets);
    expect(find.text('Douleur'), findsOneWidget);
    expect(sauvegardeActive(tester), isTrue);

    // Sauvegarde directe : une section vide n'ouvre plus d'avertissement.
    await tester.tap(find.widgetWithText(FilledButton, 'Sauvegarder'));
    await tester.pumpAndSettle();
    expect(find.text('Modèle incomplet'), findsNothing);

    final enBase = TemplateDefinition.decode(
        (await tester.runAsync(() => repo.watchByUuid(uuid).first))!.structure);
    expect(enBase.sections.map((s) => s.titre),
        ['Section 1', 'Palpation', 'Mobilité']);

    // Copies indépendantes : aucun uuid (section ou élément) du modèle source.
    final uuidsSource = {
      for (final s in source.sections) s.uuid,
      for (final n in source.noeuds) n.element.uuid,
    };
    final uuidsImportes = {
      for (final s in enBase.sections.skip(1)) s.uuid,
      for (final n in enBase.noeuds)
        if (n.sectionUuid != enBase.sections.first.uuid) n.element.uuid,
    };
    expect(uuidsImportes, hasLength(4));
    expect(uuidsImportes.intersection(uuidsSource), isEmpty);
    expect(((enBase.sections[1].elements.single) as ChampModele).libelle,
        'Douleur');
    await demonter(tester);
  });

  testWidgets('aperçu : lecture seule ; « Ajouter » coche, « Retour » non',
      (tester) async {
    await creerSource(tester);
    await monter(tester);
    await ouvrirAssistant(tester);
    await tester.tap(dansDialogue(find.text('Bilan genou')));
    await tester.pumpAndSettle();

    // Aperçu de « Palpation » : rendu réel du champ, sans en-tête d'actions.
    await tester.tap(find.byTooltip('Aperçu').first);
    await tester.pumpAndSettle();
    expect(dansDialogue(find.text('Douleur')), findsOneWidget);
    await tester.tap(dansDialogue(find.text('Douleur')));
    await tester.pumpAndSettle();
    expect(find.byTooltip('Glisser pour déplacer'), findsNothing);
    expect(find.byTooltip('Dupliquer'), findsNothing);

    // « Ajouter cette section » : retour à la liste, case cochée.
    await tester.tap(find.text('Ajouter cette section'));
    await tester.pumpAndSettle();
    expect(
        tester
            .widget<CheckboxListTile>(
                find.widgetWithText(CheckboxListTile, 'Palpation'))
            .value,
        isTrue);

    // « Retour » depuis l'aperçu de « Mobilité » : rien de coché.
    await tester.tap(find.byTooltip('Aperçu').last);
    await tester.pumpAndSettle();
    expect(dansDialogue(find.text('Flexion')), findsOneWidget);
    await tester.tap(find.text('Retour'));
    await tester.pumpAndSettle();
    expect(
        tester
            .widget<CheckboxListTile>(
                find.widgetWithText(CheckboxListTile, 'Mobilité'))
            .value,
        isFalse);
    expect(find.widgetWithText(FilledButton, 'Importer'), findsOneWidget);
    await demonter(tester);
  });

  testWidgets('fermer sans importer ne modifie pas le brouillon (R2.55)',
      (tester) async {
    await creerSource(tester);
    await monter(tester);
    await ouvrirAssistant(tester);
    await tester.tap(dansDialogue(find.text('Bilan genou')));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(CheckboxListTile, 'Palpation'));
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('Fermer'));
    await tester.pumpAndSettle();

    expect(find.byType(Dialog), findsNothing);
    expect(sauvegardeActive(tester), isFalse);
    expect(find.text('Palpation'), findsNothing);
    await demonter(tester);
  });

  testWidgets('« Retour » ramène à la liste des modèles, recherche conservée',
      (tester) async {
    await creerSource(tester);
    await monter(tester);
    await ouvrirAssistant(tester);

    await tester.enterText(dansDialogue(find.byType(TextField)), 'genou');
    await tester.pumpAndSettle();
    await tester.tap(dansDialogue(find.text('Bilan genou')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Retour'));
    await tester.pumpAndSettle();

    expect(dansDialogue(find.text('Bilan genou')), findsOneWidget);
    // Le champ réaffiche la requête saisie, pas seulement la liste filtrée.
    expect(
        tester
            .widget<TextField>(dansDialogue(find.byType(TextField)))
            .controller!
            .text,
        'genou');
    await demonter(tester);
  });
}
