// Écran de réalisation d'un bilan (tâche 7.2, design §10.12) : chargement,
// bandeau statut / date, renommage, navigation entre sections, enregistrement
// automatique et flush au retour.
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/intl.dart';
import 'package:kapsuivi/core/database/app_database.dart';
import 'package:kapsuivi/features/bilan/data/models/statut_bilan.dart';
import 'package:kapsuivi/features/bilan/data/models/template_definition.dart';
import 'package:kapsuivi/features/bilan/data/repositories/bilan_repository.dart';
import 'package:kapsuivi/features/bilan/data/repositories/template_repository.dart';
import 'package:kapsuivi/features/bilan/presentation/screens/bilan_detail_screen.dart';
import 'package:drift/drift.dart' show Value;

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
              uuid: 'c1', type: TypeChamp.mesure, libelle: 'EVA'),
          BlocModele(uuid: 'b1', titre: 'Mobilité', elements: [
            const ChampModele(
                uuid: 'c2', type: TypeChamp.texteCourt, libelle: 'Note'),
          ]),
        ]),
        const SectionModele(uuid: 's2', titre: 'Conclusion'),
      ]),
    );
    bilanUuid =
        await repo.creerDepuisModele(traitementUuid: 't1', templateUuid: tpl);
  });

  tearDown(() => db.close());

  /// Laisse les opérations de base (asynchrones réelles) se terminer.
  Future<void> attendre(WidgetTester tester) async {
    await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 250)));
    await tester.pump();
  }

  /// Écran poussé depuis une page d'accueil, pour tester le retour.
  Future<void> monter(WidgetTester tester, {String? uuid}) async {
    tester.view.physicalSize = const Size(900, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [appDatabaseProvider.overrideWithValue(db)],
        child: MaterialApp(
          home: Builder(
            builder: (context) => Scaffold(
              body: Center(
                child: ElevatedButton(
                  onPressed: () => Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => BilanDetailScreen(
                        patientId: '1',
                        traitementId: '1',
                        bilanUuid: uuid ?? bilanUuid,
                      ),
                    ),
                  ),
                  child: const Text('Ouvrir'),
                ),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('Ouvrir'));
    await tester.pump();
    await attendre(tester);
    await tester.pumpAndSettle();
  }

  /// Démonte l'écran (flush éventuel du contrôleur, minuteurs des flux Drift).
  Future<void> demonter(WidgetTester tester) async {
    await tester.pumpWidget(const SizedBox());
    await attendre(tester);
    await tester.pumpAndSettle();
  }

  Future<Bilan> bilanEnBase(WidgetTester tester) async =>
      (await tester.runAsync(() => (db.select(db.bilans)
            ..where((b) => b.uuid.equals(bilanUuid)))
          .getSingle()))!;

  testWidgets('affiche titre, contexte, statut, date et première section',
      (tester) async {
    await monter(tester);
    final aujourdhui = DateFormat('dd/MM/yyyy')
        .format(DateTime.now());
    expect(find.text('Épaule - Initial'), findsOneWidget);
    expect(find.text('Jean DUPONT · Lombalgie'), findsOneWidget);
    expect(find.text('À compléter'), findsOneWidget);
    expect(find.text(aujourdhui), findsOneWidget);
    expect(find.text('Enregistré'), findsOneWidget);
    // Première section : contenu sommaire (la saisie arrive en 7.3).
    expect(find.text('EVA'), findsOneWidget);
    expect(find.text('Mobilité'), findsOneWidget);
    expect(find.text('Note'), findsOneWidget);
    // Pas de Sauvegarder (enregistrement automatique, R7.12).
    expect(find.text('Sauvegarder'), findsNothing);
    await demonter(tester);
  });

  testWidgets('Tout replier / Tout développer sur la ligne du titre de section',
      (tester) async {
    await monter(tester); // écran 900 px : libellé complet

    // Le bouton est sur la même ligne que le titre de la section.
    // « Examen » apparaît aussi dans l'onglet de section : on prend le titre
    // de la page (le plus bas).
    final titres = tester.widgetList<Text>(find.text('Examen')).length;
    expect(titres, 2);
    final titre = find.text('Examen').last;
    final bouton = find.text('Tout replier');
    expect(bouton, findsOneWidget);
    expect(tester.getCenter(bouton).dy, closeTo(tester.getCenter(titre).dy, 12));
    expect(find.text('Note'), findsOneWidget); // bloc déplié

    await tester.tap(bouton);
    await tester.pumpAndSettle();
    expect(find.text('Note'), findsNothing); // bloc replié
    expect(find.text('Tout replier'), findsNothing);
    expect(find.text('Tout développer'), findsOneWidget);

    await tester.tap(find.text('Tout développer'));
    await tester.pumpAndSettle();
    expect(find.text('Note'), findsOneWidget);
    expect(find.text('Tout replier'), findsOneWidget);

    // Replier un bloc à la main puis « Tout replier » : tous le sont.
    await tester.tap(find.byTooltip('Replier'));
    await tester.pumpAndSettle();
    expect(find.text('Note'), findsNothing);
    expect(find.text('Tout développer'), findsOneWidget);

    await demonter(tester);
  });

  testWidgets('section sans bloc : pas de bouton Tout replier', (tester) async {
    await monter(tester);
    await tester.tap(find.textContaining('Conclusion').first);
    await tester.pumpAndSettle();
    expect(find.text('Tout replier'), findsNothing);
    expect(find.text('Tout développer'), findsNothing);
    await demonter(tester);
  });

  testWidgets('navigation : suivante / précédente et ordre des sections',
      (tester) async {
    await monter(tester);
    expect(find.byTooltip('Section suivante'), findsNWidgets(2));
    await tester.tap(find.byTooltip('Section suivante').first);
    await tester.pumpAndSettle();
    expect(find.text('Cette section est vide.'), findsOneWidget);
    expect(find.byTooltip('Section précédente'), findsNWidgets(2));
    expect(find.byTooltip('Section suivante'), findsNothing);
    await demonter(tester);
  });

  testWidgets('aucune action d\'ajout / import / suppression de section',
      (tester) async {
    await monter(tester);
    await tester.tap(find.byTooltip('Actions sur les sections'));
    await tester.pumpAndSettle();
    expect(find.text('Ajouter une section'), findsNothing);
    expect(find.text('Importer des sections'), findsNothing);
    expect(find.text('Réorganiser les sections'), findsOneWidget);
    await tester.tapAt(const Offset(5, 5));
    await tester.pumpAndSettle();
    await demonter(tester);
  });

  testWidgets('changer le statut s\'enregistre automatiquement',
      (tester) async {
    await monter(tester);
    await tester.tap(find.text('À compléter'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('À envoyer'));
    // L'indicateur anime un spinner pendant l'écriture : pas de
    // pumpAndSettle tant qu'elle est en cours.
    await tester.pump(const Duration(milliseconds: 400));
    expect(
        find.descendant(
            of: find.byType(AppBar), matching: find.text('À envoyer')),
        findsOneWidget);

    // Après le délai « discret », l'écriture part ; on attend sa fin.
    await tester.pump(const Duration(seconds: 1));
    await attendre(tester);
    await tester.pump();
    expect(StatutBilan.fromCode((await bilanEnBase(tester)).statut),
        StatutBilan.aEnvoyer);
    expect(find.text('Enregistré'), findsOneWidget);
    await demonter(tester);
  });

  testWidgets('renommer le bilan par le bouton dédié de l\'AppBar',
      (tester) async {
    await monter(tester);
    await tester.tap(find.byTooltip('Renommer le bilan'));
    await tester.pumpAndSettle();
    expect(find.text('Renommer le bilan'), findsOneWidget);
    await tester.enterText(find.byType(TextFormField), 'Bilan initial');
    await tester.tap(find.text('Enregistrer'));
    await tester.pump(const Duration(milliseconds: 400));
    expect(
        find.descendant(
            of: find.byType(AppBar), matching: find.text('Bilan initial')),
        findsOneWidget);

    await tester.pump(const Duration(seconds: 1));
    await attendre(tester);
    expect((await bilanEnBase(tester)).titre, 'Bilan initial');
    await demonter(tester);
  });

  testWidgets('le retour écrit d\'abord ce qui attend (flush)', (tester) async {
    await monter(tester);
    await tester.tap(find.text('À compléter'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('À jour'));
    await tester.pump(const Duration(milliseconds: 400));
    // Retour immédiat, avant le délai d'écriture.
    await tester.tap(find.byType(BackButton));
    await tester.pump();
    await attendre(tester);
    await tester.pump(const Duration(milliseconds: 500));
    await tester.pumpAndSettle();

    expect(find.text('Ouvrir'), findsOneWidget, reason: 'retour effectué');
    expect(StatutBilan.fromCode((await bilanEnBase(tester)).statut),
        StatutBilan.aJour);
    await demonter(tester);
  });

  testWidgets('la date s\'ouvre dans un sélecteur et annuler ne change rien',
      (tester) async {
    await monter(tester);
    final avant = DateFormat('dd/MM/yyyy').format(DateTime.now());
    await tester.tap(find.text(avant));
    await tester.pumpAndSettle();
    expect(find.byType(DatePickerDialog), findsOneWidget);
    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();
    expect(find.text(avant), findsOneWidget);
    await demonter(tester);
  });

  testWidgets('statut et date sont dans l\'AppBar, sans préfixe',
      (tester) async {
    await monter(tester);
    final barre = find.byType(AppBar);
    final date = DateFormat('dd/MM/yyyy').format(DateTime.now());
    expect(find.descendant(of: barre, matching: find.text('À compléter')),
        findsOneWidget);
    expect(find.descendant(of: barre, matching: find.text(date)),
        findsOneWidget);
    expect(find.textContaining('Statut :'), findsNothing);
    expect(find.textContaining('Date :'), findsNothing);
    await demonter(tester);
  });

  testWidgets('supprimer le bilan : confirmation puis suppression',
      (tester) async {
    await monter(tester);
    Future<void> ouvrirConfirmation() async {
      await tester.tap(find.descendant(
          of: find.byType(AppBar), matching: find.byType(PopupMenuButton<String>)));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Supprimer le bilan'));
      await tester.pump();
      await attendre(tester);
      await tester.pumpAndSettle();
      expect(find.text('Supprimer ce bilan ?'), findsOneWidget);
    }

    // Annuler : le bilan reste.
    await ouvrirConfirmation();
    await tester.tap(find.text('Annuler'));
    await tester.pumpAndSettle();
    expect(await tester.runAsync(() => db.select(db.bilans).get()),
        hasLength(1));

    await ouvrirConfirmation();
    await tester.tap(find.text('Supprimer'));
    await tester.pump();
    await attendre(tester);
    await tester.pump(const Duration(milliseconds: 500));
    await tester.pumpAndSettle();

    expect(await tester.runAsync(() => db.select(db.bilans).get()), isEmpty);
    expect(
        await tester.runAsync(() => db.select(db.traitementChampsBilan).get()),
        isEmpty,
        reason: 'les lignées devenues orphelines sont retirées');
    expect(find.text('Ouvrir'), findsOneWidget, reason: 'retour à l\'accueil');
    await demonter(tester);
  });

  testWidgets('bilan introuvable', (tester) async {
    await monter(tester, uuid: 'inconnu');
    expect(find.text('Bilan introuvable'), findsOneWidget);
    await demonter(tester);
  });

  testWidgets('agencement illisible : message, aucun plantage', (tester) async {
    await db.update(db.bilans).write(
        const BilansCompanion(agencementSnapshot: Value('{pas json')));
    await monter(tester);
    expect(find.text('Ce bilan ne peut pas être ouvert.'), findsOneWidget);
    await demonter(tester);
  });
}
