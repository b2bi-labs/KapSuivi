import 'package:flutter/material.dart';
import '../../../../../core/theme/app_colors.dart';

/// **Mise en page** d'un bloc titré, partagée par l'éditeur de modèle et la
/// réalisation d'un bilan (design §10.7). Sans notion d'édition ni de saisie :
/// les enfants arrivent déjà construits.
///
/// Rendu : ligne de titre (chevron de repli, titre, [suffixe], nombre
/// d'éléments si replié) puis, si le bloc est déplié, les enfants regroupés sur
/// un fond de carte (coins arrondis, bordure grise légère).
class DispositionBloc extends StatelessWidget {
  const DispositionBloc({
    super.key,
    required this.titre,
    required this.replie,
    required this.onBasculerRepli,
    required this.nbElements,
    required this.enfants,
    this.suffixe,
    this.vide,
  });

  final String titre;

  /// Widget placé à la suite du titre (rappel des attributs, boutons…).
  final Widget? suffixe;

  final bool replie;
  final VoidCallback onBasculerRepli;

  /// Nombre d'éléments du bloc (affiché quand il est replié).
  final int nbElements;

  /// Enfants déjà construits, dans l'ordre.
  final List<Widget> enfants;

  /// Contenu affiché quand [enfants] est vide (zone de dépôt de l'éditeur).
  final Widget? vide;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(2, 2, 2, 4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              // Zone réduite (30 × 36 px au lieu de 40 × 40), intermédiaire :
              // le chevron ne creuse pas une grande marge à gauche, surtout
              // imbriqué, et reste facile à toucher.
              IconButton(
                tooltip: replie ? 'Déplier' : 'Replier',
                visualDensity: VisualDensity.compact,
                padding: EdgeInsets.zero,
                iconSize: 24,
                constraints:
                    const BoxConstraints(minWidth: 30, minHeight: 36),
                icon: Icon(replie ? Icons.chevron_right : Icons.expand_more,
                    color: AppColors.primary),
                onPressed: onBasculerRepli,
              ),
              const SizedBox(width: 2),
              Expanded(
                child: Row(
                  children: [
                    Flexible(
                      child: Text(
                        titre.isEmpty ? 'Sans titre' : titre,
                        style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            color: AppColors.primary,
                            fontWeight: FontWeight.w600),
                      ),
                    ),
                    if (suffixe case final s?) ...[
                      const SizedBox(width: 8),
                      s,
                    ],
                  ],
                ),
              ),
              if (replie)
                Text(
                  '$nbElements élément${nbElements > 1 ? 's' : ''}',
                  style: TextStyle(color: Colors.grey.shade500, fontSize: 12),
                ),
            ],
          ),
          if (!replie)
            // Le fond (quasi) blanc du bloc est porté par un **Material** (et
            // non un DecoratedBox) : les ListTile / Radio / Checkbox des
            // aperçus peignent alors leur fond et leur ink sur ce Material,
            // sans l'avertissement « ListTile background may be invisible »
            // (qui survient si un conteneur opaque s'intercale entre le
            // ListTile et le Material le plus proche).
            Padding(
              padding: const EdgeInsets.only(left: 2, top: 2),
              child: Material(
                color: Theme.of(context).brightness == Brightness.dark
                    ? AppColors.cardDark
                    : AppColors.cardLight,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                  side: BorderSide(color: Colors.grey.shade200),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(4),
                  child: enfants.isEmpty
                      ? (vide ?? const SizedBox.shrink())
                      : Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: enfants,
                        ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
