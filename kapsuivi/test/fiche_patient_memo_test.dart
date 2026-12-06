// Fiche patient en mode mémo (spec memo-suivi, R1 et R2) : une bascule
// d'épingle par champ, aucune édition, la fiche du patient n'est jamais modifiée.
import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kapsuivi/core/database/app_database.dart';
import 'package:kapsuivi/features/patients/presentation/screens/patient_detail_screen.dart';
import 'package:kapsuivi/features/traitements/data/repositories/memo_repository.dart';

void main() {
  late AppDatabase db;
  final t0 = DateTime(2026, 3, 1);

  setUp(() async {
    db = AppDatabase(NativeDatabase.memory());
    await db.into(db.patients).insert(PatientsCompanion.insert(
          uuid: 'p1',
          nom: 'DUPONT',
          prenom: 'Jean',
          dateNaissance: DateTime(1980, 6, 15),
          dateCreation: t0,
          dateMiseAJour: t0,
          loisirs: const Value('Tennis'),
        ));
    await db.into(db.traitements).insert(TraitementsCompanion.insert(
          uuid: 't1',
          patientUuid: 'p1',
          titre: 'Lombalgie',
          dateDebut: t0,
          dateCreation: t0,
          dateMiseAJour: t0,
        ));
  });
  tearDown(() => db.close());

  Future<void> attendre(WidgetTester tester) async {
    await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 250)));
    await tester.pump();
  }

  Future<void> monter(WidgetTester tester, {String? memoTraitementUuid}) async {
    tester.view.physicalSize = const Size(1200, 1400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final patient =
        (await tester.runAsync(() => db.select(db.patients).getSingle()))!;
    await tester.pumpWidget(
      ProviderScope(
        overrides: [appDatabaseProvider.overrideWithValue(db)],
        child: MaterialApp(
          home: Scaffold(
            body: FichePatientVue(
                patient: patient, memoTraitementUuid: memoTraitementUuid),
          ),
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
    await tester.pump(const Duration(seconds: 1));
    await tester.pumpAndSettle();
  }

  Finder epingle(String libelle) => find.byKey(ValueKey('memo-$libelle'));

  testWidgets('fiche ordinaire : un crayon par bloc, aucune épingle',
      (tester) async {
    await monter(tester);
    expect(find.byTooltip('Modifier'), findsNWidgets(3));
    expect(find.byIcon(Icons.push_pin_outlined), findsNothing);
    await demonter(tester);
  });

  testWidgets('mode mémo : plus d\'édition, une épingle par champ',
      (tester) async {
    await monter(tester, memoTraitementUuid: 't1');
    expect(find.byTooltip('Modifier'), findsNothing);
    // Les 13 champs éligibles, renseignés ou non (Santé et Mode de vie
    // affichent toutes leurs lignes en mode mémo).
    expect(find.byIcon(Icons.push_pin_outlined), findsNWidgets(13));
    expect(find.textContaining('Épinglez'), findsOneWidget);
    await demonter(tester);
  });

  testWidgets('épingler et désépingler : écrit le mémo, jamais le patient',
      (tester) async {
    await monter(tester, memoTraitementUuid: 't1');
    final avant =
        (await tester.runAsync(() => db.select(db.patients).getSingle()))!;

    await tester.tap(epingle('Loisirs'));
    await attendre(tester);
    await tester.pumpAndSettle();
    var actifs = (await tester.runAsync(() =>
        MemoRepository(db).watchChampsPatientMemo('t1').first))!;
    expect(actifs, {'loisirs'});
    // Épinglé : icône pleine.
    expect(find.byIcon(Icons.push_pin), findsOneWidget);

    await tester.tap(epingle('Loisirs'));
    await attendre(tester);
    await tester.pumpAndSettle();
    actifs = (await tester.runAsync(() =>
        MemoRepository(db).watchChampsPatientMemo('t1').first))!;
    expect(actifs, isEmpty);
    expect(find.byIcon(Icons.push_pin), findsNothing);

    // Le champ est resté tel quel dans la fiche.
    expect(find.text('Tennis'), findsOneWidget);
    final apres =
        (await tester.runAsync(() => db.select(db.patients).getSingle()))!;
    expect(apres, avant);
    await demonter(tester);
  });

  testWidgets('les épingles d\'un autre traitement ne s\'y retrouvent pas',
      (tester) async {
    await db.into(db.traitements).insert(TraitementsCompanion.insert(
          uuid: 't2',
          patientUuid: 'p1',
          titre: 'Autre',
          dateDebut: t0,
          dateCreation: t0,
          dateMiseAJour: t0,
        ));
    await MemoRepository(db).basculerChampPatientMemo('t2', 'nom', true);
    await monter(tester, memoTraitementUuid: 't1');
    expect(find.byIcon(Icons.push_pin), findsNothing);
    await demonter(tester);
  });
}
