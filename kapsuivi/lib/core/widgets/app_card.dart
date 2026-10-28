import 'package:flutter/material.dart';

/// Carte cliquable réutilisable de KapSuivi.
///
/// Factorise le patron « [Card] arrondie + zone cliquable dont l'overlay
/// (hover / splash) épouse les coins arrondis ». Sans ce clipping, l'overlay
/// d'un [ListTile] ou d'un [InkWell] interne déborde en rectangle hors des
/// angles de la carte.
///
/// Utilisée pour les listes d'entités (patients, traitements, bilans, tags…).
/// Le [child] est libre : un [ListTile], un [Padding] + contenu, etc.
///
/// - Si [onTap] ou [onLongPress] est fourni, la carte est **cliquable** (InkWell
///   interne clippé au même rayon).
/// - Sinon, la carte est **statique** (pas d'InkWell).
class AppCard extends StatelessWidget {
  const AppCard({
    super.key,
    required this.child,
    this.onTap,
    this.onLongPress,
    this.margin = const EdgeInsets.symmetric(vertical: 4),
    this.borderRadius = 16,
    this.padding,
  });

  final Widget child;
  final VoidCallback? onTap;
  final VoidCallback? onLongPress;
  final EdgeInsetsGeometry margin;

  /// Rayon des coins, aligné par défaut sur le `cardTheme` (16).
  final double borderRadius;

  /// Marge interne optionnelle appliquée autour du [child]. Pour un [ListTile],
  /// laisser `null` (le ListTile gère son propre padding).
  final EdgeInsetsGeometry? padding;

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(borderRadius);
    final content = padding != null ? Padding(padding: padding!, child: child) : child;
    final isInteractive = onTap != null || onLongPress != null;

    return Card(
      margin: margin,
      // Découpe tout overlay interne aux coins arrondis de la carte.
      clipBehavior: Clip.antiAlias,
      child: isInteractive
          ? InkWell(
              borderRadius: radius,
              onTap: onTap,
              onLongPress: onLongPress,
              // Curseur « main » explicite : l'InkWell seul ne le garantit pas
              // de façon fiable sur desktop selon le child (ex. Padding/Column).
              mouseCursor: SystemMouseCursors.click,
              child: content,
            )
          : content,
    );
  }
}
