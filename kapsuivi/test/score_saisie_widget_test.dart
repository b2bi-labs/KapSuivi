// Score à la réalisation d'un bilan (tâche 7.5) : dialogue Réaliser écrit au fil
// de l'eau, la page affiche les valeurs stockées, interprétation modifiable.
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kapsuivi/core/database/app_database.dart';
import 'package:kapsuivi/features/bilan/data/models/score_definition.dart';
import 'package:kapsuivi/features/bilan/data/models/template_definition.dart';
import 'package:kapsuivi/features/bilan/data/models/valeur_champ.dart';
import 'package:kapsuivi/features/bilan/data/repositories/bilan_repository.dart';
import 'package:kapsuivi/features/bilan/data/repositories/score_repository.dart';
import 'package:kapsuivi/features/bilan/data/repositories/template_repository.dart';
import 'package:kapsuivi/features/bilan/presentation/screens/bilan_detail_screen.dart';

void main() {
  late AppDatabase db;
  late BilanRepository repo;
  late String bilan;
  late String lignee;

  setUp(() async {
    db = AppDatabase(NativeDatabase.memory());
    repo = BilanRepository(db);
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
    final scores = ScoreRepository(db);
    final scoreUuid = await scores.creer('EVA double');
    await scores.enregistrer(
      scoreUuid,
      nom: 'EVA double',
      definition: const ScoreDefinition(
        sousChamps: [
          SousChampScore(
              id: 'q1', libelle: 'Douleur', type: TypeSousChamp.mesure),
          SousChampScore(
            id: 'q2',
            libelle: 'Sommeil',
            type: TypeSousChamp.radio,
            options: [
              OptionValuee(libelle: 'Bon', valeur: 0),
              OptionValuee(libelle: 'Mauvais', valeur: 3),
            ],
          ),
          SousChampScore(
            id: 'r1',
            libelle: 'Total',
            type: TypeSousChamp.resultat,
            formule: 'q1 + q2',
          ),
        ],
        interpretation: Interpretation(resultatId: 'r1', plages: [
          PlageInterpretation(
              min: 0, max: 5, texte: 'Léger', couleur: 0xFF4CAF50),
          PlageInterpretation(min: 5, max: 100, texte: 'Sévère'),
        ]),
      ),
    );
    final modeles = TemplateRepository(db);
    final tpl = await modeles.creer('Douleur');
    await modeles.enregistrer(
      tpl,
      nom: 'Douleur',
      definition: TemplateDefinition(sections: [
        SectionModele(uuid: 's1', titre: 'Scores', elements: [
          ChampModele(
              uuid: 'c1',
              type: TypeChamp.score,
              libelle: 'Douleur globale',
              params: {'scoreUuid': scoreUuid}),
        ]),
      ]),
    );
    bilan =
        await repo.creerDepuisModele(traitementUuid: 't1', templateUuid: tpl);
    lignee = (await repo.charger(bilan))!.definitions.keys.single;
  });

  tearDown(() => db.close());

  Future<void> attendre(WidgetTester tester) async {
    await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 300)));
    await tester.pump();
  }

  Future<void> monter(WidgetTester tester) async {
    tester.view.physicalSize = const Size(1000, 1400);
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
  }

  /// Première zone de texte du dialogue Réaliser (la page en porte aussi).
  Finder champDialogue() => find
      .descendant(of: find.byType(Dialog), matching: find.byType(TextField))
      .first;

  Future<ValeurScore?> enBase(WidgetTester tester) async {
    await tester.pump(const Duration(seconds: 1));
    await attendre(tester);
    final v = (await tester.runAsync(() => repo.charger(bilan)))!.valeurs[lignee];
    return v is ValeurScore ? v : null;
  }

  Future<void> demonter(WidgetTester tester) async {
    await tester.pumpWidget(const SizedBox());
    await attendre(tester);
    await tester.pumpAndSettle();
  }

  testWidgets('avant réalisation : résultats « — » et interprétation à réaliser',
      (tester) async {
    await monter(tester);
    expect(find.text('Réaliser'), findsOneWidget);
    expect(find.text('—'), findsOneWidget);
    expect(find.text('À réaliser'), findsOneWidget);
    expect(find.byTooltip('Modifier l\'interprétation'), findsNothing);
    await demonter(tester);
  });

  testWidgets('Réaliser : les réponses sont écrites, la page affiche le stocké',
      (tester) async {
    await monter(tester);
    await tester.tap(find.text('Réaliser'));
    await tester.pumpAndSettle();

    await tester.enterText(champDialogue(), '4');
    await tester.pump();
    await tester.tap(find.text('Mauvais'));
    await tester.pump();

    // Total = 4 + 3 = 7 → « Sévère », écrit sans Valider.
    final v = (await enBase(tester))!;
    expect(v.saisie, {'q1': 4.0, 'q2': 1});
    expect(v.resultats['r1'], 7.0);
    expect(v.interpretation!.texte, 'Sévère');

    await tester.tap(find.text('Fermer'));
    await tester.pumpAndSettle();
    expect(find.text('7'), findsWidgets);
    expect(find.text('Sévère'), findsOneWidget);

    // Rouvrir : la mesure saisie est restituée.
    await tester.tap(find.text('Réaliser'));
    await tester.pumpAndSettle();
    expect(find.widgetWithText(TextField, '4'), findsOneWidget);
    await tester.tap(find.text('Fermer'));
    await tester.pumpAndSettle();
    await demonter(tester);
  });

  testWidgets('interprétation modifiable, puis proposition rétablie',
      (tester) async {
    await monter(tester);
    await tester.tap(find.text('Réaliser'));
    await tester.pumpAndSettle();
    await tester.enterText(champDialogue(), '2');
    await tester.pump();
    await tester.tap(find.text('Fermer'));
    await tester.pumpAndSettle();
    expect(find.text('Léger'), findsOneWidget);

    await tester.tap(find.byTooltip('Modifier l\'interprétation'));
    await tester.pumpAndSettle();
    await tester.enterText(find.widgetWithText(TextField, 'Léger'), 'Gêne modérée');
    await tester.tap(find.text('Enregistrer'));
    await tester.pumpAndSettle();
    expect(find.text('Gêne modérée'), findsOneWidget);

    var v = (await enBase(tester))!;
    expect(v.interpretation!.modifiee, isTrue);
    expect(v.interpretation!.couleur, 0xFF4CAF50); // couleur de la proposition

    // Une nouvelle réponse ne remplace pas le texte modifié.
    await tester.tap(find.text('Réaliser'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Mauvais'));
    await tester.pump();
    await tester.tap(find.text('Fermer'));
    await tester.pumpAndSettle();
    expect(find.text('Gêne modérée'), findsOneWidget);

    await tester.tap(find.text('Rétablir la proposition'));
    await tester.pumpAndSettle();
    expect(find.text('Sévère'), findsOneWidget); // 2 + 3 = 5 → Sévère
    v = (await enBase(tester))!;
    expect(v.interpretation!.modifiee, isFalse);
    await demonter(tester);
  });

  testWidgets('commentaire libre enregistré', (tester) async {
    await monter(tester);
    await tester.enterText(find.widgetWithText(TextField, ''), 'à surveiller');
    final v = (await enBase(tester))!;
    expect(v.commentaire, 'à surveiller');
    expect(v.saisie, isEmpty);
    await demonter(tester);
  });
}
