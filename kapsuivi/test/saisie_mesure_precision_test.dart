// Saisie d'une mesure avec champ de précision et d'un texte long réglé à la
// réalisation d'un bilan (design §10.9).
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
              type: TypeChamp.mesure,
              libelle: 'Force',
              params: {'unite': 'kg', 'precision': true}),
          const ChampModele(
              uuid: 'c2',
              type: TypeChamp.texteLong,
              libelle: 'Notes',
              params: {'lignes': 5}),
          const ChampModele(
              uuid: 'c3',
              type: TypeChamp.texteLong,
              libelle: 'Commentaire',
              params: {'lignes': 3, 'autoGrandissement': true}),
          const ChampModele(
              uuid: 'c4', type: TypeChamp.texteLong, libelle: 'Ancien'),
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

  testWidgets('mesure avec précision : valeur et précision se conservent',
      (tester) async {
    await monter(tester);
    final precision = find.widgetWithText(TextField, 'Précision');
    expect(precision, findsOneWidget);
    final valeur = find.byType(TextField).first;

    await tester.enterText(valeur, '12,5');
    await tester.enterText(precision, 'au repos');
    var v = (await enBase(tester))['Force'] as ValeurNombre;
    expect((v.valeur, v.precision), (12.5, 'au repos'));

    // Effacer la valeur garde la précision.
    await tester.enterText(valeur, '');
    v = (await enBase(tester))['Force'] as ValeurNombre;
    expect((v.valeur, v.precision), (null, 'au repos'));

    // Effacer la précision garde la valeur.
    await tester.enterText(valeur, '7');
    await tester.enterText(precision, '');
    v = (await enBase(tester))['Force'] as ValeurNombre;
    expect((v.valeur, v.precision), (7.0, null));

    // Tout effacé : plus de valeur enregistrée.
    await tester.enterText(valeur, '');
    expect((await enBase(tester)).containsKey('Force'), isFalse);
    await demonter(tester);
  });

  testWidgets('texte long : taille fixe, auto-grandissement, ancien format',
      (tester) async {
    await monter(tester);
    TextField champ(int i) => tester.widget<TextField>(find.byType(TextField).at(i));
    // 0 : mesure, 1 : précision, puis les trois textes longs.
    expect((champ(2).minLines, champ(2).maxLines), (5, 5));
    expect((champ(3).minLines, champ(3).maxLines), (3, null));
    expect((champ(4).minLines, champ(4).maxLines), (2, 4));
    // Multiligne : Entrée insère un saut de ligne.
    expect(champ(3).keyboardType, TextInputType.multiline);
    await demonter(tester);
  });
}
