import 'package:flutter/material.dart';
import '../../../../../core/orthographe/champ_orthographe.dart';
import '../../../data/models/score_definition.dart';
import 'couleur_picker.dart';

/// Résultat du formulaire de plage : une plage à enregistrer, ou une demande de
/// suppression.
class PlageFormResult {
  const PlageFormResult.enregistrer(PlageInterpretation this.valeur)
      : supprimer = false;
  const PlageFormResult.supprimer()
      : valeur = null,
        supprimer = true;

  final PlageInterpretation? valeur;
  final bool supprimer;
}

/// Formulaire de création / édition d'une plage d'interprétation `[min ; max[`
/// (dans `showAppFormModal`). Bornes décimales acceptées (virgule ou point).
class PlageForm extends StatefulWidget {
  const PlageForm({super.key, this.initial, this.minPropose});

  /// Plage éditée, ou null pour une création.
  final PlageInterpretation? initial;

  /// Minimum proposé à la création (max de la dernière plage, pour enchaîner).
  final double? minPropose;

  @override
  State<PlageForm> createState() => _PlageFormState();
}

class _PlageFormState extends State<PlageForm> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _minCtrl;
  late final TextEditingController _maxCtrl;
  late final ControleurOrthographe _texteCtrl;
  int? _couleur;

  bool get _isEdit => widget.initial != null;

  @override
  void initState() {
    super.initState();
    final p = widget.initial;
    _minCtrl = TextEditingController(text: _fmt(p?.min ?? widget.minPropose));
    _maxCtrl = TextEditingController(text: _fmt(p?.max));
    _texteCtrl = ControleurOrthographe(text: p?.texte ?? '');
    _couleur = p?.couleur;
  }

  @override
  void dispose() {
    _minCtrl.dispose();
    _maxCtrl.dispose();
    _texteCtrl.dispose();
    super.dispose();
  }

  static String _fmt(double? v) {
    if (v == null) return '';
    return v == v.roundToDouble() ? v.toStringAsFixed(0) : v.toString();
  }

  String? _validerNombre(String? v) {
    if (v == null || v.trim().isEmpty) return 'Valeur obligatoire';
    return parseNombre(v) == null ? 'Nombre invalide' : null;
  }

  void _enregistrer() {
    if (!_formKey.currentState!.validate()) return;
    Navigator.pop(
      context,
      PlageFormResult.enregistrer(PlageInterpretation(
        min: parseNombre(_minCtrl.text)!,
        max: parseNombre(_maxCtrl.text)!,
        texte: _texteCtrl.text.trim(),
        couleur: _couleur,
      )),
    );
  }

  @override
  Widget build(BuildContext context) {
    const nombre = TextInputType.numberWithOptions(decimal: true, signed: true);
    return Form(
      key: _formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: TextFormField(
                  controller: _minCtrl,
                  keyboardType: nombre,
                  autofocus: !_isEdit,
                  autovalidateMode: AutovalidateMode.onUserInteraction,
                  decoration: const InputDecoration(
                      labelText: 'Minimum', helperText: 'Inclus'),
                  validator: _validerNombre,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: TextFormField(
                  controller: _maxCtrl,
                  keyboardType: nombre,
                  autovalidateMode: AutovalidateMode.onUserInteraction,
                  decoration: const InputDecoration(
                      labelText: 'Maximum',
                      helperText: 'Exclu (inclus pour la dernière plage)'),
                  validator: (v) {
                    final err = _validerNombre(v);
                    if (err != null) return err;
                    final min = parseNombre(_minCtrl.text);
                    if (min != null && parseNombre(v!)! <= min) {
                      return 'Doit être supérieur au minimum';
                    }
                    return null;
                  },
                ),
              ),
            ],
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
              if (_isEdit)
                OutlinedButton.icon(
                  onPressed: () =>
                      Navigator.pop(context, const PlageFormResult.supprimer()),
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

