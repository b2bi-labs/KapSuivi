// Aide à la saisie rapide d'un champ texte à la réalisation d'un bilan : volet
// de boutons sous le champ focalisé, insertion au curseur, espace automatique.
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
              uuid: 'c1',
              type: TypeChamp.texteCourt,
              libelle: 'Note',
              params: {
                'aideSaisie': true,
                'aideSaisieTextes': ['Douleur', 'au repos', '.'],
              }),
          const ChampModele(
              uuid: 'c2',
              type: TypeChamp.texteLong,
              libelle: 'Compte rendu',
              params: {
                'aideSaisie': true,
                'aideSaisieTextes': ['RAS'],
              }),
          const ChampModele(
              uuid: 'c3', type: TypeChamp.texteCourt, libelle: 'Autre'),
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

  Future<Map<String, ValeurChamp>> enBase(WidgetTester tester) async {
    await tester.pump(const Duration(seconds: 1));
    await attendre(tester);
    final charge = (await tester.runAsync(() => repo.charger(bilanUuid)))!;
    return {
      for (final e in charge.valeurs.entries)
        charge.definitions[e.key]!.libelle: e.value,
    };
  }

  /// Champ « Note » (premier champ texte de la page).
  Finder note() => find.byType(TextField).first;

  String texteDe(WidgetTester tester, Finder f) =>
      tester.widget<TextField>(f).controller!.text;

  testWidgets('le volet n\'apparaît que sous le champ qui a le focus',
      (tester) async {
    await monter(tester);
    expect(find.text('Saisie rapide'), findsNothing);

    await tester.tap(note());
    await tester.pumpAndSettle();
    expect(find.text('Saisie rapide'), findsOneWidget);
    expect(find.text('Douleur'), findsOneWidget);
    expect(find.text('au repos'), findsOneWidget);

    // Un champ sans aide : le volet disparaît.
    await tester.tap(find.byType(TextField).last);
    await tester.pumpAndSettle();
    expect(find.text('Saisie rapide'), findsNothing);

    // Texte long avec aide : son propre volet.
    await tester.tap(find.byType(TextField).at(1));
    await tester.pumpAndSettle();
    expect(find.text('Saisie rapide'), findsOneWidget);
    expect(find.text('RAS'), findsOneWidget);
    await demonter(tester);
  });

  testWidgets('un bouton insère au curseur, le focus reste dans le champ',
      (tester) async {
    await monter(tester);
    await tester.tap(note());
    await tester.pumpAndSettle();

    await tester.tap(find.text('Douleur'));
    await tester.pumpAndSettle();
    expect(texteDe(tester, note()), 'Douleur');
    // Volet toujours là : le champ a gardé le focus.
    expect(find.text('Saisie rapide'), findsOneWidget);

    // Deuxième bouton : espace automatique, curseur à la fin.
    await tester.tap(find.text('au repos'));
    await tester.pumpAndSettle();
    expect(texteDe(tester, note()), 'Douleur au repos');
    final c = tester.widget<TextField>(note()).controller!;
    expect(c.selection, const TextSelection.collapsed(offset: 16));

    // Ponctuation : collée au mot.
    await tester.tap(find.text('.'));
    await tester.pumpAndSettle();
    expect(texteDe(tester, note()), 'Douleur au repos.');

    // L'insertion est enregistrée comme une saisie.
    final valeurs = await enBase(tester);
    expect((valeurs['Note'] as ValeurTexte).texte, 'Douleur au repos.');
    await demonter(tester);
  });

  testWidgets('frappe au clavier après un bouton : espace automatique',
      (tester) async {
    await monter(tester);
    await tester.tap(note());
    await tester.pumpAndSettle();
    await tester.tap(find.text('Douleur'));
    await tester.pumpAndSettle();

    await tester.enterText(note(), 'Douleurx');
    await tester.pump();
    expect(texteDe(tester, note()), 'Douleur x');

    // Ensuite plus d'ajout automatique.
    await tester.enterText(note(), 'Douleur xy');
    await tester.pump();
    expect(texteDe(tester, note()), 'Douleur xy');
    await demonter(tester);
  });

  testWidgets('le volet se replie sans perdre le focus', (tester) async {
    await monter(tester);
    await tester.tap(note());
    await tester.pumpAndSettle();
    await tester.tap(find.text('Saisie rapide'));
    await tester.pumpAndSettle();
    expect(find.text('Douleur'), findsNothing);
    expect(find.text('Saisie rapide'), findsOneWidget);

    await tester.tap(find.text('Saisie rapide'));
    await tester.pumpAndSettle();
    expect(find.text('Douleur'), findsOneWidget);
    await demonter(tester);
  });
}
