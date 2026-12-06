// Onglet Suivi (spec suivi) : fil (bulles envoyé / reçu, ordre, séparateurs de
// jour), barre de saisie (menu +, envoi désactivé sans contenu), menu
// contextuel des notes (appui long / clic droit), clic sur un événement, mise
// en page paysage (panneau à gauche) et portrait (tiroir à gauche).
import 'dart:typed_data';

import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter/gestures.dart' show kSecondaryButton;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:kapsuivi/core/database/app_database.dart';
import 'package:kapsuivi/core/utils/media_service.dart';
import 'package:kapsuivi/features/traitements/presentation/suivi/bulles.dart';
import 'package:kapsuivi/features/traitements/presentation/suivi/onglet_suivi.dart';
import 'package:kapsuivi/features/traitements/presentation/suivi/panneau_courbes.dart';
import 'package:kapsuivi/features/traitements/presentation/suivi/photo_suivi.dart';

class _MediaMemoire extends Fake implements MediaService {
  final Map<String, Uint8List> fichiers = {};

  @override
  Future<String> saveEncrypted(Uint8List bytes, String relativePath) async {
    fichiers['$relativePath.enc'] = bytes;
    return '$relativePath.enc';
  }

  @override
  Future<Uint8List?> readRelative(String relativePath) async =>
      fichiers['$relativePath.enc'];

  @override
  Future<void> deleteRelative(String relativePath) async {
    fichiers.remove('$relativePath.enc');
  }
}

