import 'dart:math' as math;

/// Modèle métier de l'**échelle** (champ `echelle`, R3.12–R3.26, design §9.6.4).
/// Dart pur, testable isolément. Les paramètres sont stockés dans
/// `ChampModele.params` : `{ unite?, min, max, pas, plages: [...] }`.

/// Une **plage de couleur** de l'échelle : couvre `[debut ; debut_suivant[`
/// (la dernière jusqu'au maximum inclus). Le `debut` de la première plage vaut
/// le minimum de l'échelle (R3.14).
class PlageEchelle {
  const PlageEchelle({
    required this.debut,
    required this.couleur,
    this.libelle,
  });

  /// Valeur de grille où commence la plage.
  final double debut;

  /// Couleur ARGB (palette des tags, R3.15).
  final int couleur;

  /// Libellé court facultatif (ex. « Léger »).
  final String? libelle;

  factory PlageEchelle.fromJson(Map<String, dynamic> json) => PlageEchelle(
        debut: (json['debut'] as num).toDouble(),
        couleur: (json['couleur'] as num).toInt(),
        libelle: (json['libelle'] as String?)?.trim().isEmpty ?? true
            ? null
            : (json['libelle'] as String).trim(),
      );

  Map<String, Object?> toJson() => {
        'debut': debut,
        'couleur': couleur,
        if (libelle != null && libelle!.isNotEmpty) 'libelle': libelle,
      };

  PlageEchelle copyWith({double? debut, int? couleur, String? libelle}) =>
      PlageEchelle(
        debut: debut ?? this.debut,
        couleur: couleur ?? this.couleur,
        libelle: libelle ?? this.libelle,
      );
}

/// Motif d'invalidité d'une échelle (bloque l'enregistrement du champ, R3.12).
enum ErreurEchelle {
  minMax('Le minimum doit être inférieur au maximum.'),
  pas('Le pas doit être strictement positif.'),
  multiple('L\'écart (maximum − minimum) doit être un multiple entier du pas.'),
  tropDIntervalles('L\'échelle ne peut pas dépasser 100 intervalles.'),
  plages('Les plages de couleur doivent être contiguës et dans l\'intervalle.');

  const ErreurEchelle(this.message);
  final String message;
}

/// Grille des valeurs d'une échelle : `min + k × pas`, `k` entier de 0 à
/// [nbIntervalles]. Toute l'arithmétique passe par des **indices entiers**
/// pour éviter les erreurs de virgule flottante avec des pas décimaux (0,5…).
class GrilleEchelle {
  const GrilleEchelle({required this.min, required this.max, required this.pas});

  final double min;
  final double max;
  final double pas;

  /// Nombre d'intervalles (`(max − min) / pas`, arrondi).
  int get nbIntervalles => ((max - min) / pas).round();

  /// Indice de grille le plus proche de [valeur] (borné à `[0 ; nbIntervalles]`).
  int indice(double valeur) =>
      ((valeur - min) / pas).round().clamp(0, nbIntervalles);

  /// Valeur de grille à l'indice [k] (bornée dans l'intervalle).
  double valeur(int k) => min + k.clamp(0, nbIntervalles) * pas;

  /// Arrondit [v] à la valeur de grille la plus proche, bornée à `[min ; max]`
  /// (R3.18 : saisie clavier).
  double arrondir(double v) => valeur(indice(v));

  /// Vrai si [v] tombe exactement sur une valeur de grille.
  bool surGrille(double v) {
    final k = (v - min) / pas;
    return (k - k.round()).abs() < 1e-9;
  }
}

/// Résultat d'une réduction de plages à de nouveaux paramètres (R3.17) :
/// la nouvelle liste et le nombre de plages supprimées (pour la confirmation).
class RecalagePlages {
  const RecalagePlages(this.plages, this.supprimees);
  final List<PlageEchelle> plages;
  final int supprimees;
}

/// Opérations sur les plages d'une échelle (toutes pures, immuables).
class EchelleOps {
  const EchelleOps._();

  static const int maxIntervalles = 100;
  static const int maxPlages = 5;

  /// Vérifie la cohérence des paramètres et des plages. Null si valide.
  static ErreurEchelle? valider({
    required double min,
    required double max,
    required double pas,
    required List<PlageEchelle> plages,
  }) {
    if (min >= max) return ErreurEchelle.minMax;
    if (pas <= 0) return ErreurEchelle.pas;
    final k = (max - min) / pas;
    if ((k - k.round()).abs() > 1e-9) return ErreurEchelle.multiple;
    if (k.round() > maxIntervalles) return ErreurEchelle.tropDIntervalles;
    if (plages.isNotEmpty) {
      if (plages.length > maxPlages) return ErreurEchelle.plages;
      final grille = GrilleEchelle(min: min, max: max, pas: pas);
      if ((plages.first.debut - min).abs() > 1e-9) return ErreurEchelle.plages;
      for (var i = 0; i < plages.length; i++) {
        final d = plages[i].debut;
        if (!grille.surGrille(d) || d < min || d >= max) {
          return ErreurEchelle.plages;
        }
        if (i > 0 && d <= plages[i - 1].debut) return ErreurEchelle.plages;
      }
    }
    return null;
  }

