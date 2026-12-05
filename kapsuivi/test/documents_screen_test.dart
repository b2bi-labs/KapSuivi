// Écran Documents : liste, filtres, tri et requêtes favorites.
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kapsuivi/core/database/app_database.dart';
import 'package:kapsuivi/features/bilan/data/models/statut_bilan.dart';
import 'package:kapsuivi/features/documents/data/models/filtre_documents.dart';
import 'package:kapsuivi/features/documents/presentation/providers/filtre_documents_provider.dart';
import 'package:kapsuivi/features/documents/presentation/screens/documents_screen.dart';

int _s(DateTime d) => d.millisecondsSinceEpoch ~/ 1000;

late AppDatabase _db;
late ProviderContainer _conteneur;

Future<void> _semer() async {
  await _db.customStatement(
      'INSERT INTO patients (uuid, nom, prenom, date_naissance, '
      "date_creation, date_mise_a_jour) VALUES ('p1', 'DUPONT', 'Jean', 0, 0, 0)");
  await _db.customStatement(
      'INSERT INTO traitements (uuid, patient_uuid, titre, date_debut, '
      "date_creation, date_mise_a_jour) VALUES ('t1', 'p1', 'Lombalgie', 0, 0, 0)");
  for (final (uuid, titre, date, statut) in [
    ('b1', 'Bilan initial', DateTime(2026, 11, 1), 'a_completer'),
    ('b2', 'Bilan suivi', DateTime(2026, 12, 1), 'a_envoyer'),
  ]) {
    await _db.customStatement(
        'INSERT INTO bilans (uuid, traitement_uuid, titre, date, statut, '
        "agencement_snapshot, date_creation, date_mise_a_jour) VALUES "
        "('$uuid', 't1', '$titre', ${_s(date)}, '$statut', '{}', 0, 0)");
  }
}

Future<void> _monter(WidgetTester tester, {double largeur = 800}) async {
  tester.view.physicalSize = Size(largeur, 900);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);

  _db = AppDatabase(NativeDatabase.memory());
  addTearDown(_db.close);
  await _semer();

  _conteneur = ProviderContainer(
      overrides: [appDatabaseProvider.overrideWithValue(_db)]);
  addTearDown(_conteneur.dispose);

  await tester.pumpWidget(
    UncontrolledProviderScope(
      container: _conteneur,
      child: const MaterialApp(home: DocumentsScreen()),
    ),
  );
  await tester.pumpAndSettle();
}

Future<void> _demonter(WidgetTester tester) async {
  await tester.pumpWidget(const SizedBox());
  await tester.pumpAndSettle();
}

List<String> _titres(WidgetTester tester) {
  final tous = ['Bilan initial', 'Bilan suivi'];
  final vus = <(String, double)>[
    for (final t in tous)
      for (final e in find.text(t).evaluate())
        (t, tester.getTopLeft(find.byWidget(e.widget)).dy),
  ]..sort((a, b) => a.$2.compareTo(b.$2));
  return [for (final v in vus) v.$1];
}

