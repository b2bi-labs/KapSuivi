import 'package:flutter/material.dart';
import '../../../../../core/orthographe/champ_orthographe.dart';
import '../../../data/models/template_definition.dart';
import 'element_form_commun.dart';

/// Formulaire d'un **bloc** (bloc titré ou tableau) : titre. Les attributs se
/// basculent depuis l'en-tête de l'élément. La configuration de la grille
/// d'un tableau arrive à l'étape 6.6.
class BlocForm extends StatefulWidget {
  const BlocForm({super.key, required this.bloc})
      : assert(bloc is BlocModele || bloc is TableauModele);

  final ElementModele bloc;

  @override
  State<BlocForm> createState() => _BlocFormState();
}

class _BlocFormState extends State<BlocForm> {
  final _formKey = GlobalKey<FormState>();

  late final _titreCtrl = ControleurOrthographe(text: switch (widget.bloc) {
    BlocModele b => b.titre,
    TableauModele t => t.titre,
    _ => '',
  });

  bool get _tableau => widget.bloc is TableauModele;

  /// Nombre d'éléments contenus (confirmation de suppression si non vide).
  int get _contenu => switch (widget.bloc) {
        BlocModele b => b.elements.length,
        TableauModele t =>
          t.cases.expand((l) => l).where((c) => c != null).length,
        _ => 0,
      };

  @override
  void dispose() {
    _titreCtrl.dispose();
    super.dispose();
  }

  void _enregistrer() {
    if (!_formKey.currentState!.validate()) return;
    final titre = _titreCtrl.text.trim();
    final ElementModele valeur = switch (widget.bloc) {
      BlocModele b => b.copyWith(titre: titre),
      TableauModele t => t.copyWith(titre: titre),
      final e => e,
    };
    Navigator.pop(context, ElementFormResult.enregistrer(valeur));
  }

  @override
  Widget build(BuildContext context) {
    final n = _contenu;
    return Form(
      key: _formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ChampOrthographe(
            child: TextFormField(
              controller: _titreCtrl,
              autofocus: true,
              autovalidateMode: AutovalidateMode.onUserInteraction,
              textCapitalization: TextCapitalization.sentences,
              contextMenuBuilder: menuContextuelOrthographe,
              decoration: InputDecoration(
                  labelText: _tableau ? 'Titre du tableau' : 'Titre du bloc'),
              validator: (v) =>
                  (v == null || v.trim().isEmpty) ? 'Titre obligatoire' : null,
            ),
          ),
          const SizedBox(height: 24),
          BoutonsFormulaire(
            onEnregistrer: _enregistrer,
            confirmer: n > 0,
            questionSuppression:
                _tableau ? 'Supprimer ce tableau ?' : 'Supprimer ce bloc ?',
            detailSuppression: 'Le bloc et son contenu ($n élément'
                '${n > 1 ? 's' : ''}) seront retirés du modèle.',
          ),
        ],
      ),
    );
  }
}
