import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';

/// Choix **compact** : libellé à gauche, **bouton segmenté** aligné à droite
/// sur la même ligne. Partagé par les questions à options des scores et les
/// champs à choix des modèles de bilan.
///
/// **Mise en page adaptative** : si le libellé (sur une ligne) et le bouton
/// tiennent ensemble, ils partagent la ligne ; sinon le libellé prend toute la
/// ligne du dessus et le bouton passe en dessous, **aligné à droite**. Le bouton
/// n'est réduit (`FittedBox`) qu'en dernier recours, s'il dépasse à lui seul la
/// largeur disponible.
///
/// Convention `design.md` (largeur stable) : l'emplacement de la coche est
/// **toujours réservé** dans le libellé de chaque segment ; non sélectionné,
/// le libellé est centré, l'espace de la coche réparti de part et d'autre ;
/// sélectionné, coche + libellé centrés ensemble.
class ChoixCompact extends StatelessWidget {
  const ChoixCompact({
    super.key,
    required this.libelle,
    required this.options,
    required this.selection,
    required this.multiple,
    this.onChanged,
    this.infobulles,
    this.suffixeLibelle,
  });

  final String libelle;

  /// Widget facultatif placé à la fin du libellé (ex. indicateurs d'attributs).
  final Widget? suffixeLibelle;
  final List<String> options;

  /// Index des options sélectionnées.
  final Set<int> selection;

  /// Sélection multiple (cases) ou unique (re-cliquer désélectionne).
  final bool multiple;

  final ValueChanged<Set<int>>? onChanged;

  /// Infobulle par option (ex. valeur de l'option d'un score), facultatif.
  final List<String?>? infobulles;

  static const double _tailleCoche = 18;
  static const double _espaceCoche = 6;

  /// Espace entre le libellé et le bouton sur une même ligne.
  static const double _espaceHorizontal = 12;

  /// Espace entre le libellé et le bouton quand celui-ci passe dessous.
  static const double _espaceVertical = 6;

  @override
  Widget build(BuildContext context) {
    final style = Theme.of(context).textTheme.titleSmall;
    // Libellé vide (ex. case de tableau) : on n'occupe pas d'espace à gauche,
    // le bouton segmenté prend toute la largeur.
    final sansLibelle = libelle.isEmpty && suffixeLibelle == null;

    final bouton = FittedBox(
      fit: BoxFit.scaleDown,
      alignment: Alignment.centerRight,
      child: SegmentedButton<int>(
        segments: [
          for (var i = 0; i < options.length; i++)
            ButtonSegment(
              value: i,
              label: _label(options[i], selection.contains(i)),
              tooltip: infobulles != null && i < infobulles!.length
                  ? infobulles![i]
                  : null,
            ),
        ],
        selected: selection,
        multiSelectionEnabled: multiple,
        emptySelectionAllowed: true,
        // Coche gérée par _label (emplacement réservé).
        showSelectedIcon: false,
        onSelectionChanged: (s) => onChanged?.call(s),
      ),
    );

    if (sansLibelle) {
      return LayoutBuilder(
        builder: (context, constraints) => Row(
          children: [
            ConstrainedBox(
              constraints: BoxConstraints(maxWidth: constraints.maxWidth),
              child: bouton,
            ),
          ],
        ),
      );
    }

    return _MiseEnPageChoix(
      espaceHorizontal: _espaceHorizontal,
      espaceVertical: _espaceVertical,
      libelle: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Flexible(child: Text(libelle, style: style)),
          if (suffixeLibelle != null) ...[
            const SizedBox(width: 6),
            suffixeLibelle!,
          ],
        ],
      ),
      bouton: bouton,
    );
  }

  static Widget _label(String texte, bool selectionne) => selectionne
      ? Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.check, size: _tailleCoche),
            const SizedBox(width: _espaceCoche),
            Text(texte),
          ],
        )
      : Padding(
          padding: const EdgeInsets.symmetric(
              horizontal: (_tailleCoche + _espaceCoche) / 2),
          child: Text(texte),
        );
}

enum _Emplacement { libelle, bouton }

/// Place un libellé et un bouton : sur une ligne si tout tient (bouton à
/// droite, centrés verticalement), sinon libellé au-dessus et bouton dessous,
/// aligné à droite.
class _MiseEnPageChoix
    extends SlottedMultiChildRenderObjectWidget<_Emplacement, RenderBox> {
  const _MiseEnPageChoix({
    required this.libelle,
    required this.bouton,
    required this.espaceHorizontal,
    required this.espaceVertical,
  });

  final Widget libelle;
  final Widget bouton;
  final double espaceHorizontal;
  final double espaceVertical;

  @override
  Iterable<_Emplacement> get slots => _Emplacement.values;

  @override
  Widget? childForSlot(_Emplacement slot) => switch (slot) {
        _Emplacement.libelle => libelle,
        _Emplacement.bouton => bouton,
      };

  @override
  SlottedContainerRenderObjectMixin<_Emplacement, RenderBox> createRenderObject(
          BuildContext context) =>
      _RenderMiseEnPageChoix(espaceHorizontal, espaceVertical);

  @override
  void updateRenderObject(BuildContext context,
      covariant _RenderMiseEnPageChoix renderObject) {
    renderObject
      ..espaceHorizontal = espaceHorizontal
      ..espaceVertical = espaceVertical;
  }
}

