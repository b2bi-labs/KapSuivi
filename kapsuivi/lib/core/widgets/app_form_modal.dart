import 'dart:io' show Platform;
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';

/// True sur les plateformes desktop (fenêtre large, souris).
bool get _isDesktop =>
    !kIsWeb && (Platform.isWindows || Platform.isLinux || Platform.isMacOS);

/// Affiche un formulaire modal adapté à la plateforme, avec une présentation
/// unifiée (header + corps scrollable) :
///
/// - **Desktop** (Windows/macOS/Linux) : popup modal **centré** (`Dialog`),
///   largeur contrainte, hauteur ajustée au contenu (max 90 % de l'écran).
/// - **Mobile** (Android/iOS) : **bottom sheet** modal avec poignée.
///
/// Le [body] fournit uniquement le **contenu** du formulaire (champs, boutons
/// d'action…). Le header (titre + bouton fermer), le défilement et le padding
/// clavier sont gérés ici. Fermer avec `Navigator.pop(context)` (valeur [T]
/// optionnelle).
Future<T?> showAppFormModal<T>({
  required BuildContext context,
  required String title,
  required WidgetBuilder body,
  double maxWidth = 520,
}) {
  if (_isDesktop) {
    return showDialog<T>(
      context: context,
      barrierDismissible: true,
      builder: (ctx) {
        final maxHeight = MediaQuery.of(ctx).size.height * 0.9;
        return Dialog(
          clipBehavior: Clip.antiAlias,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          child: ConstrainedBox(
            constraints: BoxConstraints(maxWidth: maxWidth, maxHeight: maxHeight),
            child: _FormModalContent(title: title, body: body),
          ),
        );
      },
    );
  }

  return showModalBottomSheet<T>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
    ),
    builder: (ctx) => _FormModalContent(
      title: title,
      body: body,
      showHandle: true,
    ),
  );
}

/// Présentation commune : poignée (optionnelle) + header + corps scrollable.
class _FormModalContent extends StatelessWidget {
  const _FormModalContent({
    required this.title,
    required this.body,
    this.showHandle = false,
  });

  final String title;
  final WidgetBuilder body;
  final bool showHandle;

  @override
  Widget build(BuildContext context) {
    final viewInsets = MediaQuery.of(context).viewInsets.bottom;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (showHandle) ...[
          const SizedBox(height: 8),
          Container(
            width: 40,
            height: 4,
            decoration: BoxDecoration(
              color: Colors.grey,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
        ],
        // Header : titre + bouton fermer
        Padding(
          padding: const EdgeInsets.fromLTRB(24, 16, 12, 0),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  title,
                  style: Theme.of(context).textTheme.titleLarge,
                ),
              ),
              IconButton(
                icon: const Icon(Icons.close),
                tooltip: 'Fermer',
                onPressed: () => Navigator.pop(context),
              ),
            ],
          ),
        ),
        const Divider(height: 16),
        // Corps scrollable
        Flexible(
          child: SingleChildScrollView(
            padding: EdgeInsets.fromLTRB(24, 4, 24, viewInsets + 24),
            child: body(context),
          ),
        ),
      ],
    );
  }
}
