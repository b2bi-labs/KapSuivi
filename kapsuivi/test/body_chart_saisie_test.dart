// Body chart à la réalisation d'un bilan (tâche 7.6) : le bouton Annoter ouvre
// le dialogue, Valider écrit le calque dans la valeur, Annuler n'écrit rien.
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kapsuivi/core/database/app_database.dart';
import 'package:kapsuivi/features/bilan/data/models/annotation_body_chart.dart';
import 'package:kapsuivi/features/bilan/data/models/template_definition.dart';
import 'package:kapsuivi/features/bilan/data/models/valeur_champ.dart';
import 'package:kapsuivi/features/bilan/data/repositories/bilan_repository.dart';
import 'package:kapsuivi/features/bilan/data/repositories/template_repository.dart';
import 'package:kapsuivi/features/bilan/presentation/screens/bilan_detail_screen.dart';
import 'package:kapsuivi/features/bilan/presentation/widgets/modele/body_chart_apercu.dart';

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
    await db.into(db.fondsBodyChart).insert(FondsBodyChartCompanion.insert(
          uuid: 'f1',
          nom: 'Dos',
          origine: 'importe',
          imagePath: 'absent.png',
          dateCreation: DateTime(2026),
          dateMiseAJour: DateTime(2026),
        ));
    final modeles = TemplateRepository(db);
    final tpl = await modeles.creer('Rachis');
    await modeles.enregistrer(
      tpl,
      nom: 'Rachis',
      definition: const TemplateDefinition(sections: [
        SectionModele(uuid: 's1', titre: 'Schéma', elements: [
          ChampModele(
              uuid: 'c1',
              type: TypeChamp.bodyChart,
              libelle: 'Douleurs',
              params: {'fondUuid': 'f1'}),
        ]),
      ]),
    );
    bilan =
        await repo.creerDepuisModele(traitementUuid: 't1', templateUuid: tpl);
    lignee = (await repo.charger(bilan))!.definitions.keys.single;
  });

  tearDown(() => db.close());

  Future<void> monter(WidgetTester tester) async {
    tester.view.physicalSize = const Size(1600, 1000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          appDatabaseProvider.overrideWithValue(db),
          fondRatioProvider((origine: 'importe', chemin: 'absent.png'))
              .overrideWith((ref) async => 1.0),
        ],
        child: MaterialApp(
          home: BilanDetailScreen(
              patientId: '1', traitementId: '1', bilanUuid: bilan),
        ),
      ),
    );
    await tester.pump();
    await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 300)));
    await tester.pumpAndSettle();
  }

  Future<ValeurChamp?> valeurEnBase(WidgetTester tester) async {
    await tester.pump(const Duration(seconds: 1));
    await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 300)));
    await tester.pump();
    return (await tester.runAsync(() => repo.charger(bilan)))!.valeurs[lignee];
  }

  Future<void> demonter(WidgetTester tester) async {
    await tester.pumpWidget(const SizedBox());
    await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 250)));
    await tester.pumpAndSettle();
  }

  testWidgets('Annoter puis Valider écrit le calque dans la valeur',
      (tester) async {
    await monter(tester);
    expect(find.text('Annoter'), findsOneWidget);
    await tester.tap(find.text('Annoter'));
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('Tampon'));
    await tester.tapAt(tester.getCenter(find.byKey(const Key('annotation-fond'))));
    await tester.pump();
    await tester.tap(find.text('Valider'));
    await tester.pumpAndSettle();

    final v = await valeurEnBase(tester) as ValeurBodyChart;
    // Le fond est celui du champ : pas de surcharge dans la valeur.
    expect(v.fondUuid, isNull);
    final calque = AnnotationBodyChart.fromJson(v.annotation)!;
    expect(calque.objets.single, isA<TamponAnnotation>());
    await demonter(tester);
  });

  testWidgets('Annuler n\'écrit rien', (tester) async {
    await monter(tester);
    await tester.tap(find.text('Annoter'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Annuler'));
    await tester.pumpAndSettle();
    expect(await valeurEnBase(tester), isNull);
    await demonter(tester);
  });
}
