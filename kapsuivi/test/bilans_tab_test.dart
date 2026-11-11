// Onglet Bilans d'un traitement et parcours « Nouveau bilan » (tâche 7.2,
// design §10.12) : liste, statut, ouverture, choix du modèle, avertissement,
// création immédiate.
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:kapsuivi/core/database/app_database.dart';
import 'package:kapsuivi/features/bilan/data/models/statut_bilan.dart';
import 'package:kapsuivi/features/bilan/data/models/template_definition.dart';
import 'package:kapsuivi/features/bilan/data/models/valeur_champ.dart';
import 'package:kapsuivi/features/bilan/data/repositories/bilan_repository.dart';
import 'package:kapsuivi/features/bilan/data/repositories/score_repository.dart';
import 'package:kapsuivi/features/bilan/data/repositories/template_repository.dart';
import 'package:kapsuivi/features/traitements/presentation/widgets/bilans_tab.dart';

void main() {
  late AppDatabase db;
  late BilanRepository repo;
  late TemplateRepository modeles;

  setUp(() async {
    db = AppDatabase(NativeDatabase.memory());
    repo = BilanRepository(db);
    modeles = TemplateRepository(db);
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
  });

  tearDown(() => db.close());

  Future<String> creerModele(String nom, List<ElementModele> elements) async {
    final uuid = await modeles.creer(nom);
    await modeles.enregistrer(uuid,
        nom: nom,
        definition: TemplateDefinition(sections: [
          SectionModele(uuid: 's', titre: 'Examen', elements: elements),
        ]));
    return uuid;
  }

  Future<void> attendre(WidgetTester tester) async {
    await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 250)));
    await tester.pump();
  }

  Future<void> demonter(WidgetTester tester) async {
    await tester.pumpWidget(const SizedBox());
    await attendre(tester);
    await tester.pumpAndSettle();
  }

  /// Onglet + bouton « Nouveau bilan » ; la route d'un bilan est un simple
  /// texte (l'écran lui-même est testé ailleurs).
  Future<void> monter(WidgetTester tester) async {
    tester.view.physicalSize = const Size(900, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final router = GoRouter(routes: [
      GoRoute(
        path: '/',
        builder: (context, state) => Scaffold(
          body: const BilansTab(
              traitementUuid: 't1', patientId: 1, traitementId: 1),
          floatingActionButton: Consumer(
            builder: (context, ref, _) => FloatingActionButton.extended(
              onPressed: () => ouvrirNouveauBilan(context, ref,
                  traitementUuid: 't1', patientId: 1, traitementId: 1),
              label: const Text('Nouveau bilan'),
            ),
          ),
        ),
      ),
      GoRoute(
        path: '/patients/:id/traitements/:traitementId/bilans/:bilanUuid',
        builder: (context, state) =>
            Scaffold(body: Text('OUVERT ${state.pathParameters['bilanUuid']}')),
      ),
    ]);
    await tester.pumpWidget(ProviderScope(
      overrides: [appDatabaseProvider.overrideWithValue(db)],
      child: MaterialApp.router(routerConfig: router),
    ));
    await tester.pump();
    await attendre(tester);
    await tester.pumpAndSettle();
  }

  testWidgets('aucun bilan : état vide', (tester) async {
    await monter(tester);
    expect(find.text('Aucun bilan'), findsOneWidget);
    await demonter(tester);
  });

  testWidgets('liste : titre, date et statut en texte, récent d\'abord',
      (tester) async {
    final m = await creerModele('Épaule', const [
      ChampModele(uuid: 'c', type: TypeChamp.mesure, libelle: 'EVA'),
    ]);
    final a = await repo.creerDepuisModele(
        traitementUuid: 't1',
        templateUuid: m,
        maintenant: DateTime(2026, 3, 1, 10));
    final b = await repo.creerDepuisModele(
        traitementUuid: 't1',
        templateUuid: m,
        maintenant: DateTime(2026, 5, 2, 10));
    await repo.appliquer(a, const LotBilan(statut: StatutBilan.aJour));
    await monter(tester);

    expect(find.text('Aucun bilan'), findsNothing);
    final titres = tester
        .widgetList<Text>(find.text('Épaule - Initial'))
        .map((t) => t.data)
        .toList();
    expect(titres, ['Épaule - Initial', 'Épaule - Initial']);
    // Le plus récent d'abord.
    expect(tester.getTopLeft(find.text('02/05/2026')).dy,
        lessThan(tester.getTopLeft(find.text('01/03/2026')).dy));
    expect(find.text('02/05/2026'), findsOneWidget);
    expect(find.text('À compléter'), findsOneWidget);
    expect(find.text('À jour'), findsOneWidget);

    await tester.tap(find.textContaining('01/03/2026').first);
    await tester.pumpAndSettle();
    expect(find.text('OUVERT $a'), findsOneWidget);
    expect(b, isNot(a));
    await demonter(tester);
  });

  testWidgets('nouveau bilan sans modèle : message vers la Base Bilan',
      (tester) async {
    await monter(tester);
    await tester.tap(find.text('Nouveau bilan'));
    await tester.pump();
    await attendre(tester);
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.textContaining('Aucun modèle de bilan'), findsOneWidget);
    expect(await db.select(db.bilans).get(), isEmpty);
    await demonter(tester);
  });

  testWidgets('nouveau bilan : choix du modèle, création immédiate, ouverture',
      (tester) async {
    await creerModele('Genou', const [
      ChampModele(uuid: 'c', type: TypeChamp.mesure, libelle: 'EVA'),
    ]);
    await creerModele('Épaule', const [
      ChampModele(uuid: 'c', type: TypeChamp.mesure, libelle: 'EVA'),
    ]);
    await monter(tester);

    await tester.tap(find.text('Nouveau bilan'));
    await tester.pump();
    await attendre(tester);
    await tester.pumpAndSettle();
    expect(find.text('Épaule'), findsOneWidget);
    expect(find.text('Genou'), findsOneWidget);

    // Recherche par titre.
    await tester.enterText(find.byType(TextField), 'epa');
    await tester.pumpAndSettle();
    expect(find.text('Genou'), findsNothing);

    await tester.tap(find.text('Épaule'));
    await tester.pump();
    await attendre(tester);
    await tester.pumpAndSettle();

    final bilans = (await tester.runAsync(() => db.select(db.bilans).get()))!;
    expect(bilans, hasLength(1));
    expect(bilans.single.titre, 'Épaule - Initial');
    expect(find.text('OUVERT ${bilans.single.uuid}'), findsOneWidget);
    await demonter(tester);
  });

  testWidgets('nouveau bilan depuis un bilan existant : suivi, mêmes valeurs',
      (tester) async {
    final m = await creerModele('Épaule', const [
      ChampModele(uuid: 'c', type: TypeChamp.mesure, libelle: 'EVA'),
    ]);
    final initial =
        await repo.creerDepuisModele(traitementUuid: 't1', templateUuid: m);
    final eva = (await repo.charger(initial))!.definitions.keys.single;
    await repo.appliquer(
        initial,
        LotBilan(
            valeurs: {eva: const ValeurNombre(7)}, statut: StatutBilan.aJour));
    await monter(tester);

    await tester.tap(find.text('Nouveau bilan'));
    await tester.pump();
    await attendre(tester);
    await tester.pumpAndSettle();
    // Premier onglet par défaut quand un bilan peut être dérivé.
    expect(find.text('Depuis un bilan existant'), findsOneWidget);
    expect(find.text('Depuis un nouveau modèle'), findsOneWidget);
    await tester.tap(find.descendant(
        of: find.byType(NouveauBilanForm),
        matching: find.text('Épaule - Initial')));
    await tester.pump();
    await attendre(tester);
    await tester.pumpAndSettle();

    final bilans = (await tester.runAsync(() => db.select(db.bilans).get()))!;
    expect(bilans, hasLength(2));
    final suivi = bilans.firstWhere((b) => b.uuid != initial);
    expect(suivi.titre, 'Épaule - Suivi');
    expect(StatutBilan.fromCode(suivi.statut), StatutBilan.aCompleter);
    final c = (await tester.runAsync(() => repo.charger(suivi.uuid)))!;
    expect(c.valeurs[eva], const ValeurNombre(7));
    expect(find.text('OUVERT ${suivi.uuid}'), findsOneWidget);
    await demonter(tester);
  });

  testWidgets('formulaire : onglets, message sans bilan à dériver',
      (tester) async {
    await creerModele('Genou', const [
      ChampModele(uuid: 'c', type: TypeChamp.mesure, libelle: 'EVA'),
    ]);
    await monter(tester);
    await tester.tap(find.text('Nouveau bilan'));
    await tester.pump();
    await attendre(tester);
    await tester.pumpAndSettle();
    // Aucun bilan : l'onglet des modèles est ouvert d'emblée.
    expect(find.text('Genou'), findsOneWidget);
    await tester.tap(find.text('Depuis un bilan existant'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Aucun bilan à dériver'), findsOneWidget);
    await tester.tap(find.text('Depuis un nouveau modèle'));
    await tester.pumpAndSettle();
    expect(find.text('Genou'), findsOneWidget);
    await tester.tap(find.byTooltip('Fermer'));
    await tester.pumpAndSettle();
    expect(await tester.runAsync(() => db.select(db.bilans).get()), isEmpty);
    await demonter(tester);
  });

  testWidgets('modèle avec score introuvable : avertissement avant création',
      (tester) async {
    await creerModele('Score', const [
      ChampModele(
          uuid: 'c',
          type: TypeChamp.score,
          libelle: 'Oswestry',
          params: {'scoreUuid': 'absent'}),
    ]);
    await monter(tester);

    await tester.tap(find.text('Nouveau bilan'));
    await tester.pump();
    await attendre(tester);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Score'));
    await tester.pump();
    await attendre(tester);
    await tester.pumpAndSettle();

    expect(find.text('Modèle incomplet'), findsOneWidget);
    expect(find.textContaining('Oswestry'), findsOneWidget);
    await tester.tap(find.text('Annuler'));
    await tester.pumpAndSettle();
    expect(await tester.runAsync(() => db.select(db.bilans).get()), isEmpty);

    // Créer quand même : le bilan existe, sans définition de score figée.
    await tester.tap(find.text('Nouveau bilan'));
    await tester.pump();
    await attendre(tester);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Score'));
    await tester.pump();
    await attendre(tester);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Créer quand même'));
    await tester.pump();
    await attendre(tester);
    await tester.pumpAndSettle();
    expect(await tester.runAsync(() => db.select(db.bilans).get()),
        hasLength(1));
    await demonter(tester);
  });

  test('problemesAvantCreation : modèle valide sans problème, score connu',
      () async {
    final scores = ScoreRepository(db);
    final s = await scores.creer('Connu');
    final m = await creerModele('Ok', [
      const ChampModele(uuid: 'c1', type: TypeChamp.mesure, libelle: 'EVA'),
      ChampModele(
          uuid: 'c2',
          type: TypeChamp.score,
          libelle: 'Score',
          params: {'scoreUuid': s}),
    ]);
    expect(await repo.problemesAvantCreation(m), isEmpty);
    expect(await repo.problemesAvantCreation('inconnu'), isNotEmpty);
  });
}
