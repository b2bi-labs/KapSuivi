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
    this.suffixe,
  });

  /// Seuil d'empilement des colonnes (px).
  static const double seuilEmpilement = 600;

  final ColonnesModele colonnes;

  /// Widget placé à la suite du titre (rappel des attributs, boutons) ; sans
  /// effet si le bloc n'a pas de titre.
  final Widget? suffixe;

  /// Contenu de la colonne [i].
  final Widget Function(BuildContext context, int i) colonne;

  @override
  Widget build(BuildContext context) {
    // Les filets sont dessinés par-dessus la rangée (voir [_FiletsColonnes]) :
    // ils couvrent ainsi toute sa hauteur, même quand une colonne grandit. Un
    // VerticalDivider sous IntrinsicHeight est exclu (incompatible avec le
    // LayoutBuilder de l'échelle), et une bordure par colonne s'arrêterait à la
    // hauteur de son propre contenu.
    Widget cadree(int i, {bool filet = false}) {
      return Padding(
        padding: EdgeInsets.only(left: filet ? 8 : 0),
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
      return CustomPaint(
        foregroundPainter: _FiletsColonnes(colonnes.nbColonnes),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            for (var i = 0; i < colonnes.nbColonnes; i++)
              Expanded(child: cadree(i, filet: i > 0)),
          ],
        ),
      );
    });

    // Titre facultatif, même présentation que celui d'un tableau.
    if (colonnes.titre.isEmpty) return disposition;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.only(bottom: 6),
          child: Row(
            children: [
              Flexible(
                child: Text(colonnes.titre,
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        color: AppColors.primary,
                        fontWeight: FontWeight.w600)),
              ),
              if (suffixe case final s?) ...[const SizedBox(width: 8), s],
            ],
          ),
        ),
        disposition,
      ],
    );
  }
}

/// Filets verticaux entre les [nb] colonnes de largeurs égales, sur toute la
/// hauteur de la rangée.
class _FiletsColonnes extends CustomPainter {
  const _FiletsColonnes(this.nb);

  final int nb;

  @override
  void paint(Canvas canvas, Size size) {
    final pinceau = Paint()
      ..color = const Color(0x22000000)
      ..strokeWidth = 1;
    for (var i = 1; i < nb; i++) {
      final x = (size.width * i / nb).floorToDouble() + 0.5;
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), pinceau);
    }
  }

  @override
  bool shouldRepaint(_FiletsColonnes old) => old.nb != nb;
}