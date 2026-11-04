import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors.dart';

/// Rappel de sauvegarde des éditeurs en brouillon : au-delà de ce délai sans
/// enregistrement, le bouton **Sauvegarder** pulse.
const Duration delaiRappelSauvegarde = Duration(minutes: 10);

/// Durée écoulée en français, pour « Dernier enregistrement il y a … » :
/// « moins d'une minute », « 1 minute », « 12 minutes », « 1 h », « 1 h 05 ».
String formaterDureeEcoulee(Duration d) {
  final minutes = d.inMinutes;
  if (minutes < 1) return 'moins d\'une minute';
  if (minutes == 1) return '1 minute';
  if (minutes < 60) return '$minutes minutes';
  final h = minutes ~/ 60;
  final m = minutes % 60;
  return m == 0 ? '$h h' : '$h h ${m.toString().padLeft(2, '0')}';
}

/// Bouton **Sauvegarder** de l'AppBar d'un éditeur en brouillon (bouton plein
/// `accent`, grisé tant que rien n'a changé). Quand [rappel] est vrai, il
/// **pulse** doucement pour inviter à enregistrer ; sans animation si le
/// système les a désactivées.
class BoutonSauvegarde extends StatefulWidget {
  const BoutonSauvegarde({
    super.key,
    required this.onPressed,
    this.rappel = false,
  });

  /// Null : bouton grisé (rien à sauvegarder ou sauvegarde en cours).
  final VoidCallback? onPressed;

  /// Pulse le bouton (modifications non enregistrées depuis trop longtemps).
  final bool rappel;

  @override
  State<BoutonSauvegarde> createState() => _BoutonSauvegardeState();
}

class _BoutonSauvegardeState extends State<BoutonSauvegarde>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controleur = AnimationController(
      vsync: this, duration: const Duration(milliseconds: 900));
  late final Animation<double> _courbe =
      CurvedAnimation(parent: _controleur, curve: Curves.easeInOut);

  bool get _pulse => widget.rappel && widget.onPressed != null;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _synchroniser();
  }

  @override
  void didUpdateWidget(covariant BoutonSauvegarde oldWidget) {
    super.didUpdateWidget(oldWidget);
    _synchroniser();
  }

  void _synchroniser() {
    final animer = _pulse && !MediaQuery.disableAnimationsOf(context);
    if (animer && !_controleur.isAnimating) {
      _controleur.repeat(reverse: true);
    } else if (!animer && _controleur.isAnimating) {
      _controleur.stop();
      _controleur.value = 0;
    }
  }

  @override
  void dispose() {
    _controleur.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final bouton = FilledButton.icon(
      style: FilledButton.styleFrom(
        backgroundColor: AppColors.accent,
        foregroundColor: Colors.white,
        disabledBackgroundColor: Colors.white24,
        disabledForegroundColor: Colors.white54,
      ),
      onPressed: widget.onPressed,
      icon: const Icon(Icons.save_outlined),
      label: const Text('Sauvegarder'),
    );
    return AnimatedBuilder(
      animation: _courbe,
      child: bouton,
      builder: (context, child) {
        final t = _courbe.value;
        return Transform.scale(
          scale: 1 + 0.07 * t,
          child: DecoratedBox(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(24),
              boxShadow: [
                if (t > 0)
                  BoxShadow(
                    color: AppColors.accent.withValues(alpha: 0.7 * t),
                    blurRadius: 14 * t,
                    spreadRadius: 3 * t,
                  ),
              ],
            ),
            child: child,
          ),
        );
      },
    );
  }
}
