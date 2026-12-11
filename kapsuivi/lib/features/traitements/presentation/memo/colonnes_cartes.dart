import 'package:flutter/foundation.dart' show listEquals;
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
///
/// [nbColonnes] (parallèle à `children`, 1 par défaut) permet à une carte de
/// s'étendre sur plusieurs colonnes (espace compris) : elle est limitée au
/// nombre de colonnes disponibles (une seule en écran étroit) et placée là où
/// les colonnes qu'elle couvre sont les moins hautes.
class ColonnesCartes extends MultiChildRenderObjectWidget {
  const ColonnesCartes({
    super.key,
    super.children,
    this.largeurColonneMin = 360,
    this.maxColonnes = 3,
    this.espace = 12,
    this.nbColonnes = const [],
  });

  final double largeurColonneMin;
  final int maxColonnes;
  final double espace;
  final List<int> nbColonnes;

  @override
  RenderObject createRenderObject(BuildContext context) =>
      _RenderColonnesCartes(
          largeurColonneMin, maxColonnes, espace, nbColonnes);

  @override
  void updateRenderObject(
      BuildContext context, _RenderColonnesCartes renderObject) {
    renderObject
      ..largeurColonneMin = largeurColonneMin
      ..maxColonnes = maxColonnes
      ..espace = espace
      ..nbColonnes = nbColonnes;
  }
}

class _ParentData extends ContainerBoxParentData<RenderBox> {}

class _RenderColonnesCartes extends RenderBox
    with
        ContainerRenderObjectMixin<RenderBox, _ParentData>,
        RenderBoxContainerDefaultsMixin<RenderBox, _ParentData> {
  _RenderColonnesCartes(this._largeurColonneMin, this._maxColonnes,
      this._espace, this._nbColonnes);

  double _largeurColonneMin;
  int _maxColonnes;
  double _espace;
  List<int> _nbColonnes;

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

  set nbColonnes(List<int> v) {
    if (listEquals(v, _nbColonnes)) return;
    _nbColonnes = v;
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

  /// Dispose les enfants ; [mesurer] donne la taille d'un enfant à sa largeur
  /// (réelle ou à sec). [placer] reçoit chaque enfant et sa position.
  /// Retourne la taille totale.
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
    var index = 0;
    while (enfant != null) {
      final voulu = index < _nbColonnes.length ? _nbColonnes[index] : 1;
      final span = voulu.clamp(1, n);
      final largeurEnfant = span * largeurColonne + (span - 1) * _espace;
      final taille =
          mesurer(enfant, BoxConstraints.tightFor(width: largeurEnfant));
      // Colonne de départ donnant le haut d'arrivée le plus bas possible
      // (à égalité, la plus à gauche).
      var cible = 0;
      var hautCible = double.infinity;
      for (var c = 0; c + span <= n; c++) {
        var h = 0.0;
        for (var k = c; k < c + span; k++) {
          final hk = vide[k] ? 0.0 : bas[k] + _espace;
          if (hk > h) h = hk;
        }
        if (h < hautCible) {
          hautCible = h;
          cible = c;
        }
      }
      placer?.call(
          enfant, Offset(cible * (largeurColonne + _espace), hautCible));
      for (var k = cible; k < cible + span; k++) {
        bas[k] = hautCible + taille.height;
        vide[k] = false;
      }
      enfant = childAfter(enfant);
      index++;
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
