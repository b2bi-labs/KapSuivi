import 'dart:math' as math;

import 'package:flutter/material.dart';
import '../../../../../core/orthographe/champ_orthographe.dart';
import '../../../data/models/template_definition.dart';
import 'element_form_commun.dart';

/// Formulaire d'un **bloc tableau** (R2.34, R2.38) : titre facultatif + nombre
/// de lignes / colonnes. Confirme la perte de cases non vides à la réduction.
class TableauForm extends StatefulWidget {
  const TableauForm({super.key, required this.tableau});

  final TableauModele tableau;

  @override
  State<TableauForm> createState() => _TableauFormState();
}

class _TableauFormState extends State<TableauForm> {
  late final _titreCtrl = ControleurOrthographe(text: widget.tableau.titre);
  // Dimensions actuelles, **sans plafonner** au maximum : un tableau
  // enregistré avec plus de colonnes (limite antérieure : 6) ne perd rien à
  // l'ouverture du formulaire ; le compteur peut le réduire, pas l'augmenter
  // au-delà du maximum (R2.38).
  late int _lignes = math.max(1, widget.tableau.nbLignes);
  late int _colonnes = math.max(1, widget.tableau.nbColonnes);

  @override
  void dispose() {
    _titreCtrl.dispose();
    super.dispose();
  }

  Future<void> _enregistrer() async {
    final perdues = widget.tableau.casesPerdues(_lignes, _colonnes);
    if (perdues > 0) {
      final ok = await showAdaptiveDialog<bool>(
        context: context,
        builder: (ctx) => AlertDialog.adaptive(
          title: const Text('Réduire le tableau ?'),
          content: Text('$perdues case${perdues > 1 ? 's' : ''} '
              'non vide${perdues > 1 ? 's' : ''} '
              'ser${perdues > 1 ? 'ont' : 'a'} supprimée${perdues > 1 ? 's' : ''}.'),
          actions: [
            TextButton(
                onPressed: () => Navigator.pop(ctx, false),
                child: const Text('Annuler')),
            FilledButton(
              onPressed: () => Navigator.pop(ctx, true),
              style: FilledButton.styleFrom(backgroundColor: Colors.red),
              child: const Text('Réduire'),
            ),
          ],
        ),
      );
      if (ok != true || !mounted) return;
    }
    final tableau = widget.tableau
        .copyWith(titre: _titreCtrl.text.trim())
        .redimensionner(_lignes, _colonnes);
    Navigator.pop(context, ElementFormResult.enregistrer(tableau));
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ChampOrthographe(
          child: TextFormField(
            controller: _titreCtrl,
            autofocus: true,
            textCapitalization: TextCapitalization.sentences,
            contextMenuBuilder: menuContextuelOrthographe,
            decoration: const InputDecoration(labelText: 'Titre (optionnel)'),
          ),
        ),
        const SizedBox(height: 16),
        Row(
          children: [
            Expanded(
              child: _compteur('Lignes', _lignes, TableauModele.maxLignes,
                  (v) => setState(() => _lignes = v)),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: _compteur('Colonnes', _colonnes,
                  TableauModele.maxColonnes, (v) => setState(() => _colonnes = v)),
            ),
          ],
        ),
        const SizedBox(height: 24),
        BoutonsFormulaire(
          onEnregistrer: _enregistrer,
          questionSuppression: 'Supprimer ce tableau ?',
          detailSuppression: 'Le tableau et son contenu seront retirés.',
          confirmer: widget.tableau.cases
              .expand((l) => l)
              .any((c) => c != null),
        ),
      ],
    );
  }

  Widget _compteur(String label, int valeur, int max, ValueChanged<int> onChanged) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: Theme.of(context).textTheme.titleSmall),
        const SizedBox(height: 4),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            IconButton.outlined(
              onPressed: valeur > 1 ? () => onChanged(valeur - 1) : null,
              icon: const Icon(Icons.remove),
            ),
            Text('$valeur',
                style: Theme.of(context).textTheme.titleLarge),
            IconButton.outlined(
              onPressed: valeur < max ? () => onChanged(valeur + 1) : null,
              icon: const Icon(Icons.add),
            ),
          ],
        ),
      ],
    );
  }
}
