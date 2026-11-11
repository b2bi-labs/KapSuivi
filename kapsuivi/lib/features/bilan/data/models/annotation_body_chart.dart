import 'dart:math' as math;

/// Calque d'annotation d'un body chart (design §10.11, R3.43, R3.47–R3.53).
///
/// Classe **Dart pur**, immuable. Les coordonnées sont **normalisées 0–1** par
/// rapport au fond (le zoom n'y change rien) ; la `taille` est un **cran**
/// (0, 1 ou 2), jamais des pixels : le rendu la convertit par le plus petit
/// côté du fond, d'où un aspect identique à l'écran, dans la page et dans le
/// PDF. Stocké dans `valeurData.annotation`, chiffré avec toute la base.

/// Formes de tampon (R3.51). `flecheBas` : flèche diagonale pointe vers le bas
/// et la droite ; `flecheBasMiroir` : pointe vers le bas et la gauche.
enum FormeTampon { croix, plus, rond, triangle, flecheBas, flecheBasMiroir }

/// Les 6 couleurs de l'annotation (R3.49), en ARGB : rouge (défaut), bleu,
/// jaune, vert, marron, gris foncé.
class CouleursAnnotation {
  CouleursAnnotation._();

  static const int rouge = 0xFFF44336;
  static const List<int> palette = [
    rouge,
    0xFF2196F3, // bleu
    0xFFFFC107, // jaune
    0xFF4CAF50, // vert
    0xFF795548, // marron
    0xFF424242, // gris foncé
  ];
}

/// Géométrie de rendu : proportions du plus petit côté du fond (design §10.11).
class TaillesAnnotation {
  TaillesAnnotation._();

  /// Crans : petit, moyen (défaut), grand.
  static const int nbCrans = 3;
  static const int defaut = 1;

  /// Épaisseur du trait : 0,4 / 0,8 / 1,4 % du plus petit côté.
  static const List<double> trait = [0.004, 0.008, 0.014];

  /// Diamètre du tampon : 3 / 5 / 8 % du plus petit côté.
  static const List<double> tampon = [0.03, 0.05, 0.08];

  static int borner(int cran) => cran.clamp(0, nbCrans - 1);
}

sealed class ObjetAnnotation {
  const ObjetAnnotation({required this.couleur, required this.taille});

  /// ARGB.
  final int couleur;

  /// Cran de taille, 0 à 2.
  final int taille;

  Map<String, Object?> toJson();

  /// Lecture tolérante : null si l'objet est inexploitable (il est ignoré).
  static ObjetAnnotation? fromJson(Object? json) {
    if (json is! Map) return null;
    final couleur = json['couleur'];
    final taille = json['taille'];
    if (couleur is! num) return null;
    final cran = TaillesAnnotation.borner(taille is num ? taille.toInt() : 1);
    switch (json['type']) {
      case 'trait':
        final brut = json['points'];
        if (brut is! List) return null;
        final points = <double>[
          for (final p in brut)
            if (p is num && p.isFinite) p.toDouble().clamp(0.0, 1.0),
        ];
        if (points.length < 2) return null;
        // Un nombre impair de valeurs perd la dernière.
        return TraitAnnotation(
          couleur: couleur.toInt(),
          taille: cran,
          points: points.length.isOdd
              ? points.sublist(0, points.length - 1)
              : points,
        );
      case 'tampon':
        final x = json['x'];
        final y = json['y'];
        if (x is! num || y is! num) return null;
        final forme = FormeTampon.values.where((f) => f.name == json['forme']);
        if (forme.isEmpty) return null;
        return TamponAnnotation(
          couleur: couleur.toInt(),
          taille: cran,
          forme: forme.first,
          x: x.toDouble().clamp(0.0, 1.0),
          y: y.toDouble().clamp(0.0, 1.0),
        );
    }
    return null;
  }
}

/// Tracé à main levée : liste plate `[x0, y0, x1, y1, …]`.
class TraitAnnotation extends ObjetAnnotation {
  const TraitAnnotation({
    required super.couleur,
    required super.taille,
    required this.points,
  });

  final List<double> points;

  int get nbPoints => points.length ~/ 2;

  @override
  Map<String, Object?> toJson() => {
        'type': 'trait',
        'couleur': couleur,
        'taille': taille,
        'points': points,
      };
}

/// Symbole posé, centré sur (x, y).
class TamponAnnotation extends ObjetAnnotation {
  const TamponAnnotation({
    required super.couleur,
    required super.taille,
    required this.forme,
    required this.x,
    required this.y,
  });

  final FormeTampon forme;
  final double x;
  final double y;

  @override
  Map<String, Object?> toJson() => {
        'type': 'tampon',
        'forme': forme.name,
        'couleur': couleur,
        'taille': taille,
        'x': x,
        'y': y,
      };
}

class AnnotationBodyChart {
  const AnnotationBodyChart([this.objets = const []]);

  static const int version = 1;

  /// Seuil d'échantillonnage : un point n'est gardé que s'il s'écarte d'au
  /// moins 0,002 du précédent.
  static const double ecartMinPoint = 0.002;

  /// Tolérance de la simplification de Ramer-Douglas-Peucker.
  static const double toleranceSimplification = 0.0008;

  final List<ObjetAnnotation> objets;

  bool get estVide => objets.isEmpty;

  AnnotationBodyChart ajouter(ObjetAnnotation o) =>
      AnnotationBodyChart([...objets, o]);

