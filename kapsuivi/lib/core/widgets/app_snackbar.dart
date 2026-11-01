import 'package:flutter/material.dart';
import '../theme/app_colors.dart';

/// Nature d'un message de retour : détermine la couleur et l'icône.
enum TypeMessage {
  /// Action réussie (enregistrement, création…) : vert.
  succes,

  /// Échec ou saisie invalide : rouge (couleur d'erreur du thème).
  erreur,

  /// Information neutre (copie dans le presse-papier…) : couleur neutre.
  info,
}

/// Affiche un SnackBar au design unifié de l'application : **flottant**, coins
/// arrondis, couleur et icône selon le [type] (voir `.kiro/steering/design.md`).
///
/// Prend un [ScaffoldMessengerState] (et non un `BuildContext`) pour pouvoir
/// être appelé après la fermeture d'un modal : capturer
/// `ScaffoldMessenger.of(context)` avant l'opération asynchrone.
void showAppSnackBar(
  ScaffoldMessengerState messenger,
  String message, {
  TypeMessage type = TypeMessage.info,
  Duration duration = const Duration(seconds: 3),
}) {
  final (Color fond, IconData icone) = switch (type) {
    TypeMessage.succes => (AppColors.success, Icons.check_circle_outline),
    TypeMessage.erreur => (AppColors.error, Icons.error_outline),
    TypeMessage.info => (const Color(0xFF1E3137), Icons.info_outline),
  };
  messenger
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(
        behavior: SnackBarBehavior.floating,
        backgroundColor: fond,
        duration: duration,
        content: Row(
          children: [
            Icon(icone, color: Colors.white, size: 20),
            const SizedBox(width: 12),
            Expanded(
              child: Text(message, style: const TextStyle(color: Colors.white)),
            ),
          ],
        ),
      ),
    );
}
