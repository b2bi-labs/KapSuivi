import 'package:flutter/material.dart';
import '../../../data/models/repartition_colonnes.dart';
import '../../../data/models/template_definition.dart';

/// Mesure des largeurs `(min, pref)` des colonnes d'un **tableau** (R2.42b,
/// design §9.6.2), qui alimentent [repartirColonnes].
///
/// La mesure ne dépend que de la **définition** du tableau (types de cases,
/// textes fixes, libellés d'options, unités) et du `TextScaler` du système :
/// jamais des valeurs saisies ni de l'état d'interaction (R2.42d). Les textes
/// sont mesurés avec `TextPainter` et le style réel du rendu.
///
/// Les valeurs par type sont des **propositions à valider à l'usage** (tablette
/// portrait / paysage, Windows) : elles sont toutes regroupées ici.
abstract final class MesureColonnes {
  /// Largeur minimale d'une colonne (R2.42b) : dimensionnée pour l'en-tête
  /// d'actions d'une case (poignée + Modifier + Dupliquer, R2.42e).
  static const double plancher = 120;

  /// Plafond de la largeur préférée : un texte long ne monopolise pas la ligne.
  static const double plafond = 320;

  /// Remplissage horizontal d'une case, des deux côtés (2 × 10 px) : voir
  /// `_ApercuTableau` (marge de cellule + contour + remplissage du contenu).
  static const double remplissageCase = 20;

  /// Largeur d'un contrôle de choix (radio, case à cocher) devant son libellé.
  static const double controleChoix = 40;

  /// Flèche + remplissage d'une liste déroulante, ajoutés à l'option la plus
  /// longue.
  static const double flecheListe = 40;

  // Largeurs de contenu par type (min, pref).
  static const LargeurColonne texteCourt = (min: 160, pref: 200);
  static const LargeurColonne mesure = (min: 130, pref: 130);
  static const LargeurColonne echelle = (min: 160, pref: 240);

  /// Remplissage d'un segment du bouton segmenté (libellé + bouton, 2 × 24 px)
  /// et trait de séparation entre segments : voir `ChoixCompact`.
  static const double remplissageSegment = 48;
  static const double separateurSegment = 1;

  /// Mesure chaque colonne de [tableau] (une entrée par colonne).
  static List<LargeurColonne> mesurer(
    TableauModele tableau, {
    required TextTheme textTheme,
    required TextScaler textScaler,
  }) {
    final m = _Metriques(textTheme, textScaler);
    return [
      for (var c = 0; c < tableau.nbColonnes; c++)
        _colonne([
          for (var l = 0; l < tableau.nbLignes; l++)
            if (tableau.cases[l][c] case final element?) m.element(element),
        ]),
    ];
  }

  /// Largeurs de la colonne à partir de celles du contenu de ses cases (une
  /// case vide ne compte que par le plancher).
  static LargeurColonne _colonne(List<LargeurColonne?> contenus) {
    final presents = [
      for (final c in contenus) ?c,
    ];
    if (presents.isEmpty) return (min: plancher, pref: plancher);
    var min = 0.0, pref = 0.0;
    for (final c in presents) {
      if (c.min > min) min = c.min;
      if (c.pref > pref) pref = c.pref;
    }
    final colMin = _max(plancher, min + remplissageCase);
    final colPref = _max(colMin, _min(plafond, pref + remplissageCase));
    return (min: colMin, pref: colPref);
  }

  static double _max(double a, double b) => a > b ? a : b;
  static double _min(double a, double b) => a < b ? a : b;
}

/// Mesures de texte et de contenu avec le thème et l'échelle de texte donnés.
class _Metriques {
  _Metriques(TextTheme t, this._scaler)
      : _corps = t.bodyMedium ?? const TextStyle(),
        _option = t.bodyLarge ?? const TextStyle(),
        _segment = t.labelLarge ?? const TextStyle();

  final TextScaler _scaler;
  final TextStyle _corps;
  final TextStyle _option;
  final TextStyle _segment;

  /// Largeur d'un texte sur une ligne (la plus longue ligne s'il en contient).
  double _largeur(String texte, TextStyle style) {
    if (texte.isEmpty) return 0;
    final p = TextPainter(
      text: TextSpan(text: texte, style: style),
      textDirection: TextDirection.ltr,
      textScaler: _scaler,
    )..layout();
    final w = p.width;
    p.dispose();
    return w;
  }

  /// Largeur du plus long mot (plus petite largeur sans couper un mot).
  double _plusLongMot(String texte, TextStyle style) {
    var max = 0.0;
    for (final mot in texte.split(RegExp(r'\s+'))) {
      final w = _largeur(mot, style);
      if (w > max) max = w;
    }
    return max;
  }

  LargeurColonne? element(ElementModele e) => switch (e) {
        TexteModele t => _texte(t),
        ChampModele c => _champ(c),
        // Bloc, tableau et colonnes sont refusés en case (R2.36).
        _ => null,
      };

  LargeurColonne? _texte(TexteModele t) {
    if (t.contenu.trim().isEmpty) return null;
    final style = _corps.copyWith(
      fontWeight: t.gras ? FontWeight.w700 : null,
      fontStyle: t.italique ? FontStyle.italic : null,
    );
    return (
      min: _plusLongMot(t.contenu, style),
      pref: _largeur(t.contenu, style),
    );
  }

  LargeurColonne _champ(ChampModele c) {
    final base = switch (c.type) {
      TypeChamp.mesure => MesureColonnes.mesure,
      TypeChamp.echelle => MesureColonnes.echelle,
      TypeChamp.listeDeroulante => _liste(c),
      TypeChamp.choixUnique || TypeChamp.choixMultiple => _choix(c),
      // Texte court, et types non admis en case (données anciennes).
      _ => MesureColonnes.texteCourt,
    };
    // Le champ de précision d'un choix compte comme un texte court (R2.42b).
    if (c.precision && c.type != TypeChamp.mesure) {
      return (
        min: _max(base.min, MesureColonnes.texteCourt.min),
        pref: _max(base.pref, MesureColonnes.texteCourt.pref),
      );
    }
    return base;
  }

  /// Liste déroulante : 160 minimum, option la plus longue + flèche au mieux.
  LargeurColonne _liste(ChampModele c) {
    final plusLarge = _plusLargeOption(c);
    final pref = plusLarge + MesureColonnes.flecheListe;
    return (
      min: MesureColonnes.texteCourt.min,
      pref: _max(MesureColonnes.texteCourt.min, pref),
    );
  }

  /// Choix unique / multiple : liste verticale de contrôles + libellés, ou
  /// bouton segmenté en compact (qui ne passe pas à la ligne).
  LargeurColonne _choix(ChampModele c) {
    if (c.compact) {
      var largeur = 0.0;
      final options = c.options;
      for (final o in options) {
        largeur += _largeur(o.libelle, _segment) +
            MesureColonnes.remplissageSegment +
            MesureColonnes.separateurSegment;
      }
      return (min: largeur, pref: largeur);
    }
    var min = 0.0;
    for (final o in c.options) {
      final mot = _plusLongMot(o.libelle, _option);
      if (mot > min) min = mot;
    }
    return (
      min: min + MesureColonnes.controleChoix,
      pref: _plusLargeOption(c) + MesureColonnes.controleChoix,
    );
  }

  double _plusLargeOption(ChampModele c) {
    var max = 0.0;
    for (final o in c.options) {
      final w = _largeur(o.libelle, _option);
      if (w > max) max = w;
    }
    return max;
  }

  static double _max(double a, double b) => a > b ? a : b;
}
