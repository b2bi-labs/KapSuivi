import 'package:flutter/material.dart';

/// Formulaire de saisie d'un nom, à afficher dans `showAppFormModal`.
/// Ferme le modal avec le nom saisi (trimé) via `Navigator.pop`.
class NomForm extends StatefulWidget {
  const NomForm({
    super.key,
    this.initial = '',
    this.hint,
    this.actionLabel = 'Enregistrer',
  });

  final String initial;
  final String? hint;
  final String actionLabel;

  @override
  State<NomForm> createState() => _NomFormState();
}

class _NomFormState extends State<NomForm> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _controller =
      TextEditingController(text: widget.initial);

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;
    Navigator.pop(context, _controller.text.trim());
  }

  @override
  Widget build(BuildContext context) {
    return Form(
      key: _formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          TextFormField(
            controller: _controller,
            autofocus: true,
            autovalidateMode: AutovalidateMode.onUserInteraction,
            textInputAction: TextInputAction.done,
            textCapitalization: TextCapitalization.sentences,
            decoration: InputDecoration(labelText: 'Nom', hintText: widget.hint),
            validator: (v) =>
                (v == null || v.trim().isEmpty) ? 'Nom obligatoire' : null,
            onFieldSubmitted: (_) => _submit(),
          ),
          const SizedBox(height: 20),
          FilledButton.icon(
            onPressed: _submit,
            icon: const Icon(Icons.check),
            label: Text(widget.actionLabel),
          ),
        ],
      ),
    );
  }
}
