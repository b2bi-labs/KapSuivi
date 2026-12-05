// Éditeur de modèle : lier un texte fixe en cliquant directement sur sa cible.
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kapsuivi/core/database/app_database.dart';
import 'package:kapsuivi/features/bilan/data/models/template_definition.dart';
import 'package:kapsuivi/features/bilan/data/repositories/template_repository.dart';
import 'package:kapsuivi/features/bilan/presentation/screens/template_detail_screen.dart';

void main() {
  late AppDatabase db;
  late TemplateRepository repo;
  SemanticsHandle? semantique;

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
    repo = TemplateRepository(db);
  });

  tearDown(() => db.close());

  Future<String> monter(WidgetTester tester) async {
    // Arbre de sémantique actif (accessibilité) : les erreurs de nœuds
    // dupliqués ou déplacés y apparaissent.
    semantique = tester.ensureSemantics();
    tester.view.physicalSize = const Size(1500, 1000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final uuid = (await tester.runAsync(() async {
      final id = await repo.creer('Modèle');
      await repo.enregistrer(
        id,
        nom: 'Modèle',
        definition: TemplateDefinition(sections: [
          SectionModele(uuid: 's1', titre: 'Première', elements: [
            const ChampModele(
                uuid: 'c1', type: TypeChamp.texteCourt, libelle: 'Alpha'),
            const TexteModele(uuid: 't1', contenu: 'Consigne liée'),
            BlocModele(uuid: 'b1', titre: 'BlocB', elements: [
              const ChampModele(
                  uuid: 'c2', type: TypeChamp.texteCourt, libelle: 'Beta'),
            ]),
          ]),
          SectionModele(uuid: 's2', titre: 'Seconde', elements: [
            const ChampModele(
                uuid: 'c3', type: TypeChamp.texteCourt, libelle: 'Gamma'),
          ]),
        ]),
      );
      return id;
    }))!;
    await tester.pumpWidget(
      ProviderScope(
        overrides: [appDatabaseProvider.overrideWithValue(db)],
        child: MaterialApp(home: TemplateDetailScreen(templateUuid: uuid)),
      ),
    );
    await tester.pumpAndSettle();
    return uuid;
  }

  /// Ouvre « Modifier » sur le texte, puis lance « Lier au champ ».
  Future<void> lancerLiaison(WidgetTester tester) async {
    await tester.tap(find.text('Consigne liée'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Modifier'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Lier au champ'));
    await tester.pumpAndSettle();
  }

  Future<void> demonter(WidgetTester tester) async {
    await tester.pumpWidget(const SizedBox());
    await tester.pumpAndSettle();
    semantique?.dispose();
    semantique = null;
  }

  const consigne = 'Cliquez sur le champ, le bloc ou le tableau à lier';

  testWidgets('cliquer sur un champ le lie au texte, puis sauvegarde',
      (tester) async {
    final uuid = await monter(tester);
    await lancerLiaison(tester);

    // Le formulaire est fermé, le bandeau explique quoi faire.
    expect(find.text('Modifier le texte'), findsNothing);
    expect(find.textContaining(consigne), findsOneWidget);

    // Un clic sur le texte lui-même (non liable) ne fait rien.
    await tester.tap(find.text('Consigne liée'));
    await tester.pumpAndSettle();
    expect(find.textContaining(consigne), findsOneWidget);

    // Clic sur le champ « Alpha ».
    await tester.tap(find.text('Alpha'));
    await tester.pumpAndSettle();
    expect(find.textContaining(consigne), findsNothing);
    expect(find.textContaining('Texte lié au champ Texte court - Alpha'),
        findsOneWidget);

    // Le formulaire affiche le lien et permet de le supprimer.
    await tester.tap(find.byTooltip('Modifier'));
    await tester.pumpAndSettle();
    expect(find.text('Lié au champ Texte court - Alpha'), findsOneWidget);
    expect(find.text('Supprimer le lien'), findsOneWidget);
    await tester.tap(find.byTooltip('Fermer'));
    await tester.pumpAndSettle();

    await tester.tap(find.widgetWithText(FilledButton, 'Sauvegarder'));
    await tester.pumpAndSettle();
    if (find.text('Sauvegarder quand même').evaluate().isNotEmpty) {
      await tester.tap(find.text('Sauvegarder quand même'));
      await tester.pumpAndSettle();
    }
    final t = await tester.runAsync(() => repo.watchByUuid(uuid).first);
    final def = TemplateDefinition.decode(t!.structure);
    expect((def.trouver('t1') as TexteModele).lieA, 'c1');
    await demonter(tester);
  });

  testWidgets('un champ dans un bloc est liable, puis le bloc lui-même',
      (tester) async {
    await monter(tester);
    await lancerLiaison(tester);
    await tester.tap(find.text('Beta'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Texte lié au champ Texte court - Beta'),
        findsOneWidget);

    // Refaire le lien vers le bloc : supprimer l'ancien, puis cliquer le bloc.
    await tester.tap(find.byTooltip('Modifier'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Supprimer le lien'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Lier au champ'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('BlocB'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Texte lié au champ Bloc titré - BlocB'),
        findsOneWidget);
    await demonter(tester);
  });

  testWidgets('Annuler et Échap quittent le mode sans lier', (tester) async {
    await monter(tester);
    await lancerLiaison(tester);
    await tester.tap(find.text('Annuler'));
    await tester.pumpAndSettle();
    expect(find.textContaining(consigne), findsNothing);

    await lancerLiaison(tester);
    expect(find.textContaining(consigne), findsOneWidget);
    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await tester.pumpAndSettle();
    expect(find.textContaining(consigne), findsNothing);

    // Rien n'est lié : le formulaire propose toujours « Lier au champ ».
    await tester.tap(find.text('Consigne liée'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Modifier'));
    await tester.pumpAndSettle();
    expect(find.text('Lier au champ'), findsOneWidget);
    await demonter(tester);
  });

  testWidgets('lier deux fois de suite, sans erreur de sémantique',
      (tester) async {
    await monter(tester);
    await lancerLiaison(tester);
    await tester.tap(find.text('Alpha'));
    await tester.pumpAndSettle();

    // Deuxième liaison : supprimer le lien puis recommencer vers un autre champ.
    await tester.tap(find.byTooltip('Modifier'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Supprimer le lien'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Lier au champ'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Beta'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Texte lié au champ Texte court - Beta'),
        findsOneWidget);

    // Entrées et sorties répétées du mode : le contenu de la section n'est
    // jamais reconstruit (même instance d'élément), seul le bandeau change.
    final carte = tester.element(find.text('Alpha'));
    for (var i = 0; i < 3; i++) {
      await tester.tap(find.byTooltip('Modifier'));
      await tester.pumpAndSettle();
      if (find.text('Supprimer le lien').evaluate().isNotEmpty) {
        await tester.tap(find.text('Supprimer le lien'));
        await tester.pumpAndSettle();
      }
      await tester.tap(find.text('Lier au champ'));
      await tester.pumpAndSettle();
      expect(find.textContaining(consigne), findsOneWidget);
      expect(tester.element(find.text('Alpha')), same(carte));
      await tester.tap(find.text('Annuler'));
      await tester.pumpAndSettle();
      expect(find.textContaining(consigne), findsNothing);
      expect(tester.element(find.text('Alpha')), same(carte));
      // Le texte, délié, reprend le focus pour la boucle suivante.
      await tester.tap(find.text('Consigne liée'));
      await tester.pumpAndSettle();
    }
    expect(tester.takeException(), isNull);
    await demonter(tester);
  });

  testWidgets('changer de section annule le mode', (tester) async {
    await monter(tester);
    await lancerLiaison(tester);
    expect(find.textContaining(consigne), findsOneWidget);
    await tester.tap(find.text('Seconde').first);
    await tester.pumpAndSettle();
    expect(find.textContaining(consigne), findsNothing);
    await demonter(tester);
  });
}
