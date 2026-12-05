import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';

/// Puce à bascule d'un critère de filtre (statut, tag) : pastille de couleur
/// et nom. Non sélectionnée, elle est nettement grisée ; sélectionnée, elle
/// reprend la couleur du critère (même rendu que les tags du bilan).
class PuceChoixFiltre extends StatelessWidget {
  const PuceChoixFiltre({
    super.key,
    required this.libelle,
    required this.couleur,
    required this.selectionne,
    required this.onChanged,
  });

  final String libelle;
  final Color couleur;
  final bool selectionne;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    return FilterChip(
      label: Text(
        libelle,
        style: TextStyle(
          color: selectionne ? AppColors.textPrimaryLight : Colors.grey.shade600,
          fontWeight: selectionne ? FontWeight.w600 : FontWeight.normal,
        ),
      ),
      selected: selectionne,
      showCheckmark: false,
      backgroundColor: Colors.grey.shade100,
      avatar: CircleAvatar(
          backgroundColor: selectionne ? couleur : Colors.grey.shade400,
          radius: 8),
      selectedColor: couleur.withValues(alpha: 0.2),
      side: BorderSide(color: selectionne ? couleur : Colors.grey.shade300),
      onSelected: onChanged,
    );
  }
}
