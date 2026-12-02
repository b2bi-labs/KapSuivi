// Écran Patients : recherche insensible à la casse et aux accents, croix
// d'effacement, et ouverture de la fiche à la création d'un patient.
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:kapsuivi/core/database/app_database.dart';
import 'package:kapsuivi/features/patients/presentation/screens/patients_screen.dart';

void main() {
  late AppDatabase db;
  late GoRouter routeur;

  setUp(() async {
    db = AppDatabase(NativeDatabase.memory());
    for (final (uuid, nom, prenom) in [
      ('p1', 'DUPONT', 'Hélène'),
      ('p2', 'ÉLOI', 'Marc'),
      ('p3', 'MARTIN', 'Zoé'),
    ]) {
      await db.customStatement(
          "INSERT INTO patients (uuid, nom, prenom, date_naissance, date_creation, date_mise_a_jour) "
          "VALUES ('$uuid', '$nom', '$prenom', 0, 0, 0)");
    }
    routeur = GoRouter(
      initialLocation: '/patients',
      routes: [
        GoRoute(
          path: '/patients',
          builder: (_, _) => const PatientsScreen(),
          routes: [
            GoRoute(
              path: ':id',
              builder: (_, state) =>
                  Text('FICHE ${state.pathParameters['id']}'),
            ),
          ],
        ),
      ],
    );
  });

  tearDown(() => db.close());

  Future<void> attendre(WidgetTester tester) async {
    await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 300)));
    await tester.pump();
  }

  Future<void> monter(WidgetTester tester) async {
    tester.view.physicalSize = const Size(900, 1000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(ProviderScope(
      overrides: [appDatabaseProvider.overrideWithValue(db)],
      child: MaterialApp.router(routerConfig: routeur),
    ));
    await tester.pump();
    await attendre(tester);
    await tester.pumpAndSettle();
  }

  Future<void> demonter(WidgetTester tester) async {
    await tester.pumpWidget(const SizedBox());
    await attendre(tester);
    await tester.pumpAndSettle();
  }

  Future<void> chercher(WidgetTester tester, String texte) async {
    await tester.enterText(find.byType(TextField).first, texte);
    await tester.pump();
    await attendre(tester);
  }

  testWidgets('recherche insensible à la casse et aux accents', (tester) async {
    await monter(tester);
    expect(find.text('DUPONT Hélène'), findsOneWidget);
    expect(find.text('MARTIN Zoé'), findsOneWidget);

    await chercher(tester, 'helene'); // sans accent → « Hélène »
    expect(find.text('DUPONT Hélène'), findsOneWidget);
    expect(find.text('MARTIN Zoé'), findsNothing);

    await chercher(tester, 'HÉLÈNE'); // casse + accents différents
    expect(find.text('DUPONT Hélène'), findsOneWidget);

    await chercher(tester, 'eloi'); // nom stocké « ÉLOI »
    expect(find.text('ÉLOI Marc'), findsOneWidget);
    expect(find.text('DUPONT Hélène'), findsNothing);

    await chercher(tester, 'zoe'); // prénom « Zoé »
    expect(find.text('MARTIN Zoé'), findsOneWidget);

    await chercher(tester, 'dupont'); // minuscules → « DUPONT »
    expect(find.text('DUPONT Hélène'), findsOneWidget);

    await chercher(tester, 'introuvable');
    expect(find.textContaining('Aucun résultat'), findsOneWidget);
    await demonter(tester);
  });

  testWidgets('la croix efface la recherche et disparaît', (tester) async {
    await monter(tester);
    expect(find.byTooltip('Effacer'), findsNothing); // champ vide

    await chercher(tester, 'dupont');
    expect(find.byTooltip('Effacer'), findsOneWidget);
    expect(find.text('MARTIN Zoé'), findsNothing);

    await tester.tap(find.byTooltip('Effacer'));
    await tester.pump();
    await attendre(tester);

    expect(tester.widget<TextField>(find.byType(TextField).first)
        .controller!
        .text, isEmpty);
    expect(find.byTooltip('Effacer'), findsNothing);
    expect(find.text('MARTIN Zoé'), findsOneWidget); // liste complète
    await demonter(tester);
  });

  testWidgets('créer un patient ouvre sa fiche', (tester) async {
    await monter(tester);
    await tester.tap(find.text('Nouveau patient'));
    await tester.pumpAndSettle();

    await tester.enterText(
        find.widgetWithText(TextFormField, 'Nom *'), 'Leroy');
    await tester.enterText(
        find.widgetWithText(TextFormField, 'Prénom *'), 'paul');
    await tester.enterText(
        find.widgetWithText(TextFormField, 'Date de naissance *'), '13101992');
    await tester.pump();

    await tester.tap(find.text('Créer le patient'));
    await tester.pump();
    await attendre(tester);
    await attendre(tester);
    await tester.pumpAndSettle();

    // La fiche est ouverte (la route /patients/:id reçoit l'id créé), et non
    // un retour sur la liste.
    final ids = (await tester.runAsync(() => db.select(db.patients).get()))!;
    final cree = ids.firstWhere((p) => p.nom == 'LEROY');
    expect(find.text('FICHE ${cree.id}'), findsOneWidget);
    expect(find.text('Nouveau patient'), findsNothing);
    await demonter(tester);
  });
}
