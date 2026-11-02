import 'package:flutter/material.dart';
import '../../../data/models/template_definition.dart';
import 'element_form_commun.dart';

/// Formulaire d'un **texte** statique (paragraphe : consigne, information —
/// R2.21) : contenu, gras, italique. Pas de style « titre » (les blocs titrés
/// structurent le modèle) ; l'attribut invisible PDF se bascule depuis
/// l'en-tête de l'élément.
class TexteForm extends StatefulWidget {
  const TexteForm({super.key, required this.texte});

  final TexteModele texte;

  @override
  State<TexteForm> createState() => _TexteFormState();
}

class _TexteFormState extends State<TexteForm> {
  final _formKey = GlobalKey<FormState>();
  late final _ctrl = TextEditingController(text: widget.texte.contenu);
  late bool _gras = widget.texte.gras;
  late bool _italique = widget.texte.italique;

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  void _enregistrer() {
    if (!_formKey.currentState!.validate()) return;
    Navigator.pop(
      context,
      ElementFormResult.enregistrer(widget.texte.copyWith(
        contenu: _ctrl.text.trim(),
        gras: _gras,
        italique: _italique,
      )),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Form(
      key: _formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Align(
            alignment: Alignment.centerLeft,
            // Sélection multiple : chaque format actif porte une coche.
            child: SegmentedButton<String>(
              multiSelectionEnabled: true,
              emptySelectionAllowed: true,
              segments: const [
                ButtonSegment(
                    value: 'gras',
                    icon: Icon(Icons.format_bold),
                    label: Text('Gras')),
                ButtonSegment(
                    value: 'italique',
                    icon: Icon(Icons.format_italic),
                    label: Text('Italique')),
              ],
              selected: {if (_gras) 'gras', if (_italique) 'italique'},
              onSelectionChanged: (s) => setState(() {
                _gras = s.contains('gras');
                _italique = s.contains('italique');
              }),
            ),
          ),
          const SizedBox(height: 16),
          TextFormField(
            controller: _ctrl,
            autofocus: true,
            style: TextStyle(
              fontWeight: _gras ? FontWeight.w700 : FontWeight.normal,
              fontStyle: _italique ? FontStyle.italic : FontStyle.normal,
            ),
            autovalidateMode: AutovalidateMode.onUserInteraction,
            textCapitalization: TextCapitalization.sentences,
            keyboardType: TextInputType.multiline,
            textInputAction: TextInputAction.newline,
            minLines: 3,
            maxLines: 10,
            decoration: const InputDecoration(
              labelText: 'Texte',
              hintText: 'Consigne, information…',
              alignLabelWithHint: true,
            ),
            validator: (v) =>
                (v == null || v.trim().isEmpty) ? 'Texte obligatoire' : null,
          ),
          const SizedBox(height: 24),
          BoutonsFormulaire(
            onEnregistrer: _enregistrer,
            questionSuppression: 'Supprimer ce texte ?',
            detailSuppression: 'Ce texte sera retiré du modèle.',
          ),
        ],
      ),
    );
  }
}