void main() {
  late AppDatabase db;
  late _MediaMemoire media;
  final t0 = DateTime(2026, 3, 1);

  setUp(() async {
    db = AppDatabase(NativeDatabase.memory());
    media = _MediaMemoire();
    await db.into(db.patients).insert(PatientsCompanion.insert(
          uuid: 'p1',
          nom: 'DUPONT',
          prenom: 'Jean',
          dateNaissance: DateTime(1980, 6, 15),
          dateCreation: t0,
          dateMiseAJour: t0,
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

  /// Laisse le temps aux écritures et aux flux Drift de l'écran.
  Future<void> stabiliser(WidgetTester tester) async {
    await attendre(tester);
    await tester.pump(const Duration(milliseconds: 100));
    await attendre(tester);
    await tester.pumpAndSettle();
  }

  Future<void> note(String uuid, DateTime date,
          {String? texte, String? photoId}) =>
      db.into(db.suiviNotes).insert(SuiviNotesCompanion.insert(
            uuid: uuid,
            traitementUuid: 't1',
            dateNote: date,
            texte: Value(texte),
            photoId: Value(photoId),
            dateCreation: t0,
            dateMiseAJour: t0,
          ));

  /// Bilan et valeur d'un champ suivi (génère les deux sortes d'événements).
  Future<void> bilanAvecMesure() async {
    await db.into(db.bilans).insert(BilansCompanion.insert(
          uuid: 'b1',
          traitementUuid: 't1',
          titre: 'Bilan initial',
          date: DateTime(2026, 3, 2),
          agencementSnapshot: '{}',
          dateCreation: DateTime(2026, 3, 2, 9),
          dateMiseAJour: t0,
        ));
    await db.into(db.traitementChampsBilan).insert(
          TraitementChampsBilanCompanion.insert(
            uuid: 'c1',
            traitementUuid: 't1',
            ligneeUuid: 'l1',
            libelle: 'EVA',
            type: 'mesure',
            paramsRendu: const Value('{"unite":"mm"}'),
            suivi: const Value(true),
            dateCreation: t0,
            dateMiseAJour: t0,
          ),
        );
    await db.into(db.bilanValeurs).insert(BilanValeursCompanion.insert(
          uuid: 'v1',
          bilanUuid: 'b1',
          ligneeUuid: 'l1',
          typeValeur: 'num',
          valeurNum: const Value(6),
          dateCreation: DateTime(2026, 3, 2, 10),
          dateMiseAJour: t0,
        ));
  }

  Future<void> monter(WidgetTester tester,
      {Size taille = const Size(700, 1100)}) async {
    tester.view.physicalSize = taille;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final patientId =
        (await tester.runAsync(() => db.select(db.patients).getSingle()))!.id;
    final traitementId =
        (await tester.runAsync(() => db.select(db.traitements).getSingle()))!
            .id;
    final router = GoRouter(routes: [
      GoRoute(
        path: '/',
        builder: (_, _) => Scaffold(
          body: OngletSuivi(
              traitementUuid: 't1',
              patientId: patientId,
              traitementId: traitementId),
        ),
      ),
      GoRoute(
        path: '/patients/:id/traitements/:tid/bilans/:b',
        builder: (_, s) =>
            Scaffold(body: Text('Bilan ouvert ${s.pathParameters['b']}')),
      ),
    ]);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          appDatabaseProvider.overrideWithValue(db),
          mediaServiceProvider.overrideWithValue(media),
        ],
        child: MaterialApp.router(routerConfig: router),
      ),
    );
    await tester.pump();
    await stabiliser(tester);
  }

  Future<void> demonter(WidgetTester tester) async {
    await tester.pumpWidget(const SizedBox());
    await attendre(tester);
    await tester.pump(const Duration(seconds: 1));
    await tester.pumpAndSettle();
  }

  Finder champ() => find.byType(TextField);
  Finder envoyer() => find.widgetWithIcon(IconButton, Icons.send);
  bool envoiActif(WidgetTester tester) =>
      tester.widget<IconButton>(envoyer()).onPressed != null;

  /// Ouvre le menu d'une note par un appui long.
  Future<void> menuNote(WidgetTester tester, String texte) async {
    await tester.longPress(find.text(texte));
    await tester.pumpAndSettle();
  }

  testWidgets('fil vide : invite, envoi désactivé, menu + (Prise de mesure '
      'visible mais inactive)', (tester) async {
    await monter(tester);
    expect(find.text('Aucun message'), findsOneWidget);
    expect(envoiActif(tester), isFalse);

    await tester.tap(find.byTooltip('Ajouter'));
    await tester.pumpAndSettle();
    expect(find.text('Photo'), findsOneWidget);
    expect(find.text('Prise de mesure'), findsOneWidget);
    // Prise de mesure : présente, sans action (R4.9).
    await tester.tap(find.text('Prise de mesure'), warnIfMissed: false);
    await tester.pumpAndSettle();
    expect(find.text('Photo'), findsOneWidget); // le menu reste ouvert
    await tester.tapAt(const Offset(5, 5));
    await tester.pumpAndSettle();
    await demonter(tester);
  });

  testWidgets('envoi : actif seulement avec du texte ; la note s\'affiche '
      'sous « Aujourd\'hui », avec son heure et sans date', (tester) async {
    await monter(tester);
    await tester.enterText(champ(), '   ');
    await tester.pump();
    expect(envoiActif(tester), isFalse);

    await tester.enterText(champ(), 'Bonne séance\nsans douleur');
    await tester.pump();
    expect(envoiActif(tester), isTrue);
    await tester.tap(envoyer());
    await stabiliser(tester);

    expect(find.byType(BulleNote), findsOneWidget);
    expect(find.textContaining('Bonne séance'), findsOneWidget);
    // Séparateur de jour humanisé ; la bulle n'a que l'heure.
    expect(find.textContaining(RegExp(r"^Aujourd'hui \(\d\d/\d\d/\d{4}\)$")),
        findsOneWidget);
    expect(
        find.descendant(
            of: find.byType(BulleNote),
            matching: find.textContaining(RegExp(r'^\d\d:\d\d$'))),
        findsOneWidget);
    expect(
        find.descendant(
            of: find.byType(BulleNote),
            matching: find.textContaining(RegExp(r'\d\d/\d\d/\d{4}'))),
        findsNothing);
    // Champ vidé, envoi de nouveau désactivé.
    expect(tester.widget<TextField>(champ()).controller!.text, isEmpty);
    expect(envoiActif(tester), isFalse);

    final enBase = (await tester.runAsync(() => db.select(db.suiviNotes).get()))!;
    expect(enBase.single.texte, 'Bonne séance\nsans douleur');
    await demonter(tester);
  });

  testWidgets('séparateurs de jour : un par journée, formule humanisée',
      (tester) async {
    final maintenant = DateTime.now();
    DateTime jour(int avant, int h) =>
        DateTime(maintenant.year, maintenant.month, maintenant.day - avant, h);
    String date(DateTime d) =>
        '${d.day.toString().padLeft(2, '0')}/'
        '${d.month.toString().padLeft(2, '0')}/${d.year}';
    await tester.runAsync(() async {
      await note('a', jour(5, 9), texte: 'Il y a cinq jours');
      await note('b', jour(5, 17), texte: 'Même jour, plus tard');
      await note('c', jour(1, 10), texte: 'Hier matin');
      await note('d', jour(0, 8), texte: 'Ce matin');
    });
    await monter(tester);

    final cinq = 'Il y a 5 jours (${date(jour(5, 9))})';
    final hier = 'Hier (${date(jour(1, 10))})';
    final aujourdhui = 'Aujourd\'hui (${date(jour(0, 8))})';
    for (final s in [cinq, hier, aujourdhui]) {
      expect(find.text(s), findsOneWidget, reason: s);
    }
    // Deux notes du même jour : un seul séparateur.
    expect(find.byType(SeparateurJour), findsNWidgets(3));
    double y(String t) => tester.getTopLeft(find.text(t)).dy;
    expect(y(cinq), lessThan(y('Il y a cinq jours')));
    expect(y('Même jour, plus tard'), lessThan(y(hier)));
    expect(y(hier), lessThan(y('Hier matin')));
    expect(y('Hier matin'), lessThan(y(aujourdhui)));
    expect(y(aujourdhui), lessThan(y('Ce matin')));
    // Un trait de chaque côté du libellé.
    expect(
        find.descendant(
            of: find.byType(SeparateurJour), matching: find.byType(Divider)),
        findsNWidgets(6));
    await demonter(tester);
  });

  testWidgets('ordre chronologique, plus récent en bas ; événements à '
      'gauche, notes à droite', (tester) async {
    await tester.runAsync(() async {
      await bilanAvecMesure();
      await note('n1', DateTime(2026, 3, 5, 14), texte: 'Reprise de la marche');
      await note('n0', DateTime(2026, 3, 1, 8), texte: 'Premier contact');
    });
    await monter(tester);

    final ordre = [
      find.text('Premier contact'), // 1er mars
      find.text('Bilan créé'), // 2 mars 09:00
      find.text('Mesure suivie'), // 2 mars 10:00
      find.text('Reprise de la marche'), // 5 mars
    ];
    double y(Finder f) => tester.getTopLeft(f).dy;
    for (var i = 0; i < ordre.length - 1; i++) {
      expect(y(ordre[i]), lessThan(y(ordre[i + 1])),
          reason: 'élément $i avant élément ${i + 1}');
    }
    // Reçu à gauche, envoyé à droite (position des bulles, pas des Align qui
    // les contiennent et occupent toute la largeur).
    double x(Finder f) => tester.getTopLeft(f).dx;
    expect(x(find.text('Bilan initial')),
        lessThan(x(find.text('Reprise de la marche'))));
    expect(tester.getTopRight(find.text('Reprise de la marche')).dx,
        greaterThan(tester.view.physicalSize.width * 0.5));
    expect(find.text('EVA : 6 mm'), findsOneWidget);
    // Aucune date dans les bulles d'événement non plus.
    expect(
        find.descendant(
            of: find.byType(BulleEvenement),
            matching: find.textContaining(RegExp(r'\d\d/\d\d/\d{4}'))),
        findsNothing);
    await demonter(tester);
  });

  testWidgets('un événement n\'a pas de menu : clic droit sans effet',
      (tester) async {
    await tester.runAsync(bilanAvecMesure);
    await monter(tester);
    for (final t in ['Bilan créé', 'Mesure suivie']) {
      await tester.tap(find.text(t), buttons: kSecondaryButton);
      await tester.pumpAndSettle();
      expect(find.text('Modifier'), findsNothing, reason: t);
      expect(find.text('Supprimer'), findsNothing, reason: t);
    }
    // Toujours sur le fil : le clic droit n'a ni ouvert le bilan ni le tiroir.
    expect(find.text('Bilan ouvert b1'), findsNothing);
    await demonter(tester);
  });

  testWidgets('clic sur un événement de bilan : ouvre le bilan',
      (tester) async {
    await tester.runAsync(bilanAvecMesure);
    await monter(tester);
    await tester.tap(find.text('Bilan créé'));
    await tester.pumpAndSettle();
    expect(find.text('Bilan ouvert b1'), findsOneWidget);
    await demonter(tester);
  });

  group('menu contextuel d\'une note', () {
    testWidgets('l\'appui long l\'ouvre ; plus de bouton ⋮', (tester) async {
      await tester.runAsync(() => note('n1', DateTime(2026, 3, 1), texte: 'Genou'));
      await monter(tester);
      expect(find.byIcon(Icons.more_vert), findsNothing);
      expect(find.text('Modifier'), findsNothing);

      await menuNote(tester, 'Genou');
      expect(find.text('Modifier'), findsOneWidget);
      expect(find.text('Copier le texte'), findsOneWidget);
      expect(find.text('Supprimer'), findsOneWidget);
      await tester.tapAt(const Offset(5, 5)); // ferme sans choisir
      await tester.pumpAndSettle();
      expect(find.text('Modifier'), findsNothing);
      await demonter(tester);
    });

    testWidgets('le clic droit l\'ouvre aussi', (tester) async {
      await tester.runAsync(() => note('n1', DateTime(2026, 3, 1), texte: 'Genou'));
      await monter(tester);
      await tester.tap(find.text('Genou'), buttons: kSecondaryButton);
      await tester.pumpAndSettle();
      expect(find.text('Modifier'), findsOneWidget);
      await tester.tapAt(const Offset(5, 5));
      await tester.pumpAndSettle();
      await demonter(tester);
    });

    testWidgets('un simple clic ne l\'ouvre pas', (tester) async {
      await tester.runAsync(() => note('n1', DateTime(2026, 3, 1), texte: 'Genou'));
      await monter(tester);
      await tester.tap(find.text('Genou'));
      await tester.pumpAndSettle();
      expect(find.text('Modifier'), findsNothing);
      await demonter(tester);
    });

    testWidgets('Copier le texte : presse-papiers', (tester) async {
      await tester.runAsync(() =>
          note('n1', DateTime(2026, 3, 1), texte: 'Douleur à l\'effort'));
      await monter(tester);
      // Presse-papiers simulé : on relève ce que l'application y écrit.
      String? copie;
      tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
          SystemChannels.platform, (appel) async {
        if (appel.method == 'Clipboard.setData') {
          copie = (appel.arguments as Map)['text'] as String?;
        }
        return null;
      });
      addTearDown(() => tester.binding.defaultBinaryMessenger
          .setMockMethodCallHandler(SystemChannels.platform, null));

      await menuNote(tester, 'Douleur à l\'effort');
      await tester.tap(find.text('Copier le texte'));
      await tester.pumpAndSettle();
      expect(copie, 'Douleur à l\'effort');
      expect(find.text('Texte copié'), findsOneWidget);
      await tester.pump(const Duration(seconds: 3));
      await demonter(tester);
    });

    testWidgets('une photo seule n\'a pas « Copier le texte »', (tester) async {
      media.fichiers['suivi/img.enc'] = Uint8List.fromList([1, 2, 3]);
      await tester.runAsync(
          () => note('n1', DateTime(2026, 3, 1), photoId: 'img'));
      await monter(tester);
      // Appui long sur la bulle (la photo n'ouvre le visualiseur qu'au clic).
      await tester.longPress(find.byType(PhotoSuivi));
      await tester.pumpAndSettle();
      expect(find.text('Modifier'), findsOneWidget);
      expect(find.text('Copier le texte'), findsNothing);
      await tester.tapAt(const Offset(5, 5));
      await tester.pumpAndSettle();
      await demonter(tester);
    });

    testWidgets('modifier : texte changé, place conservée', (tester) async {
      await tester.runAsync(() async {
        await note('n1', DateTime(2026, 3, 1, 9), texte: 'Avant');
        await note('n2', DateTime(2026, 3, 2, 9), texte: 'Suivante');
      });
      await monter(tester);

      await menuNote(tester, 'Avant');
      await tester.tap(find.text('Modifier'));
      await tester.pumpAndSettle();
      expect(find.text('Modifier la note'), findsOneWidget);
      // Dans le modal, le champ est prérempli.
      final champModal = find.widgetWithText(TextField, 'Avant');
      expect(champModal, findsOneWidget);
      await tester.enterText(champModal, 'Après');
      await tester.tap(find.text('Enregistrer'));
      await stabiliser(tester);

      expect(find.text('Après'), findsOneWidget);
      expect(find.text('Avant'), findsNothing);
      expect(tester.getTopLeft(find.text('Après')).dy,
          lessThan(tester.getTopLeft(find.text('Suivante')).dy));
      await demonter(tester);
    });

    testWidgets('modifier : une note ne peut pas devenir vide',
        (tester) async {
      await tester.runAsync(() => note('n1', DateTime(2026, 3, 1), texte: 'x'));
      await monter(tester);
      await menuNote(tester, 'x');
      await tester.tap(find.text('Modifier'));
      await tester.pumpAndSettle();
      await tester.enterText(find.widgetWithText(TextField, 'x'), '  ');
      await tester.pump();
      final bouton = tester.widget<FilledButton>(
          find.widgetWithText(FilledButton, 'Enregistrer'));
      expect(bouton.onPressed, isNull);
      await tester.tap(find.byTooltip('Fermer'));
      await tester.pumpAndSettle();
      await demonter(tester);
    });

    testWidgets('supprimer : confirmation, puis disparition', (tester) async {
      await tester.runAsync(() async {
        await note('n1', DateTime(2026, 3, 1, 9), texte: 'À garder');
        await note('n2', DateTime(2026, 3, 2, 9), texte: 'À supprimer');
      });
      await monter(tester);

      await menuNote(tester, 'À supprimer');
      await tester.tap(find.text('Supprimer'));
      await tester.pumpAndSettle();
      expect(find.text('Supprimer cette note ?'), findsOneWidget);

      // Annuler : rien ne change.
      await tester.tap(find.text('Annuler'));
      await tester.pumpAndSettle();
      expect(find.text('À supprimer'), findsOneWidget);

      await menuNote(tester, 'À supprimer');
      await tester.tap(find.text('Supprimer'));
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(FilledButton, 'Supprimer'));
      await stabiliser(tester);
      expect(find.text('À supprimer'), findsNothing);
      expect(find.text('À garder'), findsOneWidget);
      await demonter(tester);
    });

    testWidgets('supprimer une note avec photo supprime le fichier',
        (tester) async {
      media.fichiers['suivi/img.enc'] = Uint8List.fromList([1, 2, 3]);
      await tester.runAsync(() =>
          note('n1', DateTime(2026, 3, 1), texte: 'Genou', photoId: 'img'));
      await monter(tester);
      expect(find.byType(PhotoSuivi), findsOneWidget);

      await menuNote(tester, 'Genou');
      await tester.tap(find.text('Supprimer'));
      await tester.pumpAndSettle();
      expect(find.textContaining('et sa photo'), findsOneWidget);
      await tester.tap(find.widgetWithText(FilledButton, 'Supprimer'));
      await stabiliser(tester);
      expect(media.fichiers, isEmpty);
      await demonter(tester);
    });
  });

  group('mise en page', () {
    testWidgets('portrait : tiroir à gauche, le fil est conservé',
        (tester) async {
      await tester.runAsync(() async {
        await bilanAvecMesure();
        for (var i = 0; i < 25; i++) {
          await note('n$i', DateTime(2026, 3, 10, 8, i), texte: 'Message $i');
        }
      });
      await monter(tester);

      // Fil descendu en bas à l'ouverture : le dernier message est visible.
      expect(find.text('Message 24'), findsOneWidget);
      // Tiroir fermé : tout entier hors de l'écran, à gauche.
      expect(tester.getTopRight(find.byType(PanneauCourbes)).dx, lessThanOrEqualTo(0));
      // Le bouton d'ouverture est à gauche.
      expect(tester.getCenter(find.widgetWithText(TextButton, 'Courbes')).dx,
          lessThan(tester.view.physicalSize.width / 2));

      // Remonte un peu le fil, puis ouvre le tiroir.
      await tester.drag(find.byType(ListView), const Offset(0, 300));
      await tester.pumpAndSettle();
      final avant = tester.getTopLeft(find.text('Message 18')).dy;
      await tester.tap(find.widgetWithText(TextButton, 'Courbes'));
      await tester.pumpAndSettle();
      expect(tester.getTopLeft(find.byType(PanneauCourbes)).dx, 0);

      // Fermeture par la croix : le fil n'a pas bougé.
      await tester.tap(find.byTooltip('Fermer les courbes'));
      await tester.pumpAndSettle();
      expect(tester.getTopRight(find.byType(PanneauCourbes)).dx, lessThanOrEqualTo(0));
      expect(tester.getTopLeft(find.text('Message 18')).dy, avant);
      await demonter(tester);
    });

    testWidgets('portrait : le tiroir se ferme par glissement vers la gauche '
        'ou par un clic à droite', (tester) async {
      await monter(tester);
      await tester.tap(find.widgetWithText(TextButton, 'Courbes'));
      await tester.pumpAndSettle();
      expect(tester.getTopLeft(find.byType(PanneauCourbes)).dx, 0);

      await tester.fling(
          find.byType(PanneauCourbes), const Offset(-300, 0), 1000);
      await tester.pumpAndSettle();
      expect(tester.getTopRight(find.byType(PanneauCourbes)).dx, lessThanOrEqualTo(0));

      await tester.tap(find.widgetWithText(TextButton, 'Courbes'));
      await tester.pumpAndSettle();
      // Clic sur le voile, à droite du tiroir (420 px de large au plus).
      await tester.tapAt(Offset(tester.view.physicalSize.width - 10, 400));
      await tester.pumpAndSettle();
      expect(tester.getTopRight(find.byType(PanneauCourbes)).dx, lessThanOrEqualTo(0));
      await demonter(tester);
    });

    testWidgets('portrait : clic sur une mesure ouvre le tiroir sur le champ',
        (tester) async {
      await tester.runAsync(bilanAvecMesure);
      await monter(tester);
      await tester.tap(find.text('Mesure suivie'));
      await tester.pumpAndSettle();
      expect(tester.getTopLeft(find.byType(PanneauCourbes)).dx, 0);
      expect(
          find.descendant(
              of: find.byType(PanneauCourbes), matching: find.text('EVA')),
          findsOneWidget);
      await demonter(tester);
    });

    testWidgets('paysage : panneau à gauche, fil à droite (60 % de la '
        'largeur)', (tester) async {
      await monter(tester, taille: const Size(1200, 700));
      final panneau = tester.getRect(find.byType(PanneauCourbes));
      final fil = tester.getRect(find.byType(TextField));
      expect(panneau.left, 0);
      expect(panneau.right, lessThanOrEqualTo(fil.left));
      // Le champ de saisie court jusqu'au bord droit (bouton d'envoi compris).
      expect(fil.right, greaterThan(1050));
      // Le fil a la plus grande part.
      expect(fil.width, greaterThan(panneau.width));
      // Panneau permanent : ni bouton d'ouverture, ni croix.
      expect(find.widgetWithText(TextButton, 'Courbes'), findsNothing);
      expect(find.byTooltip('Fermer les courbes'), findsNothing);
      await demonter(tester);
    });

    testWidgets('paysage : le fil garde au moins 480 px', (tester) async {
      // 60 % de 760 = 456 : le minimum de 480 s'applique, le panneau a 279 px.
      await monter(tester, taille: const Size(760, 500));
      final panneau = tester.getRect(find.byType(PanneauCourbes));
      expect(panneau.width, closeTo(760 - 480 - 1, 1));
      final barre = tester.getRect(find.byType(TextField));
      expect(barre.left, greaterThan(panneau.right));
      await demonter(tester);
    });

    testWidgets('paysage trop étroit : retour au tiroir', (tester) async {
      await monter(tester, taille: const Size(660, 400));
      expect(find.widgetWithText(TextButton, 'Courbes'), findsOneWidget);
      expect(tester.getTopRight(find.byType(PanneauCourbes)).dx, lessThanOrEqualTo(0));
      await demonter(tester);
    });
  });
}
