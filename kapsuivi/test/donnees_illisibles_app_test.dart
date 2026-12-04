// Écran « Données illisibles » : bouton de réinitialisation (Windows), avec
// avertissement et confirmation explicite.
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kapsuivi/core/utils/reinitialisation_donnees.dart';
import 'package:kapsuivi/features/auth/presentation/screens/donnees_illisibles_app.dart';

void main() {
  late int appels;
  late int sorties;

  Widget ecran({
    bool? peut = true,
    String? dossier = r'C:\Users\x\AppData\Roaming\kapsuivi',
    ResultatReinitialisation? resultat,
    bool baseIllisible = false,
  }) {
    return DonneesIllisiblesApp(
      baseIllisible: baseIllisible,
      detail: 'file is not a database',
      dossierDonnees: dossier,
      peutReinitialiser: peut,
      reinitialiser: () async {
        appels++;
        return resultat ??
            const ResultatReinitialisation(supprimes: ['media'], echecs: []);
      },
      quitter: () => sorties++,
    );
  }

  setUp(() {
    appels = 0;
    sorties = 0;
  });

  testWidgets('sans réinitialisation (autre plateforme) : aucun bouton',
      (tester) async {
    await tester.pumpWidget(ecran(peut: false));
    expect(find.text('Données illisibles'), findsOneWidget);
    expect(find.byKey(const Key('reinitialiser')), findsNothing);
    expect(find.textContaining('Désinstallez KapSuivi'), findsOneWidget);
  });

  test('plateformes où la réinitialisation est proposée : Windows et Android', () {
    expect(DonneesIllisiblesApp.reinitialisationDisponible(TargetPlatform.windows),
        isTrue);
    expect(DonneesIllisiblesApp.reinitialisationDisponible(TargetPlatform.android),
        isTrue);
    for (final autre in [
      TargetPlatform.iOS,
      TargetPlatform.macOS,
      TargetPlatform.linux,
      TargetPlatform.fuchsia,
    ]) {
      expect(DonneesIllisiblesApp.reinitialisationDisponible(autre), isFalse,
          reason: '$autre');
    }
  });

  testWidgets('Android : bouton proposé par défaut, sans afficher le chemin',
      (tester) async {
    debugDefaultTargetPlatformOverride = TargetPlatform.android;
    try {
      await tester.pumpWidget(ecran(peut: null));
      expect(find.byKey(const Key('reinitialiser')), findsOneWidget);
      expect(find.textContaining('Dossier de données'), findsNothing);
      expect(find.textContaining('Désinstallez'), findsNothing);
      expect(find.textContaining('cet appareil'), findsWidgets);
    } finally {
      debugDefaultTargetPlatformOverride = null;
    }
  });

  testWidgets('Windows : bouton proposé par défaut, avec le dossier de données',
      (tester) async {
    debugDefaultTargetPlatformOverride = TargetPlatform.windows;
    try {
      await tester.pumpWidget(ecran(peut: null));
      tester.view.physicalSize = const Size(900, 1400);
      addTearDown(tester.view.reset);
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('reinitialiser')), findsOneWidget);
      expect(find.textContaining('Dossier de données'), findsOneWidget);
    } finally {
      debugDefaultTargetPlatformOverride = null;
    }
  });

  testWidgets('iOS : pas de bouton, procédure de réinstallation',
      (tester) async {
    debugDefaultTargetPlatformOverride = TargetPlatform.iOS;
    try {
      await tester.pumpWidget(ecran(peut: null));
      expect(find.byKey(const Key('reinitialiser')), findsNothing);
      expect(find.textContaining('Désinstallez KapSuivi'), findsOneWidget);
    } finally {
      debugDefaultTargetPlatformOverride = null;
    }
  });

  testWidgets('dossier inconnu : aucun bouton', (tester) async {
    await tester.pumpWidget(ecran(dossier: null));
    expect(find.byKey(const Key('reinitialiser')), findsNothing);
  });

  testWidgets('base endommagée : titre, détail et bouton', (tester) async {
    await tester.pumpWidget(ecran(baseIllisible: true));
    expect(find.text('Base endommagée'), findsOneWidget);
    expect(find.text('file is not a database'), findsOneWidget);
    expect(find.byKey(const Key('reinitialiser')), findsOneWidget);
  });

  testWidgets('avertissement, Annuler : rien n\'est supprimé', (tester) async {
    await tester.pumpWidget(ecran());
    tester.view.physicalSize = const Size(900, 1400);
    addTearDown(tester.view.reset);
    await tester.pumpAndSettle();

    await tester.ensureVisible(find.byKey(const Key('reinitialiser')));
    await tester.tap(find.byKey(const Key('reinitialiser')));
    await tester.pumpAndSettle();

    expect(find.text('Tout supprimer ?'), findsOneWidget);
    // Le texte de l'avertissement (une seule fois à l'écran, majuscules
    // distinctes du texte de fond).
    expect(find.textContaining('Cette action est irréversible'),
        findsOneWidget);
    expect(find.textContaining('Seule la restauration d\'une sauvegarde .ksbak'),
        findsOneWidget);
    expect(find.textContaining('elles seront perdues'), findsOneWidget);

    await tester.tap(find.byKey(const Key('annuler-reinitialisation')));
    await tester.pumpAndSettle();

    expect(appels, 0);
    expect(find.text('Tout supprimer ?'), findsNothing);
    expect(find.text('Données illisibles'), findsOneWidget);
  });

  testWidgets('un clic hors de l\'avertissement ne le ferme pas',
      (tester) async {
    await tester.pumpWidget(ecran());
    tester.view.physicalSize = const Size(900, 1400);
    addTearDown(tester.view.reset);
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.byKey(const Key('reinitialiser')));
    await tester.tap(find.byKey(const Key('reinitialiser')));
    await tester.pumpAndSettle();

    await tester.tapAt(const Offset(5, 5));
    await tester.pumpAndSettle();

    expect(find.text('Tout supprimer ?'), findsOneWidget);
    expect(appels, 0);
  });

  testWidgets('confirmation : suppression puis écran de fin et sortie',
      (tester) async {
    await tester.pumpWidget(ecran());
    tester.view.physicalSize = const Size(900, 1400);
    addTearDown(tester.view.reset);
    await tester.pumpAndSettle();

    await tester.ensureVisible(find.byKey(const Key('reinitialiser')));
    await tester.tap(find.byKey(const Key('reinitialiser')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('confirmer-reinitialisation')));
    await tester.pumpAndSettle();

    expect(appels, 1);
    expect(find.text('Données réinitialisées'), findsOneWidget);
    expect(find.byKey(const Key('reinitialiser')), findsNothing);

    await tester.tap(find.byKey(const Key('quitter')));
    expect(sorties, 1);
  });

  testWidgets('échec partiel : message avec les éléments, nouvel essai possible',
      (tester) async {
    await tester.pumpWidget(ecran(
      resultat: const ResultatReinitialisation(
          supprimes: [], echecs: ['kapsuivi_db.sqlite']),
    ));
    tester.view.physicalSize = const Size(900, 1400);
    addTearDown(tester.view.reset);
    await tester.pumpAndSettle();

    await tester.ensureVisible(find.byKey(const Key('reinitialiser')));
    await tester.tap(find.byKey(const Key('reinitialiser')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('confirmer-reinitialisation')));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('echec-reinitialisation')), findsOneWidget);
    expect(find.textContaining('kapsuivi_db.sqlite'), findsWidgets);
    expect(find.text('Données réinitialisées'), findsNothing);
    expect(find.byKey(const Key('reinitialiser')), findsOneWidget);
  });
}
