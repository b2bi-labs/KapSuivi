// Recadrage des photos : une image après l'autre, avec « garder entière »,
// « ignorer » et « garder toutes les suivantes entières ».
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kapsuivi/core/widgets/recadrage_image.dart';

void main() {
  late Uint8List png;
  List<ImageChoisie>? resultat;

  Future<Uint8List> creerPng(WidgetTester tester, int l, int h) async {
    return (await tester.runAsync(() async {
      final enregistreur = ui.PictureRecorder();
      Canvas(enregistreur).drawRect(
          Rect.fromLTWH(0, 0, l.toDouble(), h.toDouble()),
          Paint()..color = Colors.teal);
      final image = await enregistreur.endRecording().toImage(l, h);
      final donnees = await image.toByteData(format: ui.ImageByteFormat.png);
      return donnees!.buffer.asUint8List();
    }))!;
  }

  Future<void> ouvrir(WidgetTester tester, int nb, {double? ratio}) async {
    png = await creerPng(tester, 200, 100);
    resultat = null;
    tester.view.physicalSize = const Size(1000, 1200);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(MaterialApp(
      home: Scaffold(
        body: Builder(
          builder: (context) => Center(
            child: FilledButton(
              onPressed: () async {
                resultat = await recadrerSerie(
                  context,
                  [for (var i = 0; i < nb; i++) (octets: png, ext: 'png')],
                  ratio: ratio,
                );
              },
              child: const Text('go'),
            ),
          ),
        ),
      ),
    ));
    await tester.tap(find.text('go'));
    await tester.pump();
    // Décodage de l'image par l'éditeur (hors horloge simulée).
    await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 300)));
    await tester.pumpAndSettle();
  }

  Future<void> toucher(WidgetTester tester, String texte) async {
    await tester.tap(find.text(texte));
    await tester.pump();
    // L'image suivante est décodée par l'éditeur (hors horloge simulée).
    await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 300)));
    await tester.pumpAndSettle();
  }

  testWidgets('garder entière, puis ignorer : seule la première est retenue',
      (tester) async {
    await ouvrir(tester, 2);
    expect(find.text('Recadrer la photo'), findsOneWidget);
    await toucher(tester, 'Garder entière');
    await toucher(tester, 'Ignorer cette photo');
    expect(resultat, hasLength(1));
    expect(resultat!.single.octets, png);
  });

  testWidgets('garder toutes les suivantes entières : plus de questions',
      (tester) async {
    await ouvrir(tester, 3);
    expect(find.text('Garder toutes les suivantes entières'), findsOneWidget);
    await toucher(tester, 'Garder toutes les suivantes entières');
    expect(resultat, hasLength(3));
    expect(find.text('Recadrer la photo'), findsNothing);
  });

  testWidgets('dernière image : pas de « toutes les suivantes »',
      (tester) async {
    await ouvrir(tester, 1);
    expect(find.text('Garder toutes les suivantes entières'), findsNothing);
    await toucher(tester, 'Garder entière');
    expect(resultat, hasLength(1));
  });

  testWidgets('fermer le modal écarte l\'image', (tester) async {
    await ouvrir(tester, 1);
    await tester.tap(find.byTooltip('Fermer'));
    await tester.pumpAndSettle();
    expect(resultat, isEmpty);
  });

  testWidgets('recadrer : l\'image retournée est celle du cadre',
      (tester) async {
    await ouvrir(tester, 1, ratio: 1);
    await tester.tap(find.text('Recadrer'));
    await tester.pump();
    // Le recadrage s'exécute hors de l'horloge simulée.
    await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 800)));
    await tester.pumpAndSettle();
    expect(resultat, hasLength(1));
    expect(resultat!.single.octets, isNot(png));
    // Cadre carré imposé : l'image obtenue est carrée.
    final decode = await tester.runAsync(() async {
      final codec = await ui.instantiateImageCodec(resultat!.single.octets);
      final image = (await codec.getNextFrame()).image;
      return (image.width, image.height);
    });
    expect(decode!.$1, decode.$2);
  });
}
