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
/// Dans les deux cas, un clic / toucher en dehors du modal (et le glissement
/// vers le bas du bottom sheet) **ne le ferme pas** : seuls la croix du header,
/// un bouton d'action du [body] ou la touche Échap le ferment.
///
/// À utiliser **systématiquement** pour tout contenu modal autre qu'une simple
/// confirmation (`AlertDialog.adaptive`) : ne pas appeler `showDialog` /
/// `showModalBottomSheet` directement.
///
/// Le [body] fournit uniquement le **contenu** du formulaire (champs, boutons
/// d'action…). Le header (titre + bouton fermer), le défilement et le padding
/// clavier sont gérés ici. Fermer avec `Navigator.pop(context)` (valeur [T]
/// optionnelle).
///
/// [scrollable] à `false` pour un contenu qui gère **lui-même** son défilement
/// (assistants : liste `Flexible` + pied de page fixe, grille de choix…). Le
/// [body] reçoit alors une hauteur bornée, sans padding ni `SingleChildScrollView` ;
/// seul le décalage du clavier reste géré ici.
///
/// [pleinEcran] pour un contenu qui occupe **presque tout l'écran** et porte
/// lui-même sa barre de titre et ses boutons (ex. dialogue d'annotation d'un
/// body chart) : ni header, ni défilement, ni limite de largeur ; le [body]
/// reçoit toute la place. Il gère sa fermeture (`PopScope` pour confirmer
/// Échap / retour). [title] et [maxWidth] sont alors ignorés.
Future<T?> showAppFormModal<T>({
  required BuildContext context,
  required String title,
  required WidgetBuilder body,
  double maxWidth = 520,
  bool scrollable = true,
  bool pleinEcran = false,
}) {
  if (pleinEcran) return _afficherPleinEcran<T>(context, body);
  if (_isDesktop) {
    return showDialog<T>(
      context: context,
      // Un clic en dehors ne ferme pas : une saisie en cours ne se perd pas
      // par mégarde. On ferme par la croix, un bouton d'action ou Échap.
      barrierDismissible: false,
      builder: (ctx) {
        final maxHeight = MediaQuery.of(ctx).size.height * 0.9;
        return Dialog(
          clipBehavior: Clip.antiAlias,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          child: ConstrainedBox(
            constraints: BoxConstraints(maxWidth: maxWidth, maxHeight: maxHeight),
            child: _FormModalContent(
              title: title,
              body: body,
              scrollable: scrollable,
            ),
          ),
        );
      },
    );
  }

  return showModalBottomSheet<T>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    // Même règle que sur desktop : ni toucher en dehors, ni glissement vers le
    // bas ne ferment le formulaire (fermeture par la croix ou un bouton).
    isDismissible: false,
    enableDrag: false,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
    ),
    builder: (ctx) => _FormModalContent(
      title: title,
      body: body,
      scrollable: scrollable,
      showHandle: true,
    ),
  );
}

/// Modal quasi plein écran, sans header : le contenu porte ses propres barres.
Future<T?> _afficherPleinEcran<T>(BuildContext context, WidgetBuilder body) {
  if (_isDesktop) {
    return showDialog<T>(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => Dialog(
        insetPadding: const EdgeInsets.all(16),
        clipBehavior: Clip.antiAlias,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        child: SizedBox.expand(child: body(ctx)),
      ),
    );
  }
  return showModalBottomSheet<T>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    isDismissible: false,
    enableDrag: false,
    builder: (ctx) => SizedBox.expand(child: body(ctx)),
  );
}

/// Présentation commune : poignée (optionnelle) + header + corps scrollable.
class _FormModalContent extends StatelessWidget {
  const _FormModalContent({
    required this.title,
    required this.body,
    this.scrollable = true,
    this.showHandle = false,
  });

  final String title;
  final WidgetBuilder body;
  final bool scrollable;
  final bool showHandle;

  @override
  Widget build(BuildContext context) {
    final viewInsets = MediaQuery.of(context).viewInsets.bottom;
    final contenu = Column(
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
        // Corps : défilant par défaut, sinon géré par le contenu.
        Flexible(
          child: scrollable
              ? SingleChildScrollView(
                  padding: EdgeInsets.fromLTRB(24, 4, 24, viewInsets + 24),
                  child: body(context),
                )
              : body(context),
        ),
      ],
    );
    // Contenu non défilant : la place du clavier est réservée ici.
    final corps = scrollable
        ? contenu
        : Padding(padding: EdgeInsets.only(bottom: viewInsets), child: contenu);
    return _IsolerThemesIcones(child: corps);
  }
}

/// `showDialog` / `showModalBottomSheet` capturent les thèmes hérités de
/// l'endroit d'où le modal est ouvert. Ouvert depuis les `actions` d'une
/// AppBar, il hériterait de ses icônes et boutons d'icône blancs (croix
/// invisible sur fond clair). On rétablit ici ceux du thème de l'application.
class _IsolerThemesIcones extends StatelessWidget {
  const _IsolerThemesIcones({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return IconTheme(
      data: Theme.of(context).iconTheme,
      child: IconButtonTheme(
        data: Theme.of(context).iconButtonTheme,
        child: child,
      ),
    );
  }
}
