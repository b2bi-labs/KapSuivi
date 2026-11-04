import 'package:flutter/material.dart';

/// Choix **compact** : libellé à gauche, **bouton segmenté** aligné à droite
/// sur la même ligne (réduit si la place manque). Partagé par les questions à
/// options des scores et les champs à choix des modèles de bilan.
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

  @override
  Widget build(BuildContext context) {
    final style = Theme.of(context).textTheme.titleSmall;
    // Libellé vide (ex. case de tableau) : on n'occupe pas d'espace à gauche,
    // le bouton segmenté prend toute la largeur.
    final sansLibelle = libelle.isEmpty && suffixeLibelle == null;
    return LayoutBuilder(
      builder: (context, constraints) => Row(
        children: [
          if (!sansLibelle)
            Expanded(
              child: Row(
                children: [
                  Flexible(child: Text(libelle, style: style)),
                  if (suffixeLibelle != null) ...[
                    const SizedBox(width: 6),
                    suffixeLibelle!,
                  ],
                ],
              ),
            ),
          if (!sansLibelle) const SizedBox(width: 12),
          ConstrainedBox(
            constraints: BoxConstraints(
                maxWidth:
                    constraints.maxWidth * (sansLibelle ? 1.0 : 0.7)),
            child: FittedBox(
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
            ),
          ),
        ],
      ),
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
