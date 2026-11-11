// Saisie des champs simples à la réalisation d'un bilan (tâche 7.3,
// design §10.8–§10.9) : texte, mesure, choix, tableau, attributs et sélection.
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kapsuivi/core/database/app_database.dart';
import 'package:kapsuivi/features/bilan/data/models/template_definition.dart';
import 'package:kapsuivi/features/bilan/data/models/valeur_champ.dart';
import 'package:kapsuivi/features/bilan/data/repositories/bilan_repository.dart';
import 'package:kapsuivi/features/bilan/data/repositories/template_repository.dart';
import 'package:kapsuivi/features/bilan/presentation/screens/bilan_detail_screen.dart';

void main() {
  late AppDatabase db;
  late BilanRepository repo;
  late String bilanUuid;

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
    final modeles = TemplateRepository(db);
    final tpl = await modeles.creer('Épaule');
    await modeles.enregistrer(
      tpl,
      nom: 'Épaule',
      definition: TemplateDefinition(sections: [
        SectionModele(uuid: 's1', titre: 'Examen', elements: [
          const ChampModele(
              uuid: 'c1', type: TypeChamp.texteCourt, libelle: 'Note'),
          const ChampModele(
              uuid: 'c2',
              type: TypeChamp.mesure,
              libelle: 'Amplitude',
              params: {'unite': 'cm'}),
          const ChampModele(
              uuid: 'c3',
              type: TypeChamp.choixUnique,
              libelle: 'Côté',
              params: {
                'options': [
                  {'libelle': 'Gauche'},
                  {'libelle': 'Droite'},
                ],
              }),
          const ChampModele(
              uuid: 'c4',
              type: TypeChamp.choixMultiple,
              libelle: 'Zones',
              params: {
                'precision': true,
                'options': [
                  {'libelle': 'Épaule'},
                  {'libelle': 'Coude'},
                ],
              }),
          TableauModele(uuid: 't', titre: 'Forces', cases: const [
            [
              ChampModele(uuid: 'c5', type: TypeChamp.mesure, params: {}),
              TexteModele(uuid: 'x1', contenu: 'kg'),
            ],
          ]),
        ]),
      ]),
    );
    bilanUuid =
        await repo.creerDepuisModele(traitementUuid: 't1', templateUuid: tpl);
  });

  tearDown(() => db.close());

  Future<void> attendre(WidgetTester tester) async {
    await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 250)));
    await tester.pump();
  }

  Future<void> monter(WidgetTester tester) async {
    tester.view.physicalSize = const Size(900, 1400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [appDatabaseProvider.overrideWithValue(db)],
        child: MaterialApp(
          home: BilanDetailScreen(
              patientId: '1', traitementId: '1', bilanUuid: bilanUuid),
        ),
      ),
    );
    await tester.pump();
    await attendre(tester);
    await tester.pumpAndSettle();
  }

  Future<void> demonter(WidgetTester tester) async {
    await tester.pumpWidget(const SizedBox());
    await attendre(tester);
    await tester.pumpAndSettle();
  }

  /// Laisse passer le délai d'écriture puis relit les valeurs en base, par
  /// libellé de lignée (`''` pour une case sans libellé).
  Future<Map<String, ValeurChamp>> enBase(WidgetTester tester) async {
    await tester.pump(const Duration(seconds: 1));
    await attendre(tester);
    final charge = (await tester.runAsync(() => repo.charger(bilanUuid)))!;
    return {
      for (final e in charge.valeurs.entries)
        charge.definitions[e.key]!.libelle: e.value,
    };
  }

  testWidgets('texte court : la frappe est enregistrée', (tester) async {
    await monter(tester);
    await tester.enterText(find.byType(TextField).first, 'Douleur nocturne');
    final valeurs = await enBase(tester);
    expect((valeurs['Note'] as ValeurTexte).texte, 'Douleur nocturne');
    await demonter(tester);
  });

  testWidgets('mesure : virgule acceptée, texte invalide refusé',
      (tester) async {
    await monter(tester);
    final champ = find.widgetWithText(TextField, '').at(1);
    await tester.enterText(champ, '12,5');
    var valeurs = await enBase(tester);
    expect((valeurs['Amplitude'] as ValeurNombre).valeur, 12.5);
    expect(find.text('cm'), findsOneWidget);

    // Texte non convertible : erreur, la dernière valeur écrite est conservée.
    await tester.enterText(find.widgetWithText(TextField, '12,5'), '-');
    await tester.pump();
    expect(find.text('Nombre attendu'), findsOneWidget);
    valeurs = await enBase(tester);
    expect((valeurs['Amplitude'] as ValeurNombre).valeur, 12.5);
    await demonter(tester);
  });

  testWidgets('choix unique : choisir puis re-cliquer désélectionne',
      (tester) async {
    await monter(tester);
    await tester.tap(find.text('Gauche'));
    var valeurs = await enBase(tester);
    expect((valeurs['Côté'] as ValeurChoix).option, 0);

    await tester.tap(find.text('Droite'));
    valeurs = await enBase(tester);
    expect((valeurs['Côté'] as ValeurChoix).option, 1);

    await tester.tap(find.text('Droite'));
    valeurs = await enBase(tester);
    expect(valeurs.containsKey('Côté'), isFalse);
    await demonter(tester);
  });

  testWidgets('choix multiple : précision par option cochée', (tester) async {
    await monter(tester);
    expect(find.widgetWithText(TextField, 'Précision'), findsNothing);
    await tester.tap(find.text('Coude'));
    await tester.pump();
    final precision = find.widgetWithText(TextField, 'Précision');
    expect(precision, findsOneWidget);
    await tester.enterText(precision, 'côté droit');
    var valeurs = await enBase(tester);
    var multiple = valeurs['Zones'] as ValeurChoixMultiple;
    expect(multiple.options.single.option, 1);
    expect(multiple.options.single.precision, 'côté droit');

    // Décocher retire l'option et sa précision.
    await tester.tap(find.text('Coude'));
    valeurs = await enBase(tester);
    expect(valeurs.containsKey('Zones'), isFalse);
    await demonter(tester);
  });

  testWidgets('tableau : une case mesure s\'enregistre', (tester) async {
    await monter(tester);
    expect(find.text('Forces'), findsOneWidget);
    expect(find.text('kg'), findsOneWidget);
    await tester.enterText(find.byType(TextField).last, '42');
    final valeurs = await enBase(tester);
    expect((valeurs[''] as ValeurNombre).valeur, 42);
    await demonter(tester);
  });

  testWidgets('désactiver un champ le replie et conserve sa valeur',
      (tester) async {
    await monter(tester);
    await tester.enterText(find.byType(TextField).first, 'garder');
    await enBase(tester);

    // Un appui sur le champ le sélectionne : les boutons d'attributs apparaissent.
    await tester.tap(find.byType(TextField).first);
    await tester.pump();
    final desactiver = find.byWidgetPredicate((w) =>
        w is IconButton &&
        (w.tooltip ?? '').startsWith('Désactivé par défaut'));
    expect(desactiver, findsWidgets);
    await tester.tap(desactiver.first);
    await tester.pumpAndSettle();
    expect(find.text('garder'), findsNothing);

    // Réactivé : la valeur est restituée.
    await tester.tap(find.text('Note'));
    await tester.pump();
    await tester.tap(find.byWidgetPredicate((w) =>
        w is IconButton &&
        (w.tooltip ?? '').startsWith('Désactivé par défaut')).first);
    await tester.pumpAndSettle();
    expect(find.text('garder'), findsOneWidget);
    await demonter(tester);
  });
}
