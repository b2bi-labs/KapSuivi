import 'package:flutter/material.dart';
import '../../../../../core/theme/app_colors.dart';

/// Boutons **« Section précédente » / « Section suivante »** (R2.22, R7.10),
/// affichés au-dessus et en dessous du contenu de la section active.
///
/// Chaque bouton porte le **titre** de la section cible (tronqué) ; il est
/// masqué sur la première / dernière section. Le retour en haut de la nouvelle
/// section est à la charge de l'écran.
class SectionPager extends StatelessWidget {
  const SectionPager({
    super.key,
    this.precedente,
    this.suivante,
    this.onPrecedente,
    this.onSuivante,
  });

  /// Titre de la section précédente, ou null sur la première.
  final String? precedente;

  /// Titre de la section suivante, ou null sur la dernière.
  final String? suivante;

  final VoidCallback? onPrecedente;
  final VoidCallback? onSuivante;

  @override
  Widget build(BuildContext context) {
    if (precedente == null && suivante == null) return const SizedBox.shrink();
    final style = TextButton.styleFrom(foregroundColor: AppColors.primary);
    // Deux moitiés égales : « précédente » calé à gauche, « suivante » calé à
    // droite, sur une ligne de hauteur fixe — position stable d'une section à
    // l'autre, même quand un seul des deux boutons est affiché.
    return SizedBox(
      height: _hauteur,
      child: Row(
        children: [
          Expanded(
            child: Align(
              alignment: Alignment.centerLeft,
              child: precedente == null
                  ? null
                  : Tooltip(
                      message: 'Section précédente',
                      child: TextButton.icon(
                        style: style,
                        onPressed: onPrecedente,
                        icon: const Icon(Icons.chevron_left),
                        label: Text(_titre(precedente!),
                            overflow: TextOverflow.ellipsis),
                      ),
                    ),
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Align(
              alignment: Alignment.centerRight,
              child: suivante == null
                  ? null
                  : Tooltip(
                      message: 'Section suivante',
                      child: TextButton.icon(
                        style: style,
                        iconAlignment: IconAlignment.end,
                        onPressed: onSuivante,
                        icon: const Icon(Icons.chevron_right),
                        label: Text(_titre(suivante!),
                            overflow: TextOverflow.ellipsis),
                      ),
                    ),
            ),
          ),
        ],
      ),
    );
  }

  static const double _hauteur = 48;

  static String _titre(String t) => t.isEmpty ? 'Sans titre' : t;
}
