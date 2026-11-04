import 'package:flutter/material.dart';
import '../../../data/models/template_definition.dart';
import 'element_form_commun.dart';

/// Formulaire d'un **bloc colonnes** (R2.46) : seul le nombre de colonnes (2 à
/// 4) est réglable. La réduction reporte le contenu sans perte (géré par
/// [ColonnesModele.avecNbColonnes]).
class ColonnesForm extends StatefulWidget {
  const ColonnesForm({super.key, required this.colonnes});

  final ColonnesModele colonnes;

  @override
  State<ColonnesForm> createState() => _ColonnesFormState();
}

class _ColonnesFormState extends State<ColonnesForm> {
  late int _nb = widget.colonnes.nbColonnes;

  @override
  Widget build(BuildContext context) {
    final vide = widget.colonnes.colonnes.every((c) => c.isEmpty);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text('Nombre de colonnes', style: Theme.of(context).textTheme.titleSmall),
        const SizedBox(height: 8),
        SegmentedButton<int>(
          segments: [
            for (var n = ColonnesModele.minColonnes;
                n <= ColonnesModele.maxColonnes;
                n++)
              ButtonSegment(value: n, label: Text('$n')),
          ],
          selected: {_nb},
          onSelectionChanged: (s) => setState(() => _nb = s.first),
        ),
        const SizedBox(height: 24),
        BoutonsFormulaire(
          onEnregistrer: () => Navigator.pop(
            context,
            ElementFormResult.enregistrer(widget.colonnes.avecNbColonnes(_nb)),
          ),
          questionSuppression: 'Supprimer ce bloc de colonnes ?',
          detailSuppression: 'Les colonnes et leur contenu seront retirés.',
          confirmer: !vide,
        ),
      ],
    );
  }
}
