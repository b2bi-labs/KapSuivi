import 'package:flutter/material.dart';
import '../../../../../core/theme/app_colors.dart';
import '../../../data/models/score_definition.dart';
import 'question_field.dart';

/// Bloc d'un élément dans l'éditeur WYSIWYG d'un score.
///
/// En-tête : poignée de glisser-déposer (à gauche, réordonnancement via le
/// [SliverReorderableList] parent à l'[index] donné), identifiant (ou « Texte »),
/// puis boutons Modifier / Dupliquer à droite. Contenu : rendu du champ, tel
/// qu'il apparaîtra à la saisie.
class QuestionCard extends StatelessWidget {
  const QuestionCard({
    super.key,
    required this.element,
    required this.index,
    required this.onModifier,
    required this.onDupliquer,
  });

  final SousChampScore element;
  final int index;
  final VoidCallback onModifier;
  final VoidCallback onDupliquer;

  @override
  Widget build(BuildContext context) {
    final estTexte = element.type == TypeSousChamp.texte;
    return Card(
      margin: const EdgeInsets.symmetric(vertical: 6),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // ── En-tête ──────────────────────────────────────────────────────
          Container(
            color: AppColors.secondaryLight.withValues(alpha: 0.35),
            padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
            child: Row(
              children: [
                ReorderableDragStartListener(
                  index: index,
                  child: const MouseRegion(
                    cursor: SystemMouseCursors.grab,
                    child: Tooltip(
                      message: 'Glisser pour réorganiser',
                      child: Padding(
                        padding: EdgeInsets.all(8),
                        child: Icon(Icons.drag_indicator,
                            color: AppColors.primaryDark),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 4),
                if (estTexte)
                  const _Etiquette(
                      icone: Icons.notes, texte: 'Texte', mono: false)
                else
                  _Etiquette(
                      icone: _icone(element.type),
                      texte: element.id,
                      mono: true),
                const Spacer(),
                IconButton(
                  tooltip: 'Modifier',
                  visualDensity: VisualDensity.compact,
                  icon: const Icon(Icons.edit_outlined, size: 20),
                  onPressed: onModifier,
                ),
                IconButton(
                  tooltip: 'Dupliquer',
                  visualDensity: VisualDensity.compact,
                  icon: const Icon(Icons.copy_outlined, size: 20),
                  onPressed: onDupliquer,
                ),
              ],
            ),
          ),
          // ── Rendu du champ ───────────────────────────────────────────────
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
            child: QuestionField(element: element),
          ),
        ],
      ),
    );
  }

  static IconData _icone(TypeSousChamp t) => switch (t) {
        TypeSousChamp.mesure => Icons.straighten,
        TypeSousChamp.cases => Icons.check_box_outlined,
        TypeSousChamp.radio => Icons.radio_button_checked,
        TypeSousChamp.texte => Icons.notes,
        TypeSousChamp.resultat => Icons.functions,
      };
}

class _Etiquette extends StatelessWidget {
  const _Etiquette({required this.icone, required this.texte, required this.mono});

  final IconData icone;
  final String texte;
  final bool mono;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icone, size: 16, color: AppColors.primaryDark),
        const SizedBox(width: 6),
        Text(
          texte,
          style: TextStyle(
            fontFamily: mono ? 'monospace' : null,
            fontWeight: FontWeight.w700,
            color: AppColors.primaryDark,
          ),
        ),
      ],
    );
  }
}
