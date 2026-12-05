import 'package:flutter/material.dart';

import '../../data/repositories/requete_document_repository.dart';

/// Saisie du nom d'une requête favorite (création ou renommage), dans un
/// `showAppFormModal`. Ferme le modal avec le nom saisi (sans espaces en
/// tête ni en queue).
class RequeteNomForm extends StatefulWidget {
  const RequeteNomForm({
    super.key,
    this.nomInitial = '',
    this.libelleBouton = 'Enregistrer',
  });

  final String nomInitial;
  final String libelleBouton;

  @override
  State<RequeteNomForm> createState() => _RequeteNomFormState();
}

class _RequeteNomFormState extends State<RequeteNomForm> {
  final _formKey = GlobalKey<FormState>();
  late final _controller = TextEditingController(text: widget.nomInitial);

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _valider() {
    if (_formKey.currentState!.validate()) {
      Navigator.pop(context, _controller.text.trim());
    }
  }

  @override
  Widget build(BuildContext context) {
    return Form(
      key: _formKey,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text('Nom de la requête',
              style: Theme.of(context).textTheme.titleSmall),
          const SizedBox(height: 4),
          TextFormField(
            controller: _controller,
            autofocus: true,
            maxLength: RequeteDocumentRepository.longueurNomMax,
            textInputAction: TextInputAction.done,
            autovalidateMode: AutovalidateMode.onUserInteraction,
            decoration: const InputDecoration(
              hintText: 'Ex. : Bilans à envoyer',
              prefixIcon: Icon(Icons.star_outline),
            ),
            validator: (v) =>
                v == null || v.trim().isEmpty ? 'Champ obligatoire' : null,
            onFieldSubmitted: (_) => _valider(),
          ),
          const SizedBox(height: 16),
          FilledButton.icon(
            onPressed: _valider,
            icon: const Icon(Icons.check),
            label: Text(widget.libelleBouton),
          ),
        ],
      ),
    );
  }
}