  AnnotationBodyChart retirer(int index) {
    if (index < 0 || index >= objets.length) return this;
    return AnnotationBodyChart([...objets]..removeAt(index));
  }

  AnnotationBodyChart vider() => const AnnotationBodyChart();

  Map<String, Object?> toJson() => {
        'version': version,
        'objets': [for (final o in objets) o.toJson()],
      };

  /// Lecture tolérante : les objets invalides sont ignorés, un document
  /// illisible donne null (champ sans annotation).
  static AnnotationBodyChart? fromJson(Object? json) {
    if (json is! Map) return null;
    final liste = json['objets'];
    if (liste is! List) return null;
    return AnnotationBodyChart([
      for (final o in liste) ?ObjetAnnotation.fromJson(o),
    ]);
  }

  // ── Tracé ─────────────────────────────────────────────────────────────────

  /// Ajoute le point (x, y) à un tracé en cours si il s'écarte assez du
  /// précédent ; arrondi à 4 décimales. Retourne la liste mise à jour.
  static List<double> ajouterPoint(List<double> points, double x, double y) {
    final px = _arrondir(x.clamp(0.0, 1.0));
    final py = _arrondir(y.clamp(0.0, 1.0));
    if (points.length >= 2) {
      final dx = px - points[points.length - 2];
      final dy = py - points[points.length - 1];
      if (math.sqrt(dx * dx + dy * dy) < ecartMinPoint) return points;
    }
    return [...points, px, py];
  }

  static double _arrondir(double v) => (v * 10000).roundToDouble() / 10000;

  /// Simplification de Ramer-Douglas-Peucker d'un tracé terminé. Les extrémités
  /// sont toujours conservées.
  static List<double> simplifier(List<double> points,
      {double tolerance = toleranceSimplification}) {
    final n = points.length ~/ 2;
    if (n <= 2) return points;
    final garde = List<bool>.filled(n, false)
      ..[0] = true
      ..[n - 1] = true;
    final pile = <(int, int)>[(0, n - 1)];
    while (pile.isNotEmpty) {
      final (a, b) = pile.removeLast();
      var maxDist = 0.0;
      var index = -1;
      for (var i = a + 1; i < b; i++) {
        final d = _distanceSegment(
            points[2 * i], points[2 * i + 1], points[2 * a], points[2 * a + 1],
            points[2 * b], points[2 * b + 1]);
        if (d > maxDist) {
          maxDist = d;
          index = i;
        }
      }
      if (index >= 0 && maxDist > tolerance) {
        garde[index] = true;
        pile
          ..add((a, index))
          ..add((index, b));
      }
    }
    return [
      for (var i = 0; i < n; i++)
        if (garde[i]) ...[points[2 * i], points[2 * i + 1]],
    ];
  }

  // ── Gomme ─────────────────────────────────────────────────────────────────

  /// Index de l'objet le plus proche de ([x], [y]) (coordonnées 0–1), ou null
  /// si aucun n'est dans la tolérance. Les distances sont mesurées en pixels
  /// du fond ([largeur] × [hauteur]) ; [tolerancePx] est exprimée dans la même
  /// unité (à diviser par le zoom par l'appelant : tolérance constante à
  /// l'écran). Un tampon est atteint jusqu'à son bord.
  int? objetLePlusProche(double x, double y,
      {required double largeur,
      required double hauteur,
      required double tolerancePx}) {
    final px = x * largeur;
    final py = y * hauteur;
    final petitCote = math.min(largeur, hauteur);
    int? meilleur;
    var meilleureDistance = double.infinity;
    for (var i = 0; i < objets.length; i++) {
      final o = objets[i];
      double d;
      switch (o) {
        case TamponAnnotation t:
          final rayon = TaillesAnnotation.tampon[t.taille] * petitCote / 2;
          d = math.max(
              0,
              math.sqrt(math.pow(t.x * largeur - px, 2) +
                      math.pow(t.y * hauteur - py, 2)) -
                  rayon);
        case TraitAnnotation t:
          final demi = TaillesAnnotation.trait[t.taille] * petitCote / 2;
          d = double.infinity;
          if (t.nbPoints == 1) {
            d = math.sqrt(math.pow(t.points[0] * largeur - px, 2) +
                math.pow(t.points[1] * hauteur - py, 2));
          }
          for (var k = 0; k + 1 < t.nbPoints; k++) {
            d = math.min(
                d,
                _distanceSegment(
                    px,
                    py,
                    t.points[2 * k] * largeur,
                    t.points[2 * k + 1] * hauteur,
                    t.points[2 * k + 2] * largeur,
                    t.points[2 * k + 3] * hauteur));
          }
          d = math.max(0, d - demi);
      }
      // À distance égale, l'objet le plus récent (dessiné au-dessus) l'emporte.
      if (d <= tolerancePx && d <= meilleureDistance) {
        meilleureDistance = d;
        meilleur = i;
      }
    }
    return meilleur;
  }

  static double _distanceSegment(
      double px, double py, double ax, double ay, double bx, double by) {
    final dx = bx - ax;
    final dy = by - ay;
    final longueur2 = dx * dx + dy * dy;
    if (longueur2 == 0) {
      return math.sqrt((px - ax) * (px - ax) + (py - ay) * (py - ay));
    }
    final t = (((px - ax) * dx + (py - ay) * dy) / longueur2).clamp(0.0, 1.0);
    final cx = ax + t * dx;
    final cy = ay + t * dy;
    return math.sqrt((px - cx) * (px - cx) + (py - cy) * (py - cy));
  }
}
