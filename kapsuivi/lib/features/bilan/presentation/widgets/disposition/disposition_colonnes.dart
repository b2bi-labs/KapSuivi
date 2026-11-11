import 'package:flutter/material.dart';
import '../../../../../core/theme/app_colors.dart';
import '../../../data/models/template_definition.dart';

/// **Mise en page** d'un bloc colonnes, partagée par l'éditeur de modèle et la
/// réalisation (design §10.7) : 2 à 4 colonnes de largeurs égales séparées par
/// des filets, **empilées sous 600 px** (R2.50). Le contenu de chaque colonne
/// est fourni par [colonne].
class DispositionColonnes extends StatelessWidget {
  const DispositionColonnes({
    super.key,
    required this.colonnes,
    required this.colonne,
  });

  /// Seuil d'empilement des colonnes (px).
  static const double seuilEmpilement = 600;

  final ColonnesModele colonnes;

  /// Contenu de la colonne [i].
  final Widget Function(BuildContext context, int i) colonne;

  @override
  Widget build(BuildContext context) {
    // Filet gauche sur chaque colonne sauf la première (remplace un
    // VerticalDivider sous IntrinsicHeight, incompatible avec le LayoutBuilder
    // de l'échelle).
    Widget cadree(int i, {bool filet = false}) {
      return Container(
        padding: EdgeInsets.only(left: filet ? 8 : 0),
        decoration: filet
            ? const BoxDecoration(
                border: Border(
                    left: BorderSide(color: Color(0x22000000), width: 1)))
            : null,
        child: colonne(context, i),
      );
    }

    final disposition = LayoutBuilder(builder: (context, constraints) {
      final empile = constraints.maxWidth < seuilEmpilement;
      if (empile) {
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [for (var i = 0; i < colonnes.nbColonnes; i++) cadree(i)],
        );
      }
      return Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          for (var i = 0; i < colonnes.nbColonnes; i++)
            Expanded(child: cadree(i, filet: i > 0)),
        ],
      );
    });

    // Titre facultatif, même présentation que celui d'un tableau.
    if (colonnes.titre.isEmpty) return disposition;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.only(bottom: 6),
          child: Text(colonnes.titre,
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  color: AppColors.primary, fontWeight: FontWeight.w600)),
        ),
        disposition,
      ],
    );
  }
}
