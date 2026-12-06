import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors.dart';

/// Carte de l'onglet Mémo : en-tête **dual-tone** (icône + titre dans la couleur
/// du domaine sur un fond teinté) puis contenu. Cliquable si [onTap] est fourni.
/// Même présentation que les blocs de la fiche patient.
class CarteMemo extends StatelessWidget {
  const CarteMemo({
    super.key,
    required this.titre,
    required this.icone,
    required this.couleur,
    required this.child,
    this.onTap,
    this.action,
  });

  final String titre;
  final IconData icone;
  final Color couleur;
  final Widget child;
  final VoidCallback? onTap;

  /// Widget placé à droite de l'en-tête (icône « modifier », chevron…).
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    final sombre = Theme.of(context).brightness == Brightness.dark;
    final contenu = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
          decoration: BoxDecoration(
            color: couleur.withValues(alpha: sombre ? 0.15 : 0.08),
            borderRadius:
                const BorderRadius.vertical(top: Radius.circular(15)),
          ),
          child: Row(
            children: [
              Icon(icone, size: 20, color: couleur),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  titre,
                  style: TextStyle(
                    color: couleur,
                    fontWeight: FontWeight.w600,
                    fontSize: 13,
                    letterSpacing: 0.5,
                  ),
                ),
              ),
              ?action,
            ],
          ),
        ),
        Padding(padding: const EdgeInsets.all(12), child: child),
      ],
    );

    return Container(
      decoration: BoxDecoration(
        color: sombre ? AppColors.cardDark : AppColors.cardLight,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: sombre
              ? Colors.white.withValues(alpha: 0.07)
              : couleur.withValues(alpha: 0.2),
        ),
      ),
      clipBehavior: Clip.antiAlias,
      child: onTap == null
          ? contenu
          : Material(
              type: MaterialType.transparency,
              child: InkWell(
                onTap: onTap,
                mouseCursor: SystemMouseCursors.click,
                child: contenu,
              ),
            ),
    );
  }
}

/// Texte secondaire discret (invites, mentions de date).
TextStyle? styleDiscret(BuildContext context) =>
    Theme.of(context).textTheme.bodySmall?.copyWith(
          color: Theme.of(context).brightness == Brightness.dark
              ? AppColors.textSecondaryDark
              : AppColors.textSecondaryLight,
        );
