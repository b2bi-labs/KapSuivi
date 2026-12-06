import 'package:flutter/material.dart';
import '../../../../../core/orthographe/champ_orthographe.dart';
import '../../../../../core/theme/app_colors.dart';

/// Liste des textes de l'**aide à la saisie rapide** d'un champ texte, dans le
/// formulaire du champ : ajout, suppression et réordonnancement par poignée
/// (comme les options d'un choix). Les contrôleurs appartiennent au parent, qui
/// les crée, les libère et lit les textes à l'enregistrement ; une ligne vide
/// est ignorée.
class EditeurTextesRapides extends StatelessWidget {
  const EditeurTextesRapides({
    super.key,
    required this.textes,
    required this.onReordonner,
    required this.onAjouter,
    required this.onRetirer,
  });

  final List<ControleurOrthographe> textes;

  /// Déplace le texte [de] vers la position [vers] (après retrait, comme
  /// `onReorderItem`).
  final void Function(int de, int vers) onReordonner;
  final VoidCallback onAjouter;
  final ValueChanged<int> onRetirer;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text('Textes proposés', style: Theme.of(context).textTheme.titleSmall),
        const SizedBox(height: 8),
        ReorderableListView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          buildDefaultDragHandles: false,
          itemCount: textes.length,
          onReorderItem: (de, vers) {
            if (de != vers) onReordonner(de, vers);
          },
          proxyDecorator: (child, index, animation) => Material(
            elevation: 6,
            color: Colors.transparent,
            borderRadius: BorderRadius.circular(8),
            child: child,
          ),
          itemBuilder: (context, i) => Padding(
            // Clé par contrôleur : le texte suit sa ligne quand on la déplace.
            key: ObjectKey(textes[i]),
            padding: const EdgeInsets.only(bottom: 8),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ReorderableDragStartListener(
                  index: i,
                  child: const MouseRegion(
                    cursor: SystemMouseCursors.grab,
                    child: Tooltip(
                      message: 'Glisser pour réorganiser',
                      child: Padding(
                        padding: EdgeInsets.fromLTRB(0, 14, 8, 14),
                        child: Icon(Icons.drag_indicator,
                            color: AppColors.primaryDark),
                      ),
                    ),
                  ),
                ),
                Expanded(
                  child: ChampOrthographe(
                    child: TextFormField(
                      controller: textes[i],
                      contextMenuBuilder: menuContextuelOrthographe,
                      decoration:
                          InputDecoration(labelText: 'Texte ${i + 1}'),
                    ),
                  ),
                ),
                IconButton(
                  tooltip: 'Retirer',
                  icon: const Icon(Icons.remove_circle_outline),
                  onPressed: () => onRetirer(i),
                ),
              ],
            ),
          ),
        ),
        Align(
          alignment: Alignment.centerLeft,
          child: TextButton.icon(
            onPressed: onAjouter,
            icon: const Icon(Icons.add),
            label: const Text('Ajouter un texte'),
          ),
        ),
      ],
    );
  }
}
