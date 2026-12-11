// Captures des champs : l'aspect de chaque élément d'un modèle de bilan et d'un
// score (une capture par forme) et sa fenêtre de réglages.
//
// Lancer depuis kapsuivi/ : flutter test tool/captures_guide/champs_test.dart
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kapsuivi/core/database/app_database.dart';
import 'package:kapsuivi/features/bilan/presentation/widgets/modele/element_card.dart';
import 'package:kapsuivi/features/bilan/presentation/widgets/score/question_card.dart';

import 'donnees_champs.dart';
import 'harnais.dart';

const String _dossier = '../docs/assets/champs';

void main() {
  late AppDatabase db;
  late Catalogue catalogue;

  setUpAll(() async {
    await preparerPlateforme();
    Directory(_dossier).createSync(recursive: true);
    db = nouvelleBase();
    catalogue = await creerCatalogue(db);
  });
  tearDownAll(() => db.close());

  /// Le panneau visible d'une fenêtre de saisie (le `Dialog` occupe tout l'écran).
  Finder panneau(Finder fenetre) =>
      find.descendant(of: fenetre, matching: find.byType(Material)).first;

  /// Amène l'élément vers le haut du tiers de l'écran : son en-tête d'actions,
  /// placé juste au-dessus, ne passe pas sous la barre du haut.
  Future<void> visible(WidgetTester tester, Finder f) async {
    await Scrollable.ensureVisible(tester.element(f),
        alignment: 0.3, duration: Duration.zero);
    await tester.pumpAndSettle();
  }

  // ── Modèle de bilan ─────────────────────────────────────────────────────
  Finder carte(String texte) => find
      .ancestor(of: find.text(texte), matching: find.byType(ElementCard))
      .first;

  Future<void> apercu(
      WidgetTester tester, AppCapture app, String fichier, String texte) async {
    final c = carte(texte);
    await visible(tester, c);
    await app.capturerRegion('champ-$fichier', tester.getRect(c).inflate(2),
        dossier: _dossier);
  }

  Future<void> reglages(
      WidgetTester tester, AppCapture app, String fichier, String texte) async {
    final c = carte(texte);
    await visible(tester, c);
    // On touche le libellé (ou le titre) : le centre d'un bloc, de colonnes ou d'un
    // tableau tomberait sur un champ intérieur.
    await app.toucher(find.descendant(of: c, matching: find.text(texte)));
    await app.toucher(find.byTooltip('Modifier'));
    final fenetre = find.byType(Dialog).last;
    await app.capturerRegion('modal-$fichier', tester.getRect(panneau(fenetre)).inflate(14),
        dossier: _dossier);
    await app.toucher(find.descendant(
        of: fenetre, matching: find.byIcon(Icons.close)));
  }

  testWidgets('modèle : mise en forme', (tester) async {
    final app = await monter(tester, db,
        chemin: '/base-bilan/modeles/${catalogue.modeleUuid}');
    const texte = 'Le patient est assis, les pieds au sol.';
    for (final (f, t) in [
      ('texte-fixe', texte),
      ('bloc-titre', 'Examen du rachis'),
      ('colonnes', 'Mobilité'),
      ('tableau', 'Amplitudes'),
    ]) {
      await apercu(tester, app, f, t);
      await reglages(tester, app, f, t);
    }
    await tester.pumpWidget(const SizedBox());
    await app.attendre();
  });

  testWidgets('modèle : champs de saisie', (tester) async {
    final app = await monter(tester, db,
        chemin: '/base-bilan/modeles/${catalogue.modeleUuid}');
    await app.toucher(find.text(sectionSaisie).hitTestable());
    // Chaque champ : aspect, et fenêtre de réglages pour un exemplaire par type.
    for (final (f, t, modal) in [
      ('texte-court', 'Profession', true),
      ('texte-long', 'Motif de consultation', true),
      ('mesure', 'Périmètre de marche', true),
      ('mesure-precision', 'Force musculaire', false),
      ('echelle', 'Douleur (EVA)', true),
      ('choix-unique', 'Latéralité', true),
      ('choix-unique-precision', 'Douleur nocturne', false),
      ('choix-unique-compact', 'Fumeur', false),
      ('choix-multiple', 'Antécédents', false),
      ('choix-multiple-compact', 'Symptômes', false),
      ('liste-deroulante', "Niveau d'activité", false),
    ]) {
      await apercu(tester, app, f, t);
      if (modal) await reglages(tester, app, f, t);
    }
    await tester.pumpWidget(const SizedBox());
    await app.attendre();
  });

  testWidgets('modèle : médias, body chart et score', (tester) async {
    final app = await monter(tester, db,
        chemin: '/base-bilan/modeles/${catalogue.modeleUuid}');
    await app.toucher(find.text(sectionMedias).hitTestable());
    for (final (f, t) in [
      ('photo', 'Photo de la posture'),
      ('video', 'Vidéo de la marche'),
      ('body-chart', 'Zone douloureuse'),
      ('score', 'Score TRMR antérieur'),
    ]) {
      await apercu(tester, app, f, t);
      await reglages(tester, app, f, t);
    }
    await tester.pumpWidget(const SizedBox());
    await app.attendre();
  });

  // ── Score ───────────────────────────────────────────────────────────────
  testWidgets('score : éléments du formulaire', (tester) async {
    final app = await monter(tester, db,
        chemin: '/base-bilan/scores/${catalogue.scoreUuid}');
    Finder q(String texte) => find
        .ancestor(of: find.text(texte), matching: find.byType(QuestionCard))
        .first;
    for (final (f, t) in [
      ('texte-titre', 'Interrogatoire'),
      ('question-mesure', 'Ouverture de bouche'),
      ('question-choix-multiple', 'Signes associés'),
      ('question-choix-unique', 'Gêne dans la vie quotidienne'),
      ('question-choix-unique-compact', 'Fatigue le soir'),
      ('texte', 'Ce score additionne les signes et la gêne déclarée.'),
      ('resultat', 'Total'),
    ]) {
      final c = q(t);
      await visible(tester, c);
      await app.capturerRegion('score-$f', tester.getRect(c).inflate(2),
          dossier: _dossier);
      if (f == 'question-choix-unique-compact') continue;
      await app.toucher(find.descendant(
          of: c, matching: find.byTooltip('Modifier')));
      final fenetre = find.byType(Dialog).last;
      await app.capturerRegion(
          'modal-score-$f', tester.getRect(panneau(fenetre)).inflate(14),
          dossier: _dossier);
      await app.toucher(find.descendant(
          of: fenetre, matching: find.byIcon(Icons.close)));
    }
    await tester.pumpWidget(const SizedBox());
    await app.attendre();
  });
}