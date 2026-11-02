// Librairie des modèles de bilan (tâche 6.2) : favoris en tête, bascule de
// l'étoile depuis la carte (écriture immédiate), recherche, duplication et
// suppression.
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kapsuivi/core/database/app_database.dart';
import 'package:kapsuivi/features/bilan/data/repositories/template_repository.dart';
import 'package:kapsuivi/features/bilan/presentation/widgets/templates_library_view.dart';

void main() {
  late AppDatabase db;
  late TemplateRepository repo;

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
    repo = TemplateRepository(db);
  });

  tearDown(() => db.close());

  Future<void> monter(WidgetTester tester) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [appDatabaseProvider.overrideWithValue(db)],
        child: const MaterialApp(home: TemplatesLibraryView()),
      ),
    );
    await tester.pumpAndSettle();
  }

  /// Démonte l'arbre pour fermer les flux Drift avant la fin du test.
  Future<void> demonter(WidgetTester tester) async {
    await tester.pumpWidget(const SizedBox());
    await tester.pumpAndSettle();
  }

  /// Titres des cartes, dans l'ordre d'affichage.
  List<String> titres(WidgetTester tester) => [
        for (final t in tester.widgetList<ListTile>(find.byType(ListTile)))
          if (t.title case Text(:final data?)) data,
      ];

  testWidgets('état vide', (tester) async {
    await monter(tester);
    expect(find.text('Aucun modèle de bilan'), findsOneWidget);
    // Pas de barre de recherche sur une liste vide.
    expect(find.byType(TextField), findsNothing);
    await demonter(tester);
  });

  testWidgets('favoris en tête, puis ordre alphabétique ; étoile sur la carte',
      (tester) async {
    await tester.runAsync(() async {
      await repo.creer('Cheville');
      await repo.creer('Achille');
      final dos = await repo.creer('Dos');
      await repo.definirFavori(dos, true);
    });
    await monter(tester);

    expect(titres(tester), ['Dos', 'Achille', 'Cheville']);
    expect(find.byIcon(Icons.star), findsOneWidget);
    expect(find.byIcon(Icons.star_border), findsNWidgets(2));

    // Bascule depuis la carte « Cheville » : écriture immédiate.
    await tester.tap(find.descendant(
      of: find.widgetWithText(ListTile, 'Cheville'),
      matching: find.byIcon(Icons.star_border),
    ));
    await tester.pumpAndSettle();

    expect(titres(tester), ['Cheville', 'Dos', 'Achille']);
    expect(find.byIcon(Icons.star), findsNWidgets(2));
    await demonter(tester);
  });

  testWidgets('recherche insensible aux accents, ordre conservé',
      (tester) async {
    await tester.runAsync(() async {
      await repo.creer('Bilan épaule');
      await repo.creer('Bilan genou');
      final e = await repo.creer('Épaule post-op');
      await repo.definirFavori(e, true);
    });
    await monter(tester);

    await tester.enterText(find.byType(TextField), 'epaule');
    await tester.pumpAndSettle();
    expect(titres(tester), ['Épaule post-op', 'Bilan épaule']);

    await tester.enterText(find.byType(TextField), 'hanche');
    await tester.pumpAndSettle();
    expect(find.text('Aucun résultat pour « hanche »'), findsOneWidget);
    await demonter(tester);
  });

  testWidgets('duplication puis suppression depuis le menu de la carte',
      (tester) async {
    await tester.runAsync(() => repo.creer('Bilan lombaire'));
    await monter(tester);

    await tester.tap(find.byTooltip('Actions'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Dupliquer'));
    await tester.pumpAndSettle();
    expect(titres(tester), ['Bilan lombaire', 'Bilan lombaire (copie)']);

    await tester.tap(find.byTooltip('Actions').last);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Supprimer'));
    await tester.pumpAndSettle();
    expect(find.text('Supprimer ce modèle ?'), findsOneWidget);
    await tester.tap(find.widgetWithText(FilledButton, 'Supprimer'));
    await tester.pumpAndSettle();

    expect(titres(tester), ['Bilan lombaire']);
    await demonter(tester);
  });
}
