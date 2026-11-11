// Dialogue d'annotation d'un body chart (tâche 7.6, design §10.11) : tracé,
// tampon, gomme, annuler / rétablir, validation et abandon.
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kapsuivi/core/database/app_database.dart';
import 'package:kapsuivi/features/bilan/data/models/annotation_body_chart.dart';
import 'package:kapsuivi/features/bilan/data/repositories/fond_body_chart_repository.dart';
import 'package:kapsuivi/features/bilan/presentation/widgets/annotation/annotation_dialog.dart';
import 'package:kapsuivi/features/bilan/presentation/widgets/modele/body_chart_apercu.dart';

void main() {
  final fond = FondBodyChart(
    id: 1,
    uuid: 'f1',
    nom: 'Dos',
    origine: 'importe',
    imagePath: 'absent.png',
    masque: false,
    dateCreation: DateTime(2026),
    dateMiseAJour: DateTime(2026),
  );

  ResultatAnnotation? resultat;
  var ferme = false;

  Future<void> ouvrir(WidgetTester tester,
      {AnnotationBodyChart annotation = const AnnotationBodyChart()}) async {
    tester.view.physicalSize = const Size(1600, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    resultat = null;
    ferme = false;
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          fondBodyChartByUuidProvider('f1')
              .overrideWith((ref) => Stream.value(fond)),
          fondRatioProvider((origine: 'importe', chemin: 'absent.png'))
              .overrideWith((ref) async => 1.0),
        ],
        child: MaterialApp(
          home: Builder(
            builder: (context) => Scaffold(
              body: ElevatedButton(
                onPressed: () async {
                  resultat = await annoterBodyChart(context,
                      fondUuid: 'f1', annotation: annotation);
                  ferme = true;
                },
                child: const Text('Ouvrir'),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('Ouvrir'));
    await tester.pumpAndSettle();
  }

  Finder zone() => find.byKey(const Key('annotation-fond'));

  Future<void> tracer(WidgetTester tester, Offset a, Offset b) async {
    final g = await tester.startGesture(a);
    await g.moveTo(Offset.lerp(a, b, 0.5)!);
    await g.moveTo(b);
    await g.up();
    await tester.pump();
  }

  testWidgets('crayon : un tracé devient un objet, validé avec le fond',
      (tester) async {
    await ouvrir(tester);
    final c = tester.getCenter(zone());
    await tracer(tester, c - const Offset(60, 40), c + const Offset(60, 40));
    await tester.tap(find.text('Valider'));
    await tester.pumpAndSettle();

    expect(resultat, isNotNull);
    expect(resultat!.fondUuid, 'f1');
    final trait = resultat!.annotation.objets.single as TraitAnnotation;
    expect(trait.couleur, CouleursAnnotation.rouge);
    expect(trait.taille, TaillesAnnotation.defaut);
    // Coordonnées normalisées 0–1, tracé de haut-gauche à bas-droite.
    expect(trait.points.first, lessThan(trait.points[trait.points.length - 2]));
    expect(trait.points.every((v) => v >= 0 && v <= 1), isTrue);
  });

  testWidgets('tampon : posé centré sur le point touché, couleur et forme choisies',
      (tester) async {
    await ouvrir(tester);
    await tester.tap(find.byTooltip('Tampon'));
    await tester.pump();
    await tester.tap(find.byTooltip('Triangle'));
    await tester.tap(find.byKey(Key('couleur-${0xFF2196F3.toRadixString(16)}')));
    await tester.pump();
    await tester.tapAt(tester.getCenter(zone()));
    await tester.pump();
    await tester.tap(find.text('Valider'));
    await tester.pumpAndSettle();

    final t = resultat!.annotation.objets.single as TamponAnnotation;
    expect(t.forme, FormeTampon.triangle);
    expect(t.couleur, 0xFF2196F3);
    expect(t.x, closeTo(0.5, 0.01));
    expect(t.y, closeTo(0.5, 0.01));
  });

  testWidgets('gomme : supprime l\'objet entier touché ; annuler le restitue',
      (tester) async {
    await ouvrir(tester, annotation: const AnnotationBodyChart([
      TamponAnnotation(
          couleur: 0xFFF44336,
          taille: 1,
          forme: FormeTampon.croix,
          x: 0.5,
          y: 0.5),
      TamponAnnotation(
          couleur: 0xFFF44336,
          taille: 1,
          forme: FormeTampon.rond,
          x: 0.1,
          y: 0.1),
    ]));
    await tester.tap(find.byTooltip('Gomme'));
    await tester.pump();
    await tester.tapAt(tester.getCenter(zone()));
    await tester.pump();

    await tester.tap(find.byTooltip('Annuler la dernière action'));
    await tester.pump();
    await tester.tap(find.byTooltip('Rétablir'));
    await tester.pump();
    await tester.tap(find.text('Valider'));
    await tester.pumpAndSettle();

    final objets = resultat!.annotation.objets;
    expect(objets, hasLength(1));
    expect((objets.single as TamponAnnotation).forme, FormeTampon.rond);
  });

  testWidgets('un deuxième doigt annule le tracé en cours', (tester) async {
    await ouvrir(tester);
    final c = tester.getCenter(zone());
    final g1 = await tester.startGesture(c - const Offset(50, 0));
    await g1.moveTo(c);
    final g2 = await tester.startGesture(c + const Offset(80, 80),
        pointer: 7);
    await g1.moveTo(c + const Offset(50, 0));
    await g1.up();
    await g2.up();
    await tester.pump();

    await tester.tap(find.text('Valider'));
    await tester.pumpAndSettle();
    expect(resultat!.annotation.estVide, isTrue);
  });

  testWidgets('annuler : fermeture directe sans modification, confirmation sinon',
      (tester) async {
    await ouvrir(tester);
    await tester.tap(find.text('Annuler'));
    await tester.pumpAndSettle();
    expect(ferme, isTrue);
    expect(resultat, isNull);

    await ouvrir(tester);
    await tester.tap(find.byTooltip('Tampon'));
    await tester.tapAt(tester.getCenter(zone()));
    await tester.pump();
    await tester.tap(find.text('Annuler'));
    await tester.pumpAndSettle();
    expect(find.text('Quitter sans valider ?'), findsOneWidget);
    await tester.tap(find.text('Annuler').last); // refuse de quitter
    await tester.pumpAndSettle();
    expect(ferme, isFalse);

    await tester.tap(find.text('Annuler'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Quitter'));
    await tester.pumpAndSettle();
    expect(ferme, isTrue);
    expect(resultat, isNull);
  });

  testWidgets('tout effacer : confirmation, puis annulable', (tester) async {
    await ouvrir(tester, annotation: const AnnotationBodyChart([
      TamponAnnotation(
          couleur: 0xFFF44336,
          taille: 1,
          forme: FormeTampon.plus,
          x: 0.3,
          y: 0.3),
    ]));
    await tester.tap(find.text('Tout effacer'));
    await tester.pumpAndSettle();
    expect(find.text('Tout effacer ?'), findsOneWidget);
    await tester.tap(find.text('Effacer'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Annuler la dernière action'));
    await tester.pump();
    await tester.tap(find.text('Valider'));
    await tester.pumpAndSettle();
    expect(resultat!.annotation.objets, hasLength(1));
  });
}
