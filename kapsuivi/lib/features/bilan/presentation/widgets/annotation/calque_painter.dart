import 'dart:math' as math;
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import '../../../data/models/annotation_body_chart.dart';

/// Dessin d'un calque d'annotation dans le rectangle [rect] du fond (design
/// §10.11). Partagé par la page (lecture seule), le dialogue d'annotation et,
/// plus tard, le PDF (aplatissement par `PictureRecorder`).
///
/// Toutes les tailles dérivent du plus petit côté de [rect] : l'aspect est le
/// même quel que soit l'affichage.
class CalquePainter extends CustomPainter {
  const CalquePainter({
    required this.annotation,
    this.rect,
    this.surligne,
  });

  final AnnotationBodyChart annotation;

  /// Rectangle du fond dans le canevas ; par défaut tout le canevas.
  final Rect? rect;

  /// Index de l'objet à mettre en évidence (gomme).
  final int? surligne;

  @override
  void paint(Canvas canvas, Size size) {
    final zone = rect ?? Offset.zero & size;
    canvas.save();
    canvas.clipRect(zone);
    for (var i = 0; i < annotation.objets.length; i++) {
      peindreObjet(canvas, zone, annotation.objets[i],
          surligne: i == surligne);
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(CalquePainter old) =>
      !identical(old.annotation, annotation) ||
      old.rect != rect ||
      old.surligne != surligne;

  /// Peint un objet dans [zone].
  static void peindreObjet(Canvas canvas, Rect zone, ObjetAnnotation o,
      {bool surligne = false}) {
    final petitCote = math.min(zone.width, zone.height);
    switch (o) {
      case TraitAnnotation t:
        final largeur = TaillesAnnotation.trait[t.taille] * petitCote;
        _peindreTrait(canvas, zone, t.points, Color(t.couleur), largeur,
            surligne: surligne);
      case TamponAnnotation t:
        final diametre = TaillesAnnotation.tampon[t.taille] * petitCote;
        final centre = Offset(zone.left + t.x * zone.width,
            zone.top + t.y * zone.height);
        _peindreTampon(canvas, centre, t.forme, Color(t.couleur), diametre,
            surligne: surligne);
    }
  }

  static void _peindreTrait(
      Canvas canvas, Rect zone, List<double> points, Color couleur, double largeur,
      {bool surligne = false}) {
    if (points.length < 2) return;
    Offset pt(int i) => Offset(
        zone.left + points[2 * i] * zone.width,
        zone.top + points[2 * i + 1] * zone.height);
    final n = points.length ~/ 2;
    final path = Path()..moveTo(pt(0).dx, pt(0).dy);
    if (n == 1) {
      // Un point isolé : un point rond.
      path.lineTo(pt(0).dx + 0.01, pt(0).dy);
    }
    for (var i = 1; i < n; i++) {
      path.lineTo(pt(i).dx, pt(i).dy);
    }
    if (surligne) {
      canvas.drawPath(path, _halo(largeur));
    }
    canvas.drawPath(
      path,
      Paint()
        ..color = couleur
        ..style = PaintingStyle.stroke
        ..strokeWidth = math.max(1, largeur)
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round,
    );
  }

  static Paint _halo(double largeur) => Paint()
    ..color = const Color(0x66FFEB3B)
    ..style = PaintingStyle.stroke
    ..strokeWidth = math.max(1, largeur) + 10
    ..strokeCap = StrokeCap.round
    ..strokeJoin = StrokeJoin.round;

  static void _peindreTampon(Canvas canvas, Offset c, FormeTampon forme,
      Color couleur, double d,
      {bool surligne = false}) {
    final r = d / 2;
    final epaisseur = math.max(1.5, d * 0.14);
    final trait = Paint()
      ..color = couleur
      ..style = PaintingStyle.stroke
      ..strokeWidth = epaisseur
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    if (surligne) {
      canvas.drawCircle(c, r + 6, Paint()..color = const Color(0x66FFEB3B));
    }

    switch (forme) {
      case FormeTampon.croix:
        canvas.drawLine(c + Offset(-r, -r), c + Offset(r, r), trait);
        canvas.drawLine(c + Offset(-r, r), c + Offset(r, -r), trait);
      case FormeTampon.plus:
        canvas.drawLine(c + Offset(-r, 0), c + Offset(r, 0), trait);
        canvas.drawLine(c + Offset(0, -r), c + Offset(0, r), trait);
      case FormeTampon.rond:
        canvas.drawCircle(c, r, trait);
      case FormeTampon.triangle:
        canvas.drawPath(
          Path()
            ..moveTo(c.dx, c.dy - r)
            ..lineTo(c.dx + r, c.dy + r * 0.8)
            ..lineTo(c.dx - r, c.dy + r * 0.8)
            ..close(),
          trait,
        );
      case FormeTampon.flecheBas:
        _fleche(canvas, c, r, trait, sens: 1);
      case FormeTampon.flecheBasMiroir:
        _fleche(canvas, c, r, trait, sens: -1);
    }
  }

  /// Flèche diagonale, pointe vers le bas : [sens] 1 vers la droite, -1 vers
  /// la gauche.
  static void _fleche(Canvas canvas, Offset c, double r, Paint trait,
      {required int sens}) {
    final debut = c + Offset(-r * sens, -r);
    final pointe = c + Offset(r * sens, r);
    canvas.drawLine(debut, pointe, trait);
    final tete = r * 0.7;
    canvas.drawLine(pointe, pointe + Offset(-tete * sens, 0), trait);
    canvas.drawLine(pointe, pointe + Offset(0, -tete), trait);
  }
}

/// Tracé en cours, repeint à chaque point sans toucher aux objets validés.
class TraitEnCoursPainter extends CustomPainter {
  TraitEnCoursPainter({
    required this.points,
    required this.couleur,
    required this.taille,
  }) : super(repaint: points);

  final ValueListenable<List<double>> points;
  final int couleur;
  final int taille;

  @override
  void paint(Canvas canvas, Size size) {
    final liste = points.value;
    if (liste.isEmpty) return;
    CalquePainter.peindreObjet(
      canvas,
      Offset.zero & size,
      TraitAnnotation(couleur: couleur, taille: taille, points: liste),
    );
  }

  @override
  bool shouldRepaint(TraitEnCoursPainter old) =>
      old.couleur != couleur || old.taille != taille || old.points != points;
}
