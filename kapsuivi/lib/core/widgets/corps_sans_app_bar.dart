import 'package:flutter/material.dart';
import '../theme/app_colors.dart';

/// Corps d'un écran racine **sans AppBar** (écran large, voir
/// `estEcranLarge`) : une fine bande `primary` en haut ([hauteurBande]) pour
/// garder un repère visuel avec le rail de navigation, puis [child].
///
/// La bande se prolonge sous la barre d'état éventuelle (encoche, iOS), qui
/// n'empiète donc jamais sur le contenu.
class CorpsSansAppBar extends StatelessWidget {
  const CorpsSansAppBar({super.key, required this.child});

  final Widget child;

  /// Hauteur de la bande, hors barre d'état.
  static const double hauteurBande = 15;

  @override
  Widget build(BuildContext context) {
    final barreEtat = MediaQuery.paddingOf(context).top;
    return Column(
      children: [
        Container(height: barreEtat + hauteurBande, color: AppColors.primary),
        Expanded(
          // La barre d'état est déjà couverte par la bande.
          child: MediaQuery.removePadding(
            context: context,
            removeTop: true,
            child: child,
          ),
        ),
      ],
    );
  }
}
