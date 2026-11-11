import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' as ui;

import '../../presentation/widgets/annotation/calque_painter.dart';
import '../models/annotation_body_chart.dart';

/// Aplatit un fond de body chart et son calque d'annotation en **une image PNG**
/// (R3.46, R10.4). Le calque est peint par le même code que la page et le
/// dialogue ([CalquePainter.peindreObjet]) : aspect identique.
///
/// [largeurMax] borne la largeur de l'image produite (taille du PDF). Retourne
/// null si le fond n'est pas décodable.
Future<Uint8List?> aplatirBodyChart({
  required Uint8List fond,
  required AnnotationBodyChart annotation,
  double largeurMax = 1200,
}) async {
  ui.Image? image;
  ui.Image? resultat;
  try {
    final codec = await ui.instantiateImageCodec(fond);
    image = (await codec.getNextFrame()).image;
    codec.dispose();

    final largeur = math.min(image.width.toDouble(), largeurMax);
    final hauteur = largeur * image.height / image.width;
    final zone = ui.Rect.fromLTWH(0, 0, largeur, hauteur);

    final enregistreur = ui.PictureRecorder();
    final canvas = ui.Canvas(enregistreur);
    canvas.drawRect(zone, ui.Paint()..color = const ui.Color(0xFFFFFFFF));
    canvas.drawImageRect(
      image,
      ui.Rect.fromLTWH(0, 0, image.width.toDouble(), image.height.toDouble()),
      zone,
      ui.Paint()..filterQuality = ui.FilterQuality.high,
    );
    for (final objet in annotation.objets) {
      CalquePainter.peindreObjet(canvas, zone, objet);
    }
    final dessin = enregistreur.endRecording();
    resultat = await dessin.toImage(largeur.round(), hauteur.round());
    dessin.dispose();
    final octets = await resultat.toByteData(format: ui.ImageByteFormat.png);
    return octets?.buffer.asUint8List();
  } catch (_) {
    return null;
  } finally {
    image?.dispose();
    resultat?.dispose();
  }
}
