import 'package:flutter/material.dart';
import '../../../../../core/orthographe/champ_orthographe.dart';
import '../../../data/models/template_definition.dart';
import 'element_card.dart' show iconeChamp;
import 'element_form_commun.dart';

/// Élément auquel un texte fixe peut se lier (champ, bloc titré ou tableau de
/// sa section), tel qu'il est présenté dans le formulaire.
class CibleLien {
  const CibleLien({
    required this.uuid,
    required this.type,
    required this.libelle,
    required this.icone,
    this.niveau = 0,
  });

  final String uuid;

  /// Type affiché : « Texte court », « Bloc titré », « Tableau »…
  final String type;
  final String libelle;
  final IconData icone;

  /// Profondeur d'imbrication (retrait dans la liste).
  final int niveau;

  /// « Texte court - EVA » : repris dans la mention « Lié au champ … ».
  String get description => descriptionCibleLien(type, libelle);

  /// Cibles proposées au texte [texteUuid] : celles de [definition] situées
  /// dans sa section.
  static List<CibleLien> pour(TemplateDefinition definition, String texteUuid) {
    return [
      for (final n in definition.ciblesDeLien(texteUuid))
        _depuis(definition, n),
    ];
  }

  static CibleLien _depuis(TemplateDefinition definition, NoeudModele n) {
    final e = n.element;
    final case_ = n.caseTableau;
    final (IconData icone, String type, String libelle) = switch (e) {
      ChampModele c => (
          iconeChamp(c.type),
          c.type.libelle,
          case_ == null
              ? c.libelle
              : 'case ligne ${case_.ligne + 1}, colonne ${case_.colonne + 1}'
                  '${_titreTableau(definition, n.conteneurUuid)}',
        ),
      BlocModele b => (Icons.view_agenda_outlined, 'Bloc titré', b.titre),
      TableauModele t => (Icons.table_chart_outlined, 'Tableau', t.titre),
      _ => (Icons.help_outline, '', ''),
    };
    return CibleLien(
      uuid: e.uuid,
      type: type,
      libelle: libelle,
      icone: icone,
      niveau: n.niveauConteneur,
    );
  }

  static String _titreTableau(TemplateDefinition d, String tableauUuid) {
    final t = d.trouver(tableauUuid);
    return t is TableauModele && t.titre.trim().isNotEmpty
        ? ' de « ${t.titre.trim()} »'
        : '';
  }
}

/// Formulaire d'un **texte** statique (paragraphe : consigne, information —
/// R2.21) : contenu, gras, italique, et **lien** à un champ, bloc ou tableau de
/// la même section : lié, le texte suit l'impression de sa cible (désactivée,
/// invisible PDF ou non exportée car vide) et son attribut « invisible PDF »
/// n'est plus géré sur le texte. Sans lien, cet attribut se bascule depuis
/// l'en-tête de l'élément.
class TexteForm extends StatefulWidget {
  const TexteForm({super.key, required this.texte, this.cibles = const []});

  final TexteModele texte;

  /// Éléments de la section auxquels le texte peut se lier.
  final List<CibleLien> cibles;

  @override
  State<TexteForm> createState() => _TexteFormState();
}

class _TexteFormState extends State<TexteForm> {
  final _formKey = GlobalKey<FormState>();
  late final _ctrl = ControleurOrthographe(text: widget.texte.contenu);
  late bool _gras = widget.texte.gras;
  late bool _italique = widget.texte.italique;
  late String? _lieA = widget.texte.lieA;

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  CibleLien? get _cible {
    for (final c in widget.cibles) {
      if (c.uuid == _lieA) return c;
    }
    return null;
  }

  void _enregistrer() {
    if (!_formKey.currentState!.validate()) return;
    Navigator.pop(
      context,
      ElementFormResult.enregistrer(widget.texte.copyWith(
        contenu: _ctrl.text.trim(),
        gras: _gras,
        italique: _italique,
        // Une cible introuvable (liste incohérente) n'est pas conservée.
        lieA: _cible?.uuid,
      )),
    );
  }

  /// Enregistre le texte tel qu'il est saisi, ferme le formulaire et passe
  /// l'éditeur en mode « cliquer sur l'élément à lier ».
  void _lier() {
    if (!_formKey.currentState!.validate()) return;
    Navigator.pop(
      context,
      ElementFormResult.choisirCible(widget.texte.copyWith(
        contenu: _ctrl.text.trim(),
        gras: _gras,
        italique: _italique,
        lieA: null,
      )),
    );
  }

  Widget _lien(BuildContext context) {
    final cible = _cible;
    final aide = Text(
      'Le texte n\'est pas imprimé quand ce champ est désactivé, invisible '
      'dans le PDF ou non exporté (vide).',
      style: TextStyle(color: Colors.grey.shade600, fontSize: 12),
    );
    if (cible == null) {
      final vide = widget.cibles.isEmpty;
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          OutlinedButton.icon(
            onPressed: vide ? null : _lier,
            icon: const Icon(Icons.ads_click),
            label: const Text('Lier au champ'),
          ),
          const SizedBox(height: 6),
          if (vide)
            Text('Aucun champ, bloc ou tableau dans cette section.',
                style: TextStyle(color: Colors.grey.shade600, fontSize: 12))
          else ...[
            Text(
              'Le formulaire se ferme : cliquez ensuite, dans le modèle, sur '
              'le champ, le bloc ou le tableau à lier (même section).',
              style: TextStyle(color: Colors.grey.shade600, fontSize: 12),
            ),
            const SizedBox(height: 4),
            aide,
          ],
        ],
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          padding: const EdgeInsets.fromLTRB(12, 4, 4, 4),
          decoration: BoxDecoration(
            border: Border.all(color: Colors.grey.shade400),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Row(
            children: [
              const Icon(Icons.link, size: 20),
              const SizedBox(width: 8),
              Expanded(
                child: Text('Lié au champ ${cible.description}',
                    maxLines: 2, overflow: TextOverflow.ellipsis),
              ),
              TextButton.icon(
                onPressed: () => setState(() => _lieA = null),
                icon: const Icon(Icons.link_off, size: 18),
                label: const Text('Supprimer le lien'),
              ),
            ],
          ),
        ),
        const SizedBox(height: 6),
        aide,
      ],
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
          ChampOrthographe(
            child: TextFormField(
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
              contextMenuBuilder: menuContextuelOrthographe,
              decoration: const InputDecoration(
                labelText: 'Texte',
                hintText: 'Consigne, information…',
                alignLabelWithHint: true,
              ),
              validator: (v) =>
                  (v == null || v.trim().isEmpty) ? 'Texte obligatoire' : null,
            ),
          ),
          const SizedBox(height: 16),
          _lien(context),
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
