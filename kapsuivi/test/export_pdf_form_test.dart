// Formulaire d'export PDF (tâche #9, R10.2, R10.7) : accès depuis le menu du
// bilan, texte libre et avertissement d'en-tête praticien incomplet.
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kapsuivi/core/database/app_database.dart';
import 'package:kapsuivi/features/bilan/data/export/bilan_pdf_service.dart';
import 'package:kapsuivi/features/bilan/data/export/enregistreur_pdf.dart';
import 'package:kapsuivi/features/bilan/data/models/template_definition.dart';
import 'package:kapsuivi/features/bilan/data/repositories/bilan_repository.dart';
import 'package:kapsuivi/features/bilan/data/repositories/template_repository.dart';
import 'package:kapsuivi/features/bilan/presentation/screens/bilan_detail_screen.dart';
import 'package:kapsuivi/features/bilan/presentation/widgets/densite_options.dart';
import 'package:kapsuivi/features/settings/data/repositories/praticien_repository.dart';

void main() {
  late AppDatabase db;
  late String bilan;

  setUp(() async {
    db = AppDatabase(NativeDatabase.memory());
    final repo = BilanRepository(db);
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
      definition: const TemplateDefinition(sections: [
        SectionModele(uuid: 's1', titre: 'S', elements: [
          ChampModele(uuid: 'c1', type: TypeChamp.texteCourt, libelle: 'Note'),
        ]),
      ]),
    );
    bilan =
        await repo.creerDepuisModele(traitementUuid: 't1', templateUuid: tpl);
  });

  tearDown(() => db.close());

  Future<void> attendre(WidgetTester tester) async {
    await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 300)));
    await tester.pump();
  }

  Future<void> demonter(WidgetTester tester) async {
    await tester.pumpWidget(const SizedBox());
    await attendre(tester);
    await tester.pumpAndSettle();
  }

  testWidgets('menu → formulaire, avertissement sans praticien, annulation',
      (tester) async {
    tester.view.physicalSize = const Size(1000, 1000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          appDatabaseProvider.overrideWithValue(db),
          // Aucun praticien renseigné.
          praticienProvider.overrideWith((ref) => Stream.value(null)),
        ],
        child: MaterialApp(
          home: BilanDetailScreen(
              patientId: '1', traitementId: '1', bilanUuid: bilan),
        ),
      ),
    );
    await tester.pump();
    await attendre(tester);
    await tester.pumpAndSettle();

    await tester.tap(find.descendant(
        of: find.byType(AppBar),
        matching: find.byType(PopupMenuButton<String>)));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Exporter en PDF'));
    await tester.pumpAndSettle();

    expect(find.text('Texte libre (facultatif)'), findsOneWidget);
    expect(find.textContaining('L\'en-tête sera incomplet'), findsOneWidget);
    expect(find.text('Générer et enregistrer'), findsOneWidget);

    // Case « détail des scores en annexe » : décochée par défaut, cochable.
    const libelleAnnexes = 'Exporter le détail des scores en annexe';
    expect(find.text(libelleAnnexes), findsOneWidget);
    final caseAnnexes = find.widgetWithText(LigneCase, libelleAnnexes);
    expect(tester.widget<LigneCase>(caseAnnexes).coche, isFalse);
    await tester.tap(find.text(libelleAnnexes));
    await tester.pump();
    expect(tester.widget<LigneCase>(caseAnnexes).coche, isTrue);

    // Case « champs non remplis » : décochée par défaut.
    const libelleVides = 'Exporter les champs non remplis';
    expect(tester.widget<LigneCase>(find.widgetWithText(LigneCase, libelleVides))
        .coche, isFalse);

    await tester.tap(find.byTooltip('Fermer'));
    await tester.pumpAndSettle();
    expect(find.text('Texte libre (facultatif)'), findsNothing);

    // La case « annexes » cochée a été mémorisée dans le traitement.
    await attendre(tester);
    final t = await tester.runAsync(() => db.select(db.traitements).getSingle());
    expect(t!.exportPdfAnnexesScores, isTrue);

    await demonter(tester);
  });

  Future<void> monterEtOuvrirFormulaire(
      WidgetTester tester, _EnregistreurFaux faux) async {
    tester.view.physicalSize = const Size(1000, 1000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          appDatabaseProvider.overrideWithValue(db),
          praticienProvider.overrideWith((ref) => Stream.value(null)),
          enregistreurPdfProvider.overrideWithValue(faux),
        ],
        child: MaterialApp(
          home: BilanDetailScreen(
              patientId: '1', traitementId: '1', bilanUuid: bilan),
        ),
      ),
    );
    await tester.pump();
    await attendre(tester);
    await tester.pumpAndSettle();
    await tester.tap(find.descendant(
        of: find.byType(AppBar),
        matching: find.byType(PopupMenuButton<String>)));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Exporter en PDF'));
    await tester.pumpAndSettle();
  }

  testWidgets('Générer : le PDF est confié au sélecteur de fichier',
      (tester) async {
    final faux = _EnregistreurFaux('/tmp/Bilan.pdf');
    await monterEtOuvrirFormulaire(tester, faux);

    await tester.tap(find.text('Générer et enregistrer'));
    await tester.pump();
    await attendre(tester);
    await attendre(tester);
    await tester.pumpAndSettle();

    expect(faux.recu, isNotNull);
    expect(String.fromCharCodes(faux.recu!.octets.take(5)), '%PDF-');
    expect(faux.recu!.nomFichier, startsWith('DUPONT_Jean_'));
    expect(find.text('Texte libre (facultatif)'), findsNothing); // fermé
    expect(find.textContaining('PDF enregistré : /tmp/Bilan.pdf'),
        findsOneWidget);

    await demonter(tester);
  });

  testWidgets('sélecteur annulé : le formulaire reste ouvert, sans erreur',
      (tester) async {
    final faux = _EnregistreurFaux(null);
    await monterEtOuvrirFormulaire(tester, faux);

    await tester.tap(find.text('Générer et enregistrer'));
    await tester.pump();
    await attendre(tester);
    await attendre(tester);
    await tester.pumpAndSettle();

    expect(faux.recu, isNotNull);
    expect(find.text('Texte libre (facultatif)'), findsOneWidget);
    expect(find.textContaining('Impossible'), findsNothing);
    expect(find.text('Générer et enregistrer'), findsOneWidget);

    await demonter(tester);
  });
}

/// Remplace le sélecteur de fichier natif : retourne [chemin] (null = annulé).
class _EnregistreurFaux extends EnregistreurPdf {
  _EnregistreurFaux(this.chemin);

  final String? chemin;
  PdfGenere? recu;

  @override
  Future<String?> enregistrer(PdfGenere pdf) async {
    recu = pdf;
    return chemin;
  }
}
