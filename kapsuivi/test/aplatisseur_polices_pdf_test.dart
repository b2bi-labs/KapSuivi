// Aplatissement du body chart et polices embarquées du PDF (tâche #9).
import 'dart:io';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter_test/flutter_test.dart';
import 'package:kapsuivi/features/bilan/data/export/aplatisseur_body_chart.dart';
import 'package:kapsuivi/features/bilan/data/models/annotation_body_chart.dart';
import 'package:pdf/widgets.dart' as pw;

/// Image PNG unie de [w] × [h] pixels, produite par le moteur de rendu.
Future<Uint8List> _png(int w, int h) async {
  final enregistreur = ui.PictureRecorder();
  ui.Canvas(enregistreur).drawRect(
    ui.Rect.fromLTWH(0, 0, w.toDouble(), h.toDouble()),
    ui.Paint()..color = const ui.Color(0xFFFFFFFF),
  );
  final image = await enregistreur.endRecording().toImage(w, h);
  final octets = await image.toByteData(format: ui.ImageByteFormat.png);
  image.dispose();
  return octets!.buffer.asUint8List();
}

Future<ui.Image> _decoder(Uint8List octets) async {
  final codec = await ui.instantiateImageCodec(octets);
  return (await codec.getNextFrame()).image;
}

void main() {
  testWidgets('aplatissement : ratio conservé, calque peint sur le fond',
      (tester) async {
    await tester.runAsync(() async {
      final fond = await _png(400, 200);
      const annotation = AnnotationBodyChart([
        TamponAnnotation(
            couleur: 0xFFF44336,
            taille: 2,
            forme: FormeTampon.rond,
            x: 0.5,
            y: 0.5),
      ]);
      final sortie =
          await aplatirBodyChart(fond: fond, annotation: annotation);
      expect(sortie, isNotNull);

      final image = await _decoder(sortie!);
      expect(image.width / image.height, closeTo(2.0, 0.01));
      final px = (await image.toByteData(format: ui.ImageByteFormat.rawRgba))!;
      int rouge(int x, int y) => px.getUint8((y * image.width + x) * 4);
      int vert(int x, int y) => px.getUint8((y * image.width + x) * 4 + 1);
      // Coin du fond : blanc intact. Bord du rond (rayon = 8 % × 200 / 2 =
      // 8 px, centré en (200, 100)) : pixel rouge peint.
      expect(vert(5, 5), 255);
      var peint = false;
      for (var x = 190; x <= 210 && !peint; x++) {
        for (var y = 88; y <= 112; y++) {
          if (rouge(x, y) > 200 && vert(x, y) < 120) {
            peint = true;
            break;
          }
        }
      }
      expect(peint, isTrue);
      image.dispose();
    });
  });

  testWidgets('fond plus large que la limite : réduit', (tester) async {
    await tester.runAsync(() async {
      final sortie = await aplatirBodyChart(
        fond: await _png(800, 400),
        annotation: const AnnotationBodyChart(),
        largeurMax: 200,
      );
      final image = await _decoder(sortie!);
      expect(image.width, 200);
      expect(image.height, 100);
      image.dispose();
    });
  });

  test('fond illisible : null, sans exception', () async {
    expect(
        await aplatirBodyChart(
            fond: Uint8List.fromList([1, 2, 3]),
            annotation: const AnnotationBodyChart()),
        isNull);
  });

  test('polices Roboto embarquées valides, accents et typographie rendus',
      () async {
    pw.Font police(String f) {
      final octets = File('assets/fonts/$f').readAsBytesSync();
      return pw.Font.ttf(ByteData.sublistView(octets));
    }

    final theme = pw.ThemeData.withFont(
      base: police('Roboto-Regular.ttf'),
      bold: police('Roboto-Bold.ttf'),
      italic: police('Roboto-Italic.ttf'),
      boldItalic: police('Roboto-BoldItalic.ttf'),
    );
    final doc = pw.Document(theme: theme);
    doc.addPage(pw.Page(
      build: (_) => pw.Column(children: [
        pw.Text('Épaule, œdème, l’amplitude — 30 °C … µ ≥ 5',
            style: pw.TextStyle(fontWeight: pw.FontWeight.bold)),
        pw.Text('Texte en italique',
            style: pw.TextStyle(fontStyle: pw.FontStyle.italic)),
      ]),
    ));
    final octets = await doc.save();
    expect(String.fromCharCodes(octets.take(5)), '%PDF-');
    // Police TrueType embarquée (et non une police standard non incluse).
    expect(String.fromCharCodes(octets), contains('/FontFile2'));
  });
}
