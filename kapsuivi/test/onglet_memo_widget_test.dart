import 'dart:math';
// Onglet Mémo (spec memo-suivi) : structure, masquage des cartes, rappel patient
// avec anniversaire, bilan mémo, carte Suivi et carte Note (Valider / annuler).
import 'dart:typed_data';

import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kapsuivi/core/database/app_database.dart';
import 'package:kapsuivi/core/utils/media_service.dart';
import 'package:kapsuivi/features/traitements/data/repositories/memo_repository.dart';
import 'package:kapsuivi/features/traitements/presentation/memo/carte_bilan_memo.dart';
import 'package:kapsuivi/features/traitements/presentation/memo/carte_note.dart';
import 'package:kapsuivi/features/traitements/presentation/memo/carte_rappel_patient.dart';
import 'package:kapsuivi/features/traitements/presentation/memo/carte_suivi.dart';
import 'package:kapsuivi/features/traitements/presentation/memo/onglet_memo.dart';

class _MediaMemoire extends Fake implements MediaService {
  @override
  Future<Uint8List?> readRelative(String relativePath) async => null;
}

void main() {
  late AppDatabase db;
  late MemoRepository memo;
  final t0 = DateTime(2026, 3, 1);
  // Le patient est né le 15 juin 1980 ; « aujourd'hui » = 12 juin 2026.
  final jour = DateTime(2026, 6, 12);
  var ouvertures = 0;

  setUp(() async {
    ouvertures = 0;
    db = AppDatabase(NativeDatabase.memory());
    memo = MemoRepository(db);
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

  Future<Traitement> traitement() => (db.select(db.traitements)
        ..where((t) => t.uuid.equals('t1')))
      .getSingle();

  Future<void> monter(WidgetTester tester, {DateTime? aujourdhui}) async {
    tester.view.physicalSize = const Size(900, 1400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final t = (await tester.runAsync(traitement))!;
    final patientId = (await tester.runAsync(
            () => db.select(db.patients).getSingle()))!
        .id;
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          appDatabaseProvider.overrideWithValue(db),
          mediaServiceProvider.overrideWithValue(_MediaMemoire()),
        ],
        child: MaterialApp(
          home: Scaffold(
            body: OngletMemo(
              traitement: t,
              patientId: patientId,
              aujourdhui: aujourdhui ?? jour,
              onOuvrirSuivi: () => ouvertures++,
            ),
          ),
        ),
      ),
    );
    await tester.pump();
    await attendre(tester);
    await tester.pumpAndSettle();
  }

  /// Écrit en base **une opération à la fois**, avec les flux Drift de
  /// l'écran actifs : chaque écriture relance leurs requêtes dans la zone du
  /// test, qu'il faut laisser avancer avant l'écriture suivante (sinon deux
  /// écritures de suite se bloquent mutuellement).
  Future<void> ecrire(WidgetTester tester, Future<void> Function() action) async {
    await tester.runAsync(action);
    await attendre(tester);
    await tester.pump(const Duration(milliseconds: 50));
    await attendre(tester);
    await tester.pumpAndSettle();
  }

  Future<void> demonter(WidgetTester tester) async {
    await tester.pumpWidget(const SizedBox());
    await attendre(tester);
    // Laisse partir les minuteries de fermeture des flux Drift.
    await tester.pump(const Duration(seconds: 1));
    await tester.pumpAndSettle();
  }

  testWidgets('traitement vierge : seule la carte Note est affichée',
      (tester) async {
    // Anniversaire hors fenêtre : pas de carte Rappel.
    await monter(tester, aujourdhui: DateTime(2026, 1, 10));
    expect(find.byType(CarteNote), findsOneWidget);
    expect(find.byType(CarteRappelPatient), findsNothing);
    expect(find.byType(CarteBilanMemo), findsNothing);
    expect(find.byType(CarteSuivi), findsNothing);
    expect(find.text('Touchez pour ajouter une note sur ce traitement'),
        findsOneWidget);
    await demonter(tester);
  });

  testWidgets('anniversaire proche : carte Rappel avec le gâteau, seule',
      (tester) async {
    await monter(tester); // 12 juin → 15 juin : dans 3 jours
    expect(find.byType(CarteRappelPatient), findsOneWidget);
    expect(find.byIcon(Icons.cake_outlined), findsOneWidget);
    expect(find.text('Anniversaire dans 3 jours'), findsOneWidget);
    // Aucun champ marqué : pas de valeur de fiche.
    expect(find.text('DUPONT'), findsNothing);
    await demonter(tester);
  });

  testWidgets('champs marqués mémo : leurs valeurs, dans l\'ordre de la fiche',
      (tester) async {
    await monter(tester, aujourdhui: DateTime(2026, 1, 10));
    for (final c in ['loisirs', 'nom', 'dateNaissance', 'antecedents']) {
      await ecrire(tester, () => memo.basculerChampPatientMemo('t1', c, true));
    }

    expect(find.byType(CarteRappelPatient), findsOneWidget);
    expect(find.text('DUPONT'), findsOneWidget);
    expect(find.text('15/06/1980'), findsOneWidget);
    expect(find.text('Tennis'), findsOneWidget);
    // Marqué mais non renseigné : indiqué, la carte reste utile.
    expect(find.text('Non renseigné'), findsOneWidget);
    // Ordre de la fiche : nom, date de naissance, antécédents, loisirs.
    double y(String t) => tester.getTopLeft(find.text(t)).dy;
    expect(y('DUPONT'), lessThan(y('15/06/1980')));
    expect(y('15/06/1980'), lessThan(y('Tennis')));

    // Démarqué : la valeur disparaît, la carte se masque si plus rien.
    for (final c in ['loisirs', 'nom', 'dateNaissance', 'antecedents']) {
      await ecrire(tester, () => memo.basculerChampPatientMemo('t1', c, false));
    }
    expect(find.byType(CarteRappelPatient), findsNothing);
    await demonter(tester);
  });

  testWidgets('bilan mémo : dernière valeur, date et origine', (tester) async {
    await tester.runAsync(() async {
      await db.into(db.traitementChampsBilan).insert(
            TraitementChampsBilanCompanion.insert(
              uuid: 'c1',
              traitementUuid: 't1',
              ligneeUuid: 'l1',
              libelle: 'EVA',
              type: 'mesure',
              paramsRendu: const Value('{"unite":"mm"}'),
              memo: const Value(true),
              dateCreation: t0,
              dateMiseAJour: t0,
            ),
          );
      await db.into(db.bilans).insert(BilansCompanion.insert(
            uuid: 'b1',
            traitementUuid: 't1',
            titre: 'Bilan',
            date: DateTime(2026, 3, 10),
            agencementSnapshot: '{}',
            dateCreation: t0,
            dateMiseAJour: t0,
          ));
      await db.into(db.bilanValeurs).insert(BilanValeursCompanion.insert(
            uuid: 'v1',
            bilanUuid: 'b1',
            ligneeUuid: 'l1',
            typeValeur: 'num',
            valeurNum: const Value(4),
            dateCreation: t0,
            dateMiseAJour: t0,
          ));
    });
    await monter(tester, aujourdhui: DateTime(2026, 1, 10));
    expect(find.byType(CarteBilanMemo), findsOneWidget);
    expect(find.text('EVA'), findsOneWidget);
    expect(find.text('4 mm'), findsOneWidget);
    expect(find.text('Bilan du 10/03/2026'), findsOneWidget);
    await demonter(tester);
  });

  testWidgets('carte Suivi : notes du dernier jour, clic = onglet Suivi',
      (tester) async {
    await tester.runAsync(() async {
      Future<void> note(String uuid, DateTime d, String texte) =>
          db.into(db.suiviNotes).insert(SuiviNotesCompanion.insert(
                uuid: uuid,
                traitementUuid: 't1',
                dateNote: d,
                texte: Value(texte),
                dateCreation: t0,
                dateMiseAJour: t0,
              ));
      await note('a', DateTime(2026, 3, 1, 10), 'Séance du premier');
      await note('b', DateTime(2026, 3, 8, 9), 'Reprise du vélo');
      await note('c', DateTime(2026, 3, 8, 17), 'Douleur en fin de journée');
    });
    await monter(tester, aujourdhui: DateTime(2026, 1, 10));
    expect(find.byType(CarteSuivi), findsOneWidget);
    expect(find.text('Notes du 08/03/2026'), findsOneWidget);
    expect(find.text('Reprise du vélo'), findsOneWidget);
    expect(find.text('Douleur en fin de journée'), findsOneWidget);
    expect(find.text('Séance du premier'), findsNothing);

    await tester.tap(find.byType(CarteSuivi));
    expect(ouvertures, 1);
    await demonter(tester);
  });

  group('mise en page en colonnes', () {
    /// Les quatre cartes présentes : Rappel (un champ), Note, Bilan mémo, Suivi.
    Future<void> toutesLesCartes(WidgetTester tester) async {
      await tester.runAsync(() async {
        await memo.basculerChampPatientMemo('t1', 'loisirs', true);
        await db.into(db.traitementChampsBilan).insert(
              TraitementChampsBilanCompanion.insert(
                uuid: 'c1',
                traitementUuid: 't1',
                ligneeUuid: 'l1',
                libelle: 'EVA',
                type: 'mesure',
                memo: const Value(true),
                dateCreation: t0,
                dateMiseAJour: t0,
              ),
            );
        await db.into(db.bilans).insert(BilansCompanion.insert(
              uuid: 'b1',
              traitementUuid: 't1',
              titre: 'Bilan',
              date: DateTime(2026, 3, 10),
              agencementSnapshot: '{}',
              dateCreation: t0,
              dateMiseAJour: t0,
            ));
        await db.into(db.bilanValeurs).insert(BilanValeursCompanion.insert(
              uuid: 'v1',
              bilanUuid: 'b1',
              ligneeUuid: 'l1',
              typeValeur: 'num',
              valeurNum: const Value(4),
              dateCreation: t0,
              dateMiseAJour: t0,
            ));
        await db.into(db.suiviNotes).insert(SuiviNotesCompanion.insert(
              uuid: 'n1',
              traitementUuid: 't1',
              dateNote: DateTime(2026, 3, 8),
              texte: const Value('Reprise du vélo\nsans douleur\nbonne tenue'),
              dateCreation: t0,
              dateMiseAJour: t0,
            ));
      });
    }

    final cartes = [
      CarteRappelPatient,
      CarteNote,
      CarteBilanMemo,
      CarteSuivi,
    ];

    Rect rect(WidgetTester tester, Type t) => tester.getRect(find.byType(t));

    /// Nombre de colonnes, d'après l'étendue des cartes (la carte Bilan mémo
    /// peut couvrir plusieurs colonnes ; la Note n'en couvre qu'une).
    int colonnes(WidgetTester tester) {
      final unite = rect(tester, CarteNote).width;
      final gauche = cartes.map((t) => rect(tester, t).left).reduce(min);
      final droite = cartes.map((t) => rect(tester, t).right).reduce(max);
      return ((droite - gauche + 12) / (unite + 12)).round();
    }

    /// Aucun vide : dans une colonne, chaque carte est à 12 px de la précédente.
    void sansVide(WidgetTester tester) {
      // La carte Bilan mémo, sur 2 colonnes si la place le permet, est exclue
      // du regroupement par colonne ; on vérifie sa largeur et l'absence de
      // chevauchement.
      final nb = colonnes(tester);
      final bilan = rect(tester, CarteBilanMemo);
      final unite = rect(tester, CarteNote).width;
      expect(bilan.width, closeTo(nb >= 2 ? 2 * unite + 12 : unite, 0.5));
      for (var i = 0; i < cartes.length; i++) {
        for (var j = i + 1; j < cartes.length; j++) {
          expect(
              rect(tester, cartes[i]).overlaps(rect(tester, cartes[j])), isFalse,
              reason: '${cartes[i]} / ${cartes[j]}');
        }
      }
      // Chaque carte est à 12 px de la carte la plus proche située au-dessus
      // d'elle dans la même plage horizontale (sauf en première rangée).
      for (final t in cartes) {
        final r = rect(tester, t);
        final dessus = [
          for (final u in cartes)
            if (u != t &&
                rect(tester, u).bottom <= r.top + 0.5 &&
                rect(tester, u).left < r.right - 0.5 &&
                rect(tester, u).right > r.left + 0.5)
              r.top - rect(tester, u).bottom,
        ];
        if (dessus.isEmpty) continue;
        expect(dessus.reduce((m, d) => d < m ? d : m), closeTo(12, 0.5),
            reason: '$t');
      }
    }
    for (final (largeur, attendues) in [(500.0, 1), (900.0, 2), (1300.0, 3)]) {
      testWidgets('${largeur.toInt()} px : $attendues colonne(s), sans vide',
          (tester) async {
        await toutesLesCartes(tester);
        tester.view.physicalSize = Size(largeur, 1800);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.reset);
        final t = (await tester.runAsync(traitement))!;
        final patientId =
            (await tester.runAsync(() => db.select(db.patients).getSingle()))!
                .id;
        await tester.pumpWidget(
          ProviderScope(
            overrides: [
              appDatabaseProvider.overrideWithValue(db),
              mediaServiceProvider.overrideWithValue(_MediaMemoire()),
            ],
            child: MaterialApp(
              home: Scaffold(
                body: OngletMemo(
                  traitement: t,
                  patientId: patientId,
                  aujourdhui: DateTime(2026, 1, 10),
                  onOuvrirSuivi: () {},
                ),
              ),
            ),
          ),
        );
        await tester.pump();
        await attendre(tester);
        await tester.pumpAndSettle();

        for (final c in cartes) {
          expect(find.byType(c), findsOneWidget, reason: '$c');
        }
        expect(colonnes(tester), attendues);
        sansVide(tester);
        // Les cartes restent dans l'ordre de lecture : le Bilan mémo est en
        // première position (haut-gauche).
        expect(rect(tester, CarteBilanMemo).top,
            lessThanOrEqualTo(rect(tester, CarteNote).top + 0.5));
        // Colonnes équilibrées : la plus haute dépasse la plus basse de moins
        // qu'une carte entière (aucune colonne surchargée).
        if (attendues > 1) {
          final bas = <int, double>{};
          for (final t in cartes) {
            final r = rect(tester, t);
            final k = r.left.round();
            if (r.bottom > (bas[k] ?? 0)) bas[k] = r.bottom;
          }
          final plusPetiteCarte = cartes
              .map((t) => rect(tester, t).height)
              .reduce((a, b) => a < b ? a : b);
          final ecart = bas.values.reduce((a, b) => a > b ? a : b) -
              bas.values.reduce((a, b) => a < b ? a : b);
          expect(ecart, lessThan(plusPetiteCarte * 3),
              reason: 'écart entre colonnes : $ecart');
        }
        await demonter(tester);
      });
    }
  });

  group('carte Note', () {
    testWidgets('Valider enregistre la note', (tester) async {
      await monter(tester, aujourdhui: DateTime(2026, 1, 10));
      await tester.tap(find.byType(CarteNote));
      await tester.pumpAndSettle();
      expect(find.text('Note du traitement'), findsOneWidget);

      await tester.enterText(find.byType(TextField), 'Allergie au latex');
      await tester.tap(find.text('Valider'));
      await attendre(tester);
      await tester.pumpAndSettle();

      final t = (await tester.runAsync(traitement))!;
      expect(t.notesLibres, 'Allergie au latex');
      expect(find.text('Note du traitement'), findsNothing); // modal fermé
      await demonter(tester);
    });

    testWidgets('fermer sans valider annule la modification', (tester) async {
      await tester.runAsync(() =>
          (db.update(db.traitements)..where((t) => t.uuid.equals('t1')))
              .write(const TraitementsCompanion(notesLibres: Value('Avant'))));
      await monter(tester, aujourdhui: DateTime(2026, 1, 10));
      expect(find.text('Avant'), findsOneWidget);

      await tester.tap(find.byType(CarteNote));
      await tester.pumpAndSettle();
      // Le champ est prérempli.
      expect(find.widgetWithText(TextField, 'Avant'), findsOneWidget);
      await tester.enterText(find.byType(TextField), 'Après');
      await tester.tap(find.byTooltip('Fermer'));
      await tester.pumpAndSettle();

      final t = (await tester.runAsync(traitement))!;
      expect(t.notesLibres, 'Avant');
      await demonter(tester);
    });

    testWidgets('Valider une note vidée efface la note', (tester) async {
      await tester.runAsync(() =>
          (db.update(db.traitements)..where((t) => t.uuid.equals('t1')))
              .write(const TraitementsCompanion(notesLibres: Value('Avant'))));
      await monter(tester, aujourdhui: DateTime(2026, 1, 10));
      await tester.tap(find.byType(CarteNote));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField), '   ');
      await tester.tap(find.text('Valider'));
      await attendre(tester);
      await tester.pumpAndSettle();
      expect((await tester.runAsync(traitement))!.notesLibres, isNull);
      await demonter(tester);
    });
  });
}
