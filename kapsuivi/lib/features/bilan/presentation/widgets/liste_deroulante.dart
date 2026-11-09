import 'package:flutter/material.dart';

/// Liste déroulante **tolérante aux libellés longs**, partagée par les champs
/// « liste déroulante » des modèles de bilan et les listes des scores.
///
/// - **Replié** : le choix courant tient sur **une ligne** (points de
///   suspension si besoin) ; le champ occupe toute la largeur disponible
///   (`isExpanded`), ce qui évite le débordement de la ligne.
/// - **Déroulé** : chaque option est affichée **en entier**, sur plusieurs
///   lignes si elle est trop longue (hauteur d'option libre).
class ListeDeroulante<T> extends StatelessWidget {
  const ListeDeroulante({
    super.key,
    required this.options,
    this.valeur,
    this.onChanged,
    this.decoration = const InputDecoration(),
  });

  /// Options : valeur et libellé complet.
  final List<({T valeur, String libelle})> options;

  /// Valeur choisie, ou null.
  final T? valeur;

  final ValueChanged<T?>? onChanged;

  final InputDecoration decoration;

  @override
  Widget build(BuildContext context) {
    return DropdownButtonFormField<T>(
      initialValue: valeur,
      isExpanded: true,
      // Hauteur des options libre : une option longue passe sur plusieurs lignes.
      itemHeight: null,
      decoration: decoration,
      selectedItemBuilder: (_) => [
        for (final o in options)
          Text(o.libelle, maxLines: 1, overflow: TextOverflow.ellipsis),
      ],
      items: [
        for (final o in options)
          DropdownMenuItem<T>(
            value: o.valeur,
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 6),
              child: Text(o.libelle),
            ),
          ),
      ],
      onChanged: onChanged,
    );
  }
}
