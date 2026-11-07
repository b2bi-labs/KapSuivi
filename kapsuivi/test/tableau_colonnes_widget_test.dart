// Largeur dynamique des colonnes d'un tableau dans l'éditeur de modèle
// (tâche 6.6f, R2.38, R2.42–R2.42f, design §9.6.2).
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kapsuivi/core/database/app_database.dart';
import 'package:kapsuivi/features/bilan/data/models/repartition_colonnes.dart';
import 'package:kapsuivi/features/bilan/data/models/template_definition.dart';
import 'package:kapsuivi/features/bilan/data/repositories/template_repository.dart';
import 'package:kapsuivi/features/bilan/presentation/screens/template_detail_screen.dart';
import 'package:kapsuivi/features/bilan/presentation/widgets/modele/mesure_colonnes_tableau.dart';
import 'package:kapsuivi/features/bilan/presentation/widgets/modele/tableau_form.dart';

void main() {
  late AppDatabase db;
  late TemplateRepository repo;

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
    repo = TemplateRepository(db);
  });

  tearDown(() => db.close());

  ChampModele champ(String uuid, TypeChamp type, [Map<String, Object?>? params]) =>
      ChampModele.nouveau(type, genererId: () => uuid, params: params);

  /// Uuids des éléments d'une colonne [c] : `c<c>l0`, `c<c>l1`.
  String cle(int ligne, int colonne) => 'c${colonne}l$ligne';

  /// Tableau « Mobilité » 2 × 3 : texte fixe / mesure / choix unique en
  /// ligne 0 ; texte fixe / texte court / liste déroulante en ligne 1.
  TableauModele tableau3() {
    var t = TableauModele.nouveau(
            genererId: () => 'tab', nbLignes: 2, nbColonnes: 3)
        .copyWith(titre: 'Mobilité');
    ElementModele texte(String uuid, String contenu) =>
        TexteModele(uuid: uuid, contenu: contenu);
    final choix = {
      'options': [
        {'libelle': 'Gauche'},
        {'libelle': 'Droite'},
      ],
    };
    t = t
        .avecCase(0, 0, texte(cle(0, 0), 'Flexion active'))
        .avecCase(0, 1, champ(cle(0, 1), TypeChamp.mesure, {'unite': '°'}))
        .avecCase(0, 2, champ(cle(0, 2), TypeChamp.choixUnique, choix))
        .avecCase(1, 0, texte(cle(1, 0), 'Extension'))
        .avecCase(1, 1, champ(cle(1, 1), TypeChamp.texteCourt))
        .avecCase(1, 2, champ(cle(1, 2), TypeChamp.listeDeroulante, choix));
    return t;
  }

  /// Écrit le modèle en base **avant** de monter l'éditeur (une écriture sous
  /// `runAsync` pendant qu'un flux Drift est écouté ne se termine jamais),
  /// puis ouvre l'éditeur à la taille [taille].
  Future<String> monter(WidgetTester tester, TableauModele t,
      {Size taille = const Size(1500, 1000)}) async {
    tester.view.physicalSize = taille;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final uuid = (await tester.runAsync(() async {
      final u = await repo.creer('Bilan genou');
      var def = TemplateDefinition.nouveau();
      def = def.insererEnDernier(t, def.sections.single.uuid);
      await repo.enregistrer(u, nom: 'Bilan genou', definition: def);
      return u;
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

  Future<void> demonter(WidgetTester tester) async {
    await tester.pumpWidget(const SizedBox());
    await tester.pumpAndSettle();
  }

  Finder carte(String uuid) => find.byKey(ValueKey(uuid));

  /// Bords gauches des colonnes (d'après les cases de la ligne 0) et bord
  /// droit du tableau : le tableau a le même remplissage de case partout, donc
  /// la largeur d'une colonne est l'écart entre deux bords successifs.
  List<double> bords(WidgetTester tester, int nbColonnes) {
    final gauche = tester.getTopLeft(find.byType(Table)).dx;
    final droite = gauche + tester.getSize(find.byType(Table)).width;
    final xs = [
      for (var c = 0; c < nbColonnes; c++)
        // La carte d'une case est décalée de 4 px dans sa cellule.
        tester.getTopLeft(carte(cle(0, c))).dx - 4,
    ];
    return [...xs, droite];
  }

  List<double> largeurs(List<double> b) =>
      [for (var i = 0; i < b.length - 1; i++) b[i + 1] - b[i]];

  /// Répartition attendue d'après la mesure du modèle et la largeur [l].
  RepartitionColonnes attendue(WidgetTester tester, TableauModele t, double l) {
    final ctx = tester.element(find.byType(Table));
    final mesures = MesureColonnes.mesurer(t,
        textTheme: Theme.of(ctx).textTheme,
        textScaler: MediaQuery.textScalerOf(ctx));
    return repartirColonnes(mesures, l);
  }

  /// Largeur offerte au tableau : carte − contour (2 × 1,5) − retrait (2 × 12).
  double largeurOfferte(WidgetTester tester) =>
      tester.getSize(carte('tab')).width - 3 - 24;

  void verifierRepartition(WidgetTester tester, TableauModele t) {
    final l = largeurOfferte(tester);
    final r = attendue(tester, t, l);
    final reel = largeurs(bords(tester, t.nbColonnes));
    for (var i = 0; i < reel.length; i++) {
      expect(reel[i], closeTo(r.largeurs[i], 0.6), reason: 'colonne $i');
    }
  }

  /// Boutons « + » du formulaire de tableau : [0] lignes, [1] colonnes (le rail
  /// de sections porte aussi un bouton « Ajouter », hors du formulaire).
  List<IconButton> plusDuFormulaire(WidgetTester tester) => tester
      .widgetList<IconButton>(find.descendant(
          of: find.byType(TableauForm),
          matching: find.widgetWithIcon(IconButton, Icons.add)))
      .toList();

  /// Largeurs configurées sur le Table (colonnes en largeur fixe).
  List<double> largeursConfigurees(WidgetTester tester) {
    final cols = tester.widget<Table>(find.byType(Table)).columnWidths!;
    return [
      for (var i = 0; i < cols.length; i++) (cols[i]! as FixedColumnWidth).value,
    ];
  }

  Finder defilement() => find.descendant(
      of: carte('tab'), matching: find.byType(SingleChildScrollView));

  testWidgets('régime 1 : le tableau occupe toute la largeur, sans défilement',
      (tester) async {
    final t = tableau3();
    await monter(tester, t);

    final l = largeurOfferte(tester);
    final mesures = MesureColonnes.mesurer(t,
        textTheme: Theme.of(tester.element(find.byType(Table))).textTheme,
        textScaler: TextScaler.noScaling);
    final sPref = mesures.fold<double>(0, (a, m) => a + m.pref);
    expect(sPref, lessThan(l), reason: 'le scénario doit être en régime 1');

    expect(defilement(), findsNothing);
    expect(tester.getSize(find.byType(Table)).width, closeTo(l, 0.6));
    verifierRepartition(tester, t);
    // Colonnes de contenus différents : largeurs différentes, pas égales.
    final w = largeurs(bords(tester, 3));
    expect(w.toSet().length, greaterThan(1));
    expect(tester.takeException(), isNull);
    await demonter(tester);
  });

  testWidgets('régime 2 : largeur contrainte, aucune colonne sous son minimum',
      (tester) async {
    final t = tableau3();
    await monter(tester, t, taille: const Size(640, 900));

    final l = largeurOfferte(tester);
    final mesures = MesureColonnes.mesurer(t,
        textTheme: Theme.of(tester.element(find.byType(Table))).textTheme,
        textScaler: TextScaler.noScaling);
    final sMin = mesures.fold<double>(0, (a, m) => a + m.min);
    final sPref = mesures.fold<double>(0, (a, m) => a + m.pref);
    expect(sMin, lessThanOrEqualTo(l));
    expect(l, lessThan(sPref), reason: 'le scénario doit être en régime 2');

    expect(defilement(), findsNothing);
    expect(tester.getSize(find.byType(Table)).width, closeTo(l, 0.6));
    verifierRepartition(tester, t);
    final w = largeurs(bords(tester, 3));
    for (var i = 0; i < w.length; i++) {
      expect(w[i], greaterThanOrEqualTo(mesures[i].min - 0.6));
    }
    expect(tester.takeException(), isNull);
    await demonter(tester);
  });

  testWidgets('régime 3 : sous Σmin, largeur Σmin et défilement local',
      (tester) async {
    final t = tableau3();
    await monter(tester, t, taille: const Size(420, 900));

    final mesures = MesureColonnes.mesurer(t,
        textTheme: Theme.of(tester.element(find.byType(Table))).textTheme,
        textScaler: TextScaler.noScaling);
    final sMin = mesures.fold<double>(0, (a, m) => a + m.min);
    expect(sMin, greaterThan(largeurOfferte(tester)),
        reason: 'le scénario doit être en régime 3');

    expect(defilement(), findsOneWidget);
    expect(find.descendant(of: carte('tab'), matching: find.byType(Scrollbar)),
        findsOneWidget);
    expect(tester.getSize(find.byType(Table)).width, closeTo(sMin, 0.6));
    final w = largeurs(bords(tester, 3));
    for (var i = 0; i < w.length; i++) {
      expect(w[i], closeTo(mesures[i].min, 0.6), reason: 'colonne $i');
    }

    // Le défilement est local : glisser le tableau le décale, sans erreur.
    final avant = tester.getTopLeft(carte(cle(0, 0))).dx;
    await tester.drag(defilement(), const Offset(-60, 0));
    await tester.pumpAndSettle();
    expect(tester.getTopLeft(carte(cle(0, 0))).dx, lessThan(avant));
    expect(tester.takeException(), isNull);
    await demonter(tester);
  });

  testWidgets(
      'le focus d\'une case ne change aucune largeur et son en-tête tient '
      'dans la colonne (R2.42d, R2.42e)', (tester) async {
    // Contenus courts : colonnes au plancher de 120 px, en-tête le plus serré.
    var t = TableauModele.nouveau(
            genererId: () => 'tab', nbLignes: 1, nbColonnes: 4)
        .copyWith(titre: 'Serré');
    for (var c = 0; c < 4; c++) {
      t = t.avecCase(
          0, c, TexteModele(uuid: cle(0, c), contenu: 'Texte'));
    }
    await monter(tester, t, taille: const Size(640, 900));

    final avant = bords(tester, 4);
    for (var c = 0; c < 4; c++) {
      await tester.tap(carte(cle(0, c)));
      await tester.pumpAndSettle();
      // En-tête d'actions affiché (poignée, Modifier, Dupliquer)…
      expect(find.byTooltip('Modifier'), findsOneWidget);
      expect(find.byTooltip('Dupliquer'), findsOneWidget);
      expect(find.byTooltip('Glisser pour déplacer'), findsOneWidget);
      // …sans élargir aucune colonne ni déborder.
      final apres = bords(tester, 4);
      for (var i = 0; i < apres.length; i++) {
        expect(apres[i], closeTo(avant[i], 0.01), reason: 'focus $c, bord $i');
      }
      expect(tester.takeException(), isNull, reason: 'focus sur la colonne $c');
    }
    await demonter(tester);
  });

  testWidgets('saisie et sélection sans effet sur les largeurs (R2.42d)',
      (tester) async {
    final t = tableau3();
    await monter(tester, t, taille: const Size(640, 900));
    final avant = bords(tester, 3);

    // Focus sur le champ texte court puis sur la mesure, puis clic dans le vide.
    await tester.tap(carte(cle(1, 1)));
    await tester.pumpAndSettle();
    await tester.tap(carte(cle(0, 1)));
    await tester.pumpAndSettle();

    final apres = bords(tester, 3);
    for (var i = 0; i < apres.length; i++) {
      expect(apres[i], closeTo(avant[i], 0.01));
    }
    await demonter(tester);
  });

  testWidgets('redimensionnement : répartition recalculée, défilement remis '
      'à zéro en quittant le régime (R2.42f)', (tester) async {
    final t = tableau3();
    await monter(tester, t, taille: const Size(1500, 1000));
    final largeLargeur = tester.getSize(find.byType(Table)).width;
    final origine = tester.getTopLeft(carte(cle(0, 0))).dx;
    verifierRepartition(tester, t);

    // Rétrécissement : régime 3, défilement présent.
    tester.view.physicalSize = const Size(420, 900);
    await tester.pumpAndSettle();
    expect(defilement(), findsOneWidget);
    expect(tester.getSize(find.byType(Table)).width, lessThan(largeLargeur));

    // Défilement conservé tant qu'on reste en régime 3.
    await tester.drag(defilement(), const Offset(-60, 0));
    await tester.pumpAndSettle();
    final decale = tester.getTopLeft(carte(cle(0, 0))).dx;
    tester.view.physicalSize = const Size(400, 900);
    await tester.pumpAndSettle();
    expect(defilement(), findsOneWidget);
    expect(tester.getTopLeft(carte(cle(0, 0))).dx, lessThanOrEqualTo(decale + 21));

    // Retour à une largeur confortable : plus de défilement, grille recalée.
    tester.view.physicalSize = const Size(1500, 1000);
    await tester.pumpAndSettle();
    expect(defilement(), findsNothing);
    expect(tester.getSize(find.byType(Table)).width, closeTo(largeLargeur, 0.6));
    expect(tester.getTopLeft(carte(cle(0, 0))).dx, closeTo(origine, 0.6));
    verifierRepartition(tester, t);

    // Nouveau passage en régime 3 : repart de la position zéro.
    tester.view.physicalSize = const Size(420, 900);
    await tester.pumpAndSettle();
    final gaucheTableau = tester.getTopLeft(find.byType(Table)).dx;
    expect(tester.getTopLeft(carte(cle(0, 0))).dx - 4, closeTo(gaucheTableau, 0.6));
    expect(tester.takeException(), isNull);
    await demonter(tester);
  });

  testWidgets('changement de définition : largeurs recalculées immédiatement '
      '(R2.42f)', (tester) async {
    // Colonne 0 : texte court fixe ; colonne 1 : vide. Contenus équivalents
    // au plancher, donc deux colonnes de même largeur.
    final t = TableauModele.nouveau(
            genererId: () => 'tab', nbLignes: 1, nbColonnes: 2)
        .copyWith(titre: 'Évolutif')
        .avecCase(0, 0, TexteModele(uuid: cle(0, 0), contenu: 'OK'));
    await monter(tester, t);
    final avant = largeursConfigurees(tester);
    expect(avant[0], closeTo(avant[1], 0.01));

    // Sélection de la case vide puis clic palette « Échelle » (R2.39).
    await tester.tap(find.byIcon(Icons.add_box_outlined));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(ListTile, 'Échelle'));
    await tester.pumpAndSettle();

    // L'échelle (≥ 180 px) élargit sa colonne, sans autre action.
    final apres = largeursConfigurees(tester);
    expect(apres[1], greaterThan(apres[0]));
    expect(apres[1], greaterThanOrEqualTo(MesureColonnes.echelle.min + 20 - 0.01));
    expect(tester.getSize(find.byType(Table)).width,
        closeTo(largeurOfferte(tester), 0.6));
    expect(tester.takeException(), isNull);
    await demonter(tester);
  });
  testWidgets(
      'tableau à 6 colonnes enregistré : intact à l\'ouverture du formulaire, '
      'réductible mais non extensible (R2.38)', (tester) async {
    var t = TableauModele.nouveau(
            genererId: () => 'tab', nbLignes: 1, nbColonnes: 6)
        .copyWith(titre: 'Hérité');
    t = t.avecCase(0, 5, TexteModele(uuid: 'dernier', contenu: 'Fin'));
    final uuid = await monter(tester, t);

    // Focus sur le tableau (clic sur son titre) puis Modifier.
    await tester.tap(find.text('Hérité'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Modifier'));
    await tester.pumpAndSettle();
    expect(find.text('Modifier le tableau'), findsOneWidget);

    // Le formulaire propose les 6 colonnes actuelles, sans en retirer.
    expect(find.text('6'), findsOneWidget);
    final plus = plusDuFormulaire(tester);
    // [0] lignes (1 < 20 : actif), [1] colonnes (6 ≥ 4 : inactif).
    expect(plus[0].onPressed, isNotNull);
    expect(plus[1].onPressed, isNull);

    // Enregistrer sans toucher aux dimensions : rien n'est perdu.
    await tester.tap(find.text('Enregistrer'));
    await tester.pumpAndSettle();
    expect(find.text('Modifier le tableau'), findsNothing);

    await tester.tap(find.widgetWithText(FilledButton, 'Sauvegarder'));
    await tester.pumpAndSettle();
    if (find.text('Sauvegarder quand même').evaluate().isNotEmpty) {
      await tester.tap(find.text('Sauvegarder quand même'));
      await tester.pumpAndSettle();
    }
    final enBase = TemplateDefinition.decode(
        (await tester.runAsync(() => repo.watchByUuid(uuid).first))!.structure);
    final sauve = enBase.sections.single.elements.single as TableauModele;
    expect(sauve.nbColonnes, 6);
    expect((sauve.cases[0][5]! as TexteModele).contenu, 'Fin');
    await demonter(tester);
  });

  testWidgets('un tableau neuf n\'offre pas plus de 4 colonnes (R2.38)',
      (tester) async {
    final t = TableauModele.nouveau(
            genererId: () => 'tab', nbLignes: 1, nbColonnes: 4)
        .copyWith(titre: 'Neuf');
    await monter(tester, t);

    await tester.tap(find.text('Neuf'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Modifier'));
    await tester.pumpAndSettle();
    final plus = plusDuFormulaire(tester);
    expect(plus[1].onPressed, isNull, reason: '4 colonnes : maximum atteint');
    expect(TableauModele.maxColonnes, 4);
    await demonter(tester);
  });
}
