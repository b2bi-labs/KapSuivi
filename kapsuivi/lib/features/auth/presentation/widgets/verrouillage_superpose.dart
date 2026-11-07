import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/auth_provider.dart';
import '../screens/lock_screen.dart';

/// Affiche l'écran de verrouillage **par-dessus** l'application une fois la
/// session ouverte, au lieu de quitter l'écran courant.
///
/// L'application (navigation, formulaires, brouillons non sauvegardés, défilement)
/// reste montée mais **masquée, inerte et sans focus** tant qu'elle est
/// verrouillée ; au déverrouillage on retrouve exactement l'activité en cours.
/// Avant la première authentification (lancement), le verrouillage reste la
/// route `/lock` du routeur.
class VerrouillageSuperpose extends ConsumerWidget {
  const VerrouillageSuperpose({super.key, required this.child});

  /// Application (le `Navigator` du routeur).
  final Widget? child;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final auth = ref.watch(authNotifierProvider);
    final verrouille = auth.sessionOuverte && !auth.isAuthenticated;

    return Stack(
      fit: StackFit.expand,
      children: [
        // Même position dans l'arbre qu'on soit verrouillé ou non : l'état de
        // l'application est conservé.
        TickerMode(
          enabled: !verrouille,
          child: ExcludeFocus(
            excluding: verrouille,
            child: Offstage(
              offstage: verrouille,
              child: child ?? const SizedBox.shrink(),
            ),
          ),
        ),
        if (verrouille) const _CoucheVerrouillage(),
      ],
    );
  }
}

/// Écran de verrouillage dans son propre `Overlay` : l'application est
/// masquée, et le `Navigator` du routeur n'est pas disponible à ce niveau
/// (infobulles, etc., ont besoin d'un `Overlay`).
class _CoucheVerrouillage extends StatefulWidget {
  const _CoucheVerrouillage();

  @override
  State<_CoucheVerrouillage> createState() => _CoucheVerrouillageState();
}

class _CoucheVerrouillageState extends State<_CoucheVerrouillage> {
  late final OverlayEntry _entree = OverlayEntry(
    builder: (_) => const LockScreen(enSuperposition: true),
  );

  @override
  void dispose() {
    _entree.remove();
    _entree.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FocusScope(
      autofocus: true,
      child: Overlay(initialEntries: [_entree]),
    );
  }
}
