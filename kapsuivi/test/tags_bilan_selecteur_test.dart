// Sélecteur de tags d'un bilan : ouvert via showAppFormModal (croix de
// fermeture visible), bascule d'un tag écrite immédiatement, et « Gérer » qui
// empile la gestion des tags sans fermer le modal.
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kapsuivi/core/database/app_database.dart';
import 'package:kapsuivi/features/bilan/data/models/template_definition.dart';
import 'package:kapsuivi/features/bilan/data/repositories/bilan_repository.dart';
import 'package:kapsuivi/features/bilan/data/repositories/bilan_tag_repository.dart';
import 'package:kapsuivi/features/bilan/data/repositories/template_repository.dart';
import 'package:kapsuivi/features/bilan/presentation/widgets/tags/tags_bilan.dart';

void main() {
  late AppDatabase db;
  late String bilanUuid;
  late String tagUuid;

  setUp(() async {
    db = AppDatabase(NativeDatabase.memory());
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
    await modeles.enregistrer(tpl,
        nom: 'Épaule',
        definition: const TemplateDefinition(sections: [
          SectionModele(uuid: 's1', titre: 'Examen'),
        ]));
    bilanUuid = await BilanRepository(db)
        .creerDepuisModele(traitementUuid: 't1', templateUuid: tpl);
    tagUuid = await BilanTagRepository(db)
        .creer(nom: 'Urgent', couleur: 0xFFE53935);
  });

  tearDown(() => db.close());

  Future<void> attendre(WidgetTester tester) async {
    await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 250)));
    await tester.pumpAndSettle();
  }

  Future<void> ouvrir(WidgetTester tester) async {
    tester.view.physicalSize = const Size(900, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [appDatabaseProvider.overrideWithValue(db)],
        child: MaterialApp(
          home: Builder(
            builder: (context) => Scaffold(
              body: ElevatedButton(
                onPressed: () => choisirTagsBilan(context, bilanUuid),
                child: const Text('Tags'),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('Tags'));
    await tester.pump();
    await attendre(tester);
  }

  Future<void> demonter(WidgetTester tester) async {
    await tester.pumpWidget(const SizedBox());
    await attendre(tester);
  }

  testWidgets('croix visible, sélection d\'un tag écrite en base',
      (tester) async {
    await ouvrir(tester);

    expect(find.text('Tags du bilan'), findsOneWidget);
    expect(find.byIcon(Icons.close), findsOneWidget);

    await tester.tap(find.text('Urgent'));
    await tester.pump();
    await attendre(tester);

    final liens =
        await tester.runAsync(() => db.select(db.bilanTagLiens).get());
    expect(liens!.map((l) => l.tagUuid), [tagUuid]);

    await tester.tap(find.byIcon(Icons.close));
    await tester.pumpAndSettle();
    expect(find.text('Tags du bilan'), findsNothing);
    await demonter(tester);
  });

  testWidgets('ouvert depuis une AppBar blanche : la croix garde la couleur du thème',
      (tester) async {
    tester.view.physicalSize = const Size(900, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [appDatabaseProvider.overrideWithValue(db)],
        child: MaterialApp(
          theme: ThemeData(useMaterial3: true),
          home: Scaffold(
            appBar: AppBar(
              backgroundColor: Colors.teal,
              foregroundColor: Colors.white,
              // Comme l'écran du bilan : puces dans les `actions` de l'AppBar.
              actions: [
                Builder(
                  builder: (context) => InkWell(
                    onTap: () => choisirTagsBilan(context, bilanUuid),
                    child: const Text('Tags'),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('Tags'));
    await tester.pump();
    await attendre(tester);

    final croix = find.byIcon(Icons.close);
    expect(croix, findsOneWidget);
    final contexte = tester.element(croix);
    expect(IconTheme.of(contexte).color, isNot(Colors.white));
    final bouton = tester.widget<IconButton>(
        find.ancestor(of: croix, matching: find.byType(IconButton)));
    final couleur = (bouton.style ?? const ButtonStyle())
        .foregroundColor
        ?.resolve(<WidgetState>{});
    expect(couleur, isNot(Colors.white));
    expect(
        IconButtonTheme.of(contexte).style?.foregroundColor?.resolve({}),
        isNot(Colors.white));
    await demonter(tester);
  });

  testWidgets('Gérer : le modal reste ouvert sous la gestion des tags',
      (tester) async {
    await ouvrir(tester);

    await tester.tap(find.text('Gérer'));
    await tester.pumpAndSettle();
    expect(find.text('Tags de Bilan'), findsOneWidget); // écran de gestion

    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(find.text('Tags de Bilan'), findsNothing);
    expect(find.text('Tags du bilan'), findsOneWidget); // modal retrouvé
    expect(find.byIcon(Icons.close), findsOneWidget);
    await demonter(tester);
  });
}