  /// Plage contenant [valeur] (ou null si aucune plage / valeur hors champ).
  static PlageEchelle? plageDe(List<PlageEchelle> plages, double valeur) {
    PlageEchelle? trouvee;
    for (final p in plages) {
      if (valeur >= p.debut) {
        trouvee = p;
      } else {
        break;
      }
    }
    return trouvee;
  }

  /// Ajoute une plage en **découpant la dernière** à un point de coupure par
  /// défaut (milieu de la dernière plage, aligné sur la grille). Renvoie la
  /// liste inchangée si le maximum de plages est atteint ou s'il n'y a pas de
  /// point de coupure libre.
  static List<PlageEchelle> ajouter(
    List<PlageEchelle> plages, {
    required double min,
    required double max,
    required double pas,
    required int couleur,
  }) {
    final grille = GrilleEchelle(min: min, max: max, pas: pas);
    if (plages.isEmpty) {
      return [PlageEchelle(debut: min, couleur: couleur)];
    }
    if (plages.length >= maxPlages) return plages;
    final finDerniere = max;
    final debutDerniere = plages.last.debut;
    // Milieu aligné sur la grille, strictement entre début et fin.
    final kDebut = grille.indice(debutDerniere);
    final kFin = grille.indice(finDerniere);
    if (kFin - kDebut < 2) return plages; // pas de coupure possible
    final kMilieu = kDebut + (kFin - kDebut) ~/ 2;
    final coupure = grille.valeur(kMilieu);
    return [
      ...plages,
      PlageEchelle(debut: coupure, couleur: couleur),
    ];
  }

  /// Supprime la plage [index] : elle **fusionne dans la précédente** (ou la
  /// suivante si c'est la première). Supprimer la seule plage restante vide la
  /// liste (échelle sans couleur, R3.16).
  static List<PlageEchelle> supprimer(List<PlageEchelle> plages, int index) {
    if (index < 0 || index >= plages.length) return plages;
    if (plages.length == 1) return const [];
    final liste = [...plages]..removeAt(index);
    // La première plage doit toujours commencer au minimum : on recale.
    if (index == 0) {
      liste[0] = liste[0].copyWith(debut: plages.first.debut);
    }
    return liste;
  }

  /// Recale les plages sur de nouveaux [min]/[max]/[pas] (R3.17) : chaque début
  /// est ramené sur la grille ; un début hors `] min ; max [` ou confondu avec
  /// un autre fait disparaître sa plage. La première plage est forcée à [min].
  static RecalagePlages recaler(
    List<PlageEchelle> plages, {
    required double min,
    required double max,
    required double pas,
  }) {
    if (plages.isEmpty) return const RecalagePlages([], 0);
    final grille = GrilleEchelle(min: min, max: max, pas: pas);
    final out = <PlageEchelle>[];
    final debutsVus = <int>{};
    for (var i = 0; i < plages.length; i++) {
      final p = plages[i];
      final cible = i == 0 ? min : grille.arrondir(p.debut);
      final k = grille.indice(cible);
      // La première plage commence au minimum (k = 0) ; les autres doivent
      // être strictement entre min et max, et distinctes.
      if (i == 0) {
        out.add(p.copyWith(debut: min));
        debutsVus.add(0);
        continue;
      }
      if (k <= 0 || k >= grille.nbIntervalles || debutsVus.contains(k)) {
        continue; // plage perdue
      }
      debutsVus.add(k);
      out.add(p.copyWith(debut: grille.valeur(k)));
    }
    return RecalagePlages(out, plages.length - out.length);
  }
}

/// Luminance relative WCAG d'une couleur ARGB (0–1).
double _luminance(int argb) {
  double canal(int c) {
    final s = c / 255.0;
    return s <= 0.03928
        ? s / 12.92
        : math.pow((s + 0.055) / 1.055, 2.4).toDouble();
  }

  final r = (argb >> 16) & 0xFF;
  final g = (argb >> 8) & 0xFF;
  final b = argb & 0xFF;
  return 0.2126 * canal(r) + 0.7152 * canal(g) + 0.0722 * canal(b);
}

double _contraste(int a, int b) {
  final la = _luminance(a) + 0.05;
  final lb = _luminance(b) + 0.05;
  return la > lb ? la / lb : lb / la;
}

int _melanger(int argb, int vers, double t) {
  int c(int shift) {
    final x = (argb >> shift) & 0xFF;
    final y = (vers >> shift) & 0xFF;
    return (x + (y - x) * t).round().clamp(0, 255);
  }

  return (0xFF << 24) | (c(16) << 16) | (c(8) << 8) | c(0);
}

/// Couleur dérivée de [couleur] garantissant un contraste ≥ [ratio] avec
/// [fond] (R3.22) : assombrie (fond clair) ou éclaircie (fond sombre) par pas
/// jusqu'à l'atteindre. Renvoie la couleur telle quelle si déjà suffisante.
int couleurLisible(int couleur, int fond, {double ratio = 3.0}) {
  if (_contraste(couleur, fond) >= ratio) return couleur;
  final vers = _luminance(fond) > 0.5 ? 0xFF000000 : 0xFFFFFFFF;
  var resultat = couleur;
  for (var i = 1; i <= 20; i++) {
    resultat = _melanger(couleur, vers, i / 20);
    if (_contraste(resultat, fond) >= ratio) return resultat;
  }
  return resultat;
}