void main() {
  testWidgets('liste : documents, compteur, sans AppBar sur écran large',
      (tester) async {
    await _monter(tester);

    expect(find.byType(AppBar), findsNothing);
    expect(find.text('2 documents'), findsOneWidget);
    expect(find.textContaining('DUPONT Jean', findRichText: true), findsNWidgets(2));
    expect(find.textContaining('Lombalgie', findRichText: true), findsNWidgets(2));
    // Date la plus récente en tête.
    expect(_titres(tester), ['Bilan suivi', 'Bilan initial']);

    await _demonter(tester);
  });

  testWidgets('écran étroit : AppBar « Documents »', (tester) async {
    await _monter(tester, largeur: 400);
    expect(find.byType(AppBar), findsOneWidget);
    expect(find.text('Documents'), findsOneWidget);
    await _demonter(tester);
  });

  testWidgets('bouton d\'inversion : l\'ordre s\'inverse', (tester) async {
    await _monter(tester);
    await tester.tap(find.byTooltip('Inverser l\'ordre'));
    await tester.pumpAndSettle();
    expect(_titres(tester), ['Bilan initial', 'Bilan suivi']);
    await _demonter(tester);
  });

  testWidgets('filtre par statut depuis le modal, puce retirable',
      (tester) async {
    await _monter(tester);

    await tester.tap(find.text('Filtres'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilterChip, 'À envoyer'));
    await tester.pumpAndSettle();

    // Le modal est ouvert au-dessus ; le filtre est déjà appliqué.
    expect(_conteneur.read(filtreDocumentsProvider).filtre.statuts, hasLength(1));
    await tester.tap(find.byIcon(Icons.close).first);
    await tester.pumpAndSettle();

    expect(find.text('1 document'), findsOneWidget);
    expect(find.text('Bilan suivi'), findsOneWidget);
    expect(find.text('Bilan initial'), findsNothing);
    expect(find.byType(InputChip), findsOneWidget);

    await tester.tap(find.byTooltip('Retirer ce critère'));
    await tester.pumpAndSettle();
    expect(find.text('2 documents'), findsOneWidget);

    await _demonter(tester);
  });

  testWidgets('aucun résultat : message et réinitialisation', (tester) async {
    await _monter(tester);
    await tester.enterText(find.byType(TextField), 'zzz');
    await tester.pump(const Duration(milliseconds: 300));
    await tester.pumpAndSettle();

    expect(find.text('Aucun document ne correspond aux filtres.'),
        findsOneWidget);
    await tester.tap(find.text('Réinitialiser les filtres'));
    await tester.pumpAndSettle();
    expect(find.text('2 documents'), findsOneWidget);
    expect(tester.widget<TextField>(find.byType(TextField)).controller!.text,
        isEmpty);

    await _demonter(tester);
  });

  testWidgets('requête favorite : enregistrer puis rappeler en deux clics',
      (tester) async {
    await _monter(tester);

    // Un filtre : statut « À envoyer ».
    _conteneur.read(filtreDocumentsProvider.notifier).modifier(
        (f) => f.copyWith(statuts: {StatutBilan.aEnvoyer}));
    await tester.pumpAndSettle();
    expect(find.text('1 document'), findsOneWidget);

    // Enregistrement.
    await tester.tap(find.text('Favoris'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Enregistrer le filtre actuel…'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextFormField), 'À envoyer');
    await tester.tap(find.text('Enregistrer'));
    await tester.pumpAndSettle();
    expect(find.text('Requête : À envoyer'), findsOneWidget);

    // Autre filtre, puis rappel : deux clics.
    _conteneur.read(filtreDocumentsProvider.notifier).reinitialiser();
    await tester.pumpAndSettle();
    expect(find.text('2 documents'), findsOneWidget);

    await tester.tap(find.text('Favoris')); // clic 1
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(MenuItemButton, 'À envoyer')); // clic 2
    await tester.pumpAndSettle();
    expect(find.text('1 document'), findsOneWidget);
    expect(find.text('Requête : À envoyer'), findsOneWidget);

    // Modification : mention « modifiée » et mise à jour proposée.
    _conteneur
        .read(filtreDocumentsProvider.notifier)
        .modifier((f) => f.copyWith(nom: 'suivi'));
    await tester.pumpAndSettle();
    expect(find.text('Requête : À envoyer (modifiée)'), findsOneWidget);

    await _demonter(tester);
  });

  testWidgets('écran très large : critères dans un panneau permanent',
      (tester) async {
    await _monter(tester, largeur: 1300);
    expect(find.text('Filtres'), findsNothing); // pas de bouton
    expect(find.text('Tags du document'), findsOneWidget);
    expect(find.text('État du traitement'), findsOneWidget);
    await _demonter(tester);
  });

  testWidgets('type fixé à « Bilan », sans effet sur la liste', (tester) async {
    await _monter(tester, largeur: 1300);
    expect(find.text('Type'), findsOneWidget);
    expect(find.widgetWithText(Chip, 'Bilan'), findsOneWidget);
    expect(find.text('2 documents'), findsOneWidget);
    expect(_conteneur.read(filtreDocumentsProvider).filtre.types, isEmpty);
    await _demonter(tester);
  });

  testWidgets('raccourcis de date : remplissent les champs, se désélectionnent',
      (tester) async {
    await _monter(tester, largeur: 1300);

    List<String> champs() => [
          for (final e in find
              .descendant(
                  of: find.byType(TextFormField),
                  matching: find.byType(EditableText))
              .evaluate())
            (e.widget as EditableText).controller.text,
        ];
    final il7 = DateTime.now().subtract(const Duration(days: 7));
    final attendu = '${il7.day.toString().padLeft(2, '0')}/'
        '${il7.month.toString().padLeft(2, '0')}/${il7.year}';

    await tester.tap(find.text('Plus de 7 jours'));
    await tester.pumpAndSettle();
    expect(champs(), ['', attendu]);
    // Les bilans de test (nov. et déc. 2026) ne sont pas tous « anciens » :
    // le filtre s'applique, la puce le résume.
    expect(find.widgetWithText(InputChip, 'Plus de 7 jours'), findsOneWidget);

    // Modifier la date transforme la période en bornes ordinaires.
    await tester.enterText(
        find.descendant(
            of: find.byType(TextFormField).first,
            matching: find.byType(EditableText)),
        '01/01/2026');
    await tester.pumpAndSettle();
    final p = _conteneur.read(filtreDocumentsProvider).filtre.periode!;
    expect(p.relatif, isNull);
    expect(p.debut, DateTime(2026, 1, 1));

    // Retoucher le raccourci actif le désélectionne et vide les champs.
    await tester.tap(find.descendant(
        of: find.byType(SegmentedButton<PeriodeRelative>),
        matching: find.text('Plus de 30 jours')));
    await tester.pumpAndSettle();
    await tester.tap(find.descendant(
        of: find.byType(SegmentedButton<PeriodeRelative>),
        matching: find.text('Plus de 30 jours')));
    await tester.pumpAndSettle();
    expect(champs(), ['', '']);
    expect(_conteneur.read(filtreDocumentsProvider).filtre.periode, isNull);

    await _demonter(tester);
  });
}
