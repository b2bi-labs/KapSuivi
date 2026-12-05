import 'dart:io' show Platform;

import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/widgets.dart';

/// Contournement d'un défaut de Flutter sous **Windows** : dès qu'un client
/// d'accessibilité interroge l'application (lecteur d'écran, clavier tactile,
/// outils UI Automation), le survol d'infobulles voisines dans une zone
/// défilante produit des erreurs `Failed to update ui::AXTree, error: N will
/// not be in the tree and is not the new root`, et peut faire planter
/// l'application (flutter/flutter#182444, #193588, #187198 : la greffe
/// sémantique de l'infobulle, `OverlayPortal`, déplace un nœud sans l'envoyer).
///
/// Sous Windows, l'arbre de sémantique est donc retiré ([actif]) : les
/// infobulles restent affichées, mais l'application n'expose plus rien aux
/// outils d'accessibilité Windows. Android, iOS : inchangés.
///
/// **À retirer** quand la version de Flutter utilisée corrige ces défauts
/// (voir `.kiro/steering/tech.md`).
class ContournementAxTree extends StatelessWidget {
  const ContournementAxTree({super.key, required this.child, bool? actif})
      : _actif = actif;

  final Widget child;
  final bool? _actif;

  /// Actif sous Windows seulement (ou forcé, pour les tests).
  bool get actif => _actif ?? (!kIsWeb && Platform.isWindows);

  @override
  Widget build(BuildContext context) =>
      ExcludeSemantics(excluding: actif, child: child);
}
