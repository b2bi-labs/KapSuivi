import 'package:flutter/material.dart';
import '../../../../../core/orthographe/champ_orthographe.dart';
import '../../../data/models/score_definition.dart';
import 'couleur_picker.dart';
import 'formule_input.dart';

/// Résultat du formulaire de règle : une règle à enregistrer, ou une demande de
/// suppression.
class RegleFormResult {
  const RegleFormResult.enregistrer(RegleInterpretation this.valeur)
      : supprimer = false;
  const RegleFormResult.supprimer()
      : valeur = null,
        supprimer = true;

  final RegleInterpretation? valeur;
  final bool supprimer;
}

/// Formulaire d'une règle d'interprétation avancée (dans `showAppFormModal`) :
/// condition (formule booléenne : vraie si ≠ 0), texte et couleur.
class RegleForm extends StatefulWidget {
  const RegleForm({super.key, required this.definition, this.initial});

  /// Définition en cours d'édition (identifiants disponibles, vérification).
  final ScoreDefinition definition;

  /// Règle éditée, ou null pour une création.
  final RegleInterpretation? initial;

  @override
  State<RegleForm> createState() => _RegleFormState();
}

class _RegleFormState extends State<RegleForm> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _conditionCtrl =
      TextEditingController(text: widget.initial?.condition ?? '');
  late final ControleurOrthographe _texteCtrl =
      ControleurOrthographe(text: widget.initial?.texte ?? '');
  late int? _couleur = widget.initial?.couleur;

  @override
  void dispose() {
    _conditionCtrl.dispose();
    _texteCtrl.dispose();
    super.dispose();
  }

  void _enregistrer() {
    if (!_formKey.currentState!.validate()) return;
    Navigator.pop(
      context,
      RegleFormResult.enregistrer(RegleInterpretation(
        condition: _conditionCtrl.text.trim(),
        texte: _texteCtrl.text.trim(),
        couleur: _couleur,
      )),
    );
  }

  @override
  Widget build(BuildContext context) {
    final def = widget.definition;
    return Form(
      key: _formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          FormuleInput(
            controller: _conditionCtrl,
            label: 'Condition',
            hint: 'Ex. r1 >= 10 AND q3 = 0',
            aide: 'La règle s\'applique si la condition est vraie (≠ 0). '
                'Les règles sont testées dans l\'ordre ; la première vraie '
                'l\'emporte.',
            identifiants: [
              for (final s in def.sousChamps)
                if (s.type.aIdentifiant) s.id,
            ],
            verifier: def.verifierCondition,
          ),
          const SizedBox(height: 16),
          ChampOrthographe(
            child: TextFormField(
              controller: _texteCtrl,
              autovalidateMode: AutovalidateMode.onUserInteraction,
              textCapitalization: TextCapitalization.sentences,
              keyboardType: TextInputType.multiline,
              textInputAction: TextInputAction.newline,
              minLines: 1,
              maxLines: 3,
              contextMenuBuilder: menuContextuelOrthographe,
              decoration:
                  const InputDecoration(labelText: 'Texte d\'interprétation'),
              validator: (v) =>
                  (v == null || v.trim().isEmpty) ? 'Texte obligatoire' : null,
            ),
          ),
          const SizedBox(height: 20),
          CouleurPicker(
            couleur: _couleur,
            onChanged: (c) => setState(() => _couleur = c),
          ),
          const SizedBox(height: 24),
          Row(
            children: [
              if (widget.initial != null)
                OutlinedButton.icon(
                  onPressed: () =>
                      Navigator.pop(context, const RegleFormResult.supprimer()),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: Colors.red,
                    side: const BorderSide(color: Colors.red),
                  ),
                  icon: const Icon(Icons.delete_outline),
                  label: const Text('Supprimer'),
                ),
              const Spacer(),
              FilledButton.icon(
                onPressed: _enregistrer,
                icon: const Icon(Icons.check),
                label: const Text('Enregistrer'),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
