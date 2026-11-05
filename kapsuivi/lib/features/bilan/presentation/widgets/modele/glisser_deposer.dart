import 'package:flutter/foundation.dart'
    show defaultTargetPlatform, kIsWeb, TargetPlatform;
import 'package:flutter/material.dart';
import '../../../../../core/theme/app_colors.dart';
import '../../../data/models/template_definition.dart';

/// Glisser-déposer de l'éditeur de modèle (R2.17, R2.18, design §9.6) : une
/// seule mécanique (`Draggable` / `DragTarget`) pour les éléments de la
/// palette et les éléments déjà placés.

/// Donnée transportée pendant un glisser.
sealed class DonneeGlisser {
  const DonneeGlisser();
}

/// Nouvel élément tiré de la palette. Au dépôt, l'écran insère une **copie à
/// uuid neuf** (la donnée peut servir à plusieurs glisser successifs).
class NouvelElement extends DonneeGlisser {
  const NouvelElement(this.element);
  final ElementModele element;
}

/// Élément déjà placé, déplacé par sa poignée.
class ElementExistant extends DonneeGlisser {
  const ElementExistant(this.uuid);
  final String uuid;
}

/// Écran tactile (Android / iOS) : on démarre un glisser par **appui long**
/// pour ne pas confisquer le défilement ; à la souris, immédiatement.
///
/// Basé sur [defaultTargetPlatform] (et non `dart:io` `Platform`) pour être
/// surchargeable en test via `debugDefaultTargetPlatformOverride`.
bool get glisserParAppuiLong =>
    !kIsWeb &&
    (defaultTargetPlatform == TargetPlatform.android ||
        defaultTargetPlatform == TargetPlatform.iOS);

/// Opérations de glisser-déposer fournies par l'écran (qui tient le
/// brouillon).
class ControleurGlisser {
  const ControleurGlisser({
    required this.verifier,
    required this.deposer,
    required this.enGlissement,
    required this.onDebut,
    required this.onFin,
    required this.onDeplacement,
  });

  /// Raison du refus du dépôt de [donnee] à [destination], ou null si valide.
  final RefusInsertion? Function(
      DonneeGlisser donnee, DestinationModele destination) verifier;

  final void Function(DonneeGlisser donnee, DestinationModele destination)
      deposer;

  /// Élément existant en cours de déplacement (affiché estompé), ou null.
  final String? enGlissement;

  final ValueChanged<DonneeGlisser> onDebut;
  final VoidCallback onFin;

  /// Position globale du pointeur (défilement automatique près des bords).
  final ValueChanged<Offset> onDeplacement;
}

/// Source de glisser : [Draggable] (souris) ou [LongPressDraggable]
/// (tactile), ancrée au pointeur, avec un aperçu compact de l'élément.
class SourceGlisser extends StatelessWidget {
  const SourceGlisser({
    super.key,
    required this.donnee,
    required this.icone,
    required this.libelle,
    required this.controleur,
    required this.child,
    this.appuiLong,
    this.onDebut,
  });

  /// Donnée transportée (construite à chaque construction du widget).
  final DonneeGlisser Function() donnee;
  final IconData icone;
  final String libelle;
  final ControleurGlisser controleur;
  final Widget child;

  /// Force le mode (null : selon la plateforme).
  final bool? appuiLong;

  /// Appelé en plus de [ControleurGlisser.onDebut] (ex. fermer le tiroir).
  final VoidCallback? onDebut;

  @override
  Widget build(BuildContext context) {
    // Même objet pour `data`, le contrôleur et le dépôt.
    final d = donnee();
    final feedback = ApercuGlisse(icone: icone, libelle: libelle);

    void debut() {
      controleur.onDebut(d);
      onDebut?.call();
    }

    void fin() => controleur.onFin();
    void maj(DragUpdateDetails details) =>
        controleur.onDeplacement(details.globalPosition);

    return (appuiLong ?? glisserParAppuiLong)
        ? LongPressDraggable<DonneeGlisser>(
            data: d,
            dragAnchorStrategy: pointerDragAnchorStrategy,
            feedback: feedback,
            onDragStarted: debut,
            onDragUpdate: maj,
            onDragEnd: (_) => fin(),
            child: child,
          )
        : Draggable<DonneeGlisser>(
            data: d,
            dragAnchorStrategy: pointerDragAnchorStrategy,
            feedback: feedback,
            onDragStarted: debut,
            onDragUpdate: maj,
            onDragEnd: (_) => fin(),
            child: child,
          );
  }
}

/// Aperçu compact suivant le pointeur pendant un glisser.
class ApercuGlisse extends StatelessWidget {
  const ApercuGlisse({super.key, required this.icone, required this.libelle});

  final IconData icone;
  final String libelle;

  @override
  Widget build(BuildContext context) {
    return Material(
      elevation: 6,
      borderRadius: BorderRadius.circular(12),
      color: Theme.of(context).colorScheme.surface,
      child: Container(
        constraints: const BoxConstraints(maxWidth: 280),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: AppColors.accent, width: 1.5),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icone, size: 18, color: AppColors.primaryDark),
            const SizedBox(width: 8),
            Flexible(
              child: Text(libelle,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontWeight: FontWeight.w600)),
            ),
          ],
        ),
      ),
    );
  }
}

/// Trait matérialisant la position d'insertion : `accent` si le dépôt est
/// valide, rouge s'il est refusé (R2.17).
class IndicateurInsertion extends StatelessWidget {
  const IndicateurInsertion({super.key, required this.valide});

  final bool valide;

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: Container(
        height: 3,
        decoration: BoxDecoration(
          color: valide ? AppColors.accent : AppColors.error,
          borderRadius: BorderRadius.circular(2),
        ),
      ),
    );
  }
}

/// Zone de dépôt « simple » (bloc vide, section vide, fin de section, case de
/// tableau) : une seule destination. [builder] reçoit l'état de survol :
/// null (rien), true (dépôt valide), false (refusé).
class ZoneDepot extends StatelessWidget {
  const ZoneDepot({
    super.key,
    required this.destination,
    required this.controleur,
    required this.builder,
  });

  final DestinationModele destination;
  final ControleurGlisser controleur;
  final Widget Function(BuildContext context, bool? survol) builder;

  @override
  Widget build(BuildContext context) {
    bool valide(DonneeGlisser d) => controleur.verifier(d, destination) == null;
    return DragTarget<DonneeGlisser>(
      // Toujours candidate : un dépôt refusé ici ne doit pas « retomber » sur
      // la cible englobante (ex. l'élément parent, qui l'accepterait avant /
      // après lui) — il est simplement refusé.
      onWillAcceptWithDetails: (_) => true,
      onAcceptWithDetails: (d) {
        if (valide(d.data)) controleur.deposer(d.data, destination);
      },
      builder: (context, candidats, _) => builder(
        context,
        candidats.isEmpty
            ? null
            : candidats.first is DonneeGlisser &&
                valide(candidats.first as DonneeGlisser),
      ),
    );
  }
}
