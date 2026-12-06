import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';

/// Mise en page **en colonnes sans vide** des cartes de l'onglet Mémo
/// (« maçonnerie »).
///
/// Le nombre de colonnes suit la largeur : [largeurColonneMin] au moins chacune,
/// [maxColonnes] au plus (comme les blocs de la fiche patient). Chaque enfant,
/// dans l'ordre de lecture, est **mesuré à la largeur d'une colonne** puis placé
/// dans la colonne **la moins haute à cet instant** (à hauteur égale, la plus à
/// gauche) : la répartition suit les hauteurs **réelles**, pas une estimation.
/// Deux cartes d'une même colonne sont séparées de [espace] exactement.
class ColonnesCartes extends MultiChildRenderObjectWidget {
  const ColonnesCartes({
    super.key,
    super.children,
    this.largeurColonneMin = 360,
    this.maxColonnes = 3,
    this.espace = 12,
  });

  final double largeurColonneMin;
  final int maxColonnes;
  final double espace;

  @override
  RenderObject createRenderObject(BuildContext context) =>
      _RenderColonnesCartes(largeurColonneMin, maxColonnes, espace);

  @override
  void updateRenderObject(
      BuildContext context, _RenderColonnesCartes renderObject) {
    renderObject
      ..largeurColonneMin = largeurColonneMin
      ..maxColonnes = maxColonnes
      ..espace = espace;
  }
}

class _ParentData extends ContainerBoxParentData<RenderBox> {}

class _RenderColonnesCartes extends RenderBox
    with
        ContainerRenderObjectMixin<RenderBox, _ParentData>,
        RenderBoxContainerDefaultsMixin<RenderBox, _ParentData> {
  _RenderColonnesCartes(
      this._largeurColonneMin, this._maxColonnes, this._espace);

  double _largeurColonneMin;
  int _maxColonnes;
  double _espace;

  set largeurColonneMin(double v) {
    if (v == _largeurColonneMin) return;
    _largeurColonneMin = v;
    markNeedsLayout();
  }

  set maxColonnes(int v) {
    if (v == _maxColonnes) return;
    _maxColonnes = v;
    markNeedsLayout();
  }

  set espace(double v) {
    if (v == _espace) return;
    _espace = v;
    markNeedsLayout();
  }

  @override
  void setupParentData(RenderBox child) {
    if (child.parentData is! _ParentData) child.parentData = _ParentData();
  }

  /// Nombre de colonnes pour une largeur donnée.
  int _colonnes(double largeur) =>
      ((largeur + _espace) / (_largeurColonneMin + _espace))
          .floor()
          .clamp(1, _maxColonnes);

  /// Dispose les enfants ; [mesurer] donne la taille d'un enfant à la largeur
  /// d'une colonne (réelle ou à sec). [placer] reçoit chaque enfant et sa
  /// position. Retourne la taille totale.
  Size _disposer(
    BoxConstraints contraintes,
    Size Function(RenderBox enfant, BoxConstraints c) mesurer,
    void Function(RenderBox enfant, Offset position)? placer,
  ) {
    final largeur = contraintes.hasBoundedWidth
        ? contraintes.maxWidth
        : _largeurColonneMin;
    final n = _colonnes(largeur);
    final largeurColonne = (largeur - _espace * (n - 1)) / n;
    final bas = List<double>.filled(n, 0); // bas de chaque colonne
    final vide = List<bool>.filled(n, true);

    var enfant = firstChild;
    while (enfant != null) {
      final taille = mesurer(enfant, BoxConstraints.tightFor(width: largeurColonne));
      var cible = 0;
      for (var c = 1; c < n; c++) {
        if (bas[c] < bas[cible]) cible = c;
      }
      final haut = vide[cible] ? 0.0 : bas[cible] + _espace;
      placer?.call(enfant, Offset(cible * (largeurColonne + _espace), haut));
      bas[cible] = haut + taille.height;
      vide[cible] = false;
      enfant = childAfter(enfant);
    }
    final hauteur = bas.fold<double>(0, (m, b) => b > m ? b : m);
    return contraintes.constrain(Size(largeur, hauteur));
  }

  @override
  Size computeDryLayout(BoxConstraints constraints) => _disposer(
        constraints,
        (e, c) => e.getDryLayout(c),
        null,
      );

  @override
  void performLayout() {
    size = _disposer(
      constraints,
      (e, c) {
        e.layout(c, parentUsesSize: true);
        return e.size;
      },
      (e, position) => (e.parentData! as _ParentData).offset = position,
    );
  }

  @override
  void paint(PaintingContext context, Offset offset) =>
      defaultPaint(context, offset);

  @override
  bool hitTestChildren(BoxHitTestResult result, {required Offset position}) =>
      defaultHitTestChildren(result, position: position);
}