/// Résultat d'une mesure : taille totale, disposition et taille des enfants.
typedef _Mesure = ({
  Size taille,
  bool surUneLigne,
  Size libelle,
  Size bouton,
});

class _RenderMiseEnPageChoix extends RenderBox
    with SlottedContainerRenderObjectMixin<_Emplacement, RenderBox> {
  _RenderMiseEnPageChoix(this._espaceHorizontal, this._espaceVertical);

  double _espaceHorizontal;
  double get espaceHorizontal => _espaceHorizontal;
  set espaceHorizontal(double v) {
    if (v == _espaceHorizontal) return;
    _espaceHorizontal = v;
    markNeedsLayout();
  }

  double _espaceVertical;
  double get espaceVertical => _espaceVertical;
  set espaceVertical(double v) {
    if (v == _espaceVertical) return;
    _espaceVertical = v;
    markNeedsLayout();
  }

  RenderBox get _libelle => childForSlot(_Emplacement.libelle)!;
  RenderBox get _bouton => childForSlot(_Emplacement.bouton)!;

  /// Mesure commune à la mise en page réelle et à la mesure « à sec »
  /// ([mesurer] donne la taille d'un enfant pour des contraintes données).
  _Mesure _calculer(
    BoxConstraints c,
    Size Function(RenderBox, BoxConstraints) mesurer,
  ) {
    // Tailles naturelles (sans contrainte de largeur).
    final boutonNaturel = mesurer(_bouton, const BoxConstraints());
    final libelleNaturel = mesurer(_libelle, const BoxConstraints());

    final largeurMax = c.maxWidth;
    final tient = !largeurMax.isFinite ||
        boutonNaturel.width + espaceHorizontal + libelleNaturel.width <=
            largeurMax;

    if (tient) {
      final largeur = largeurMax.isFinite
          ? largeurMax
          : boutonNaturel.width + espaceHorizontal + libelleNaturel.width;
      final hauteur = math.max(boutonNaturel.height, libelleNaturel.height);
      return (
        taille: c.constrain(Size(largeur, hauteur)),
        surUneLigne: true,
        libelle: libelleNaturel,
        bouton: boutonNaturel,
      );
    }

    // Libellé sur toute la largeur (retour à la ligne possible), bouton dessous
    // (réduit seulement s'il dépasse la largeur à lui seul).
    final libelle = mesurer(_libelle, BoxConstraints(maxWidth: largeurMax));
    final bouton = mesurer(_bouton, BoxConstraints(maxWidth: largeurMax));
    return (
      taille: c.constrain(
          Size(largeurMax, libelle.height + espaceVertical + bouton.height)),
      surUneLigne: false,
      libelle: libelle,
      bouton: bouton,
    );
  }

  @override
  Size computeDryLayout(BoxConstraints constraints) =>
      _calculer(constraints, (e, c) => e.getDryLayout(c)).taille;

  @override
  void performLayout() {
    final m = _calculer(constraints, (e, c) {
      e.layout(c, parentUsesSize: true);
      return e.size;
    });
    size = m.taille;

    // Les enfants doivent finir avec les contraintes de la disposition retenue
    // (la mesure « naturelle » les a laissés à leur taille sans contrainte).
    if (m.surUneLigne) {
      _libelle.layout(BoxConstraints(maxWidth: m.libelle.width),
          parentUsesSize: true);
      _bouton.layout(const BoxConstraints(), parentUsesSize: true);
      _positionner(_libelle, Offset(0, (size.height - _libelle.size.height) / 2));
      _positionner(_bouton,
          Offset(size.width - _bouton.size.width, (size.height - _bouton.size.height) / 2));
    } else {
      _libelle.layout(BoxConstraints(maxWidth: size.width),
          parentUsesSize: true);
      _bouton.layout(BoxConstraints(maxWidth: size.width),
          parentUsesSize: true);
      _positionner(_libelle, Offset.zero);
      _positionner(
          _bouton,
          Offset(size.width - _bouton.size.width,
              _libelle.size.height + espaceVertical));
    }
  }

  void _positionner(RenderBox enfant, Offset offset) =>
      (enfant.parentData! as BoxParentData).offset = offset;

  @override
  double computeMinIntrinsicWidth(double height) => math.max(
      _libelle.getMinIntrinsicWidth(height),
      _bouton.getMinIntrinsicWidth(height));

  @override
  double computeMaxIntrinsicWidth(double height) =>
      _libelle.getMaxIntrinsicWidth(height) +
      espaceHorizontal +
      _bouton.getMaxIntrinsicWidth(height);

  @override
  double computeMinIntrinsicHeight(double width) =>
      getDryLayout(BoxConstraints(maxWidth: width)).height;

  @override
  double computeMaxIntrinsicHeight(double width) =>
      getDryLayout(BoxConstraints(maxWidth: width)).height;

  @override
  void paint(PaintingContext context, Offset offset) {
    for (final enfant in children) {
      context.paintChild(
          enfant, offset + (enfant.parentData! as BoxParentData).offset);
    }
  }

  @override
  bool hitTestChildren(BoxHitTestResult result, {required Offset position}) {
    for (final enfant in children.toList().reversed) {
      final decalage = (enfant.parentData! as BoxParentData).offset;
      final touche = result.addWithPaintOffset(
        offset: decalage,
        position: position,
        hitTest: (r, p) => enfant.hitTest(r, position: p),
      );
      if (touche) return true;
    }
    return false;
  }
}
