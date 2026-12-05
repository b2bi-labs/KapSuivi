import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../../core/orthographe/champ_orthographe.dart';
import '../../../data/models/score_definition.dart' show SousChampScore;
import '../../../data/models/template_definition.dart';
import '../../../data/repositories/fond_body_chart_repository.dart';
import '../../../data/repositories/score_repository.dart';
import 'body_chart_apercu.dart';
import 'echelle_form.dart';
import 'element_form_commun.dart';
import 'score_selecteur.dart';

/// Formulaire d'édition d'un **champ** de modèle (dans `showAppFormModal`).
/// Ferme le modal avec un [ElementFormResult].
///
/// Les champs à choix (choix unique, choix multiple, liste déroulante)
/// partagent ce formulaire avec un **sélecteur de type** : changer de type
/// convertit le champ (même uuid, libellé, options et attributs conservés).
/// Les réglages propres à chaque type (compact, précision, texte modifiable)
/// restent en mémoire pendant le formulaire ; seuls ceux qui s'appliquent au
/// type retenu sont enregistrés (R2.23).
class ChampForm extends ConsumerStatefulWidget {
  const ChampForm({super.key, required this.champ});

  final ChampModele champ;

  @override
  ConsumerState<ChampForm> createState() => _ChampFormState();
}

class _ChampFormState extends ConsumerState<ChampForm> {
  final _formKey = GlobalKey<FormState>();
  late TypeChamp _type = widget.champ.type;
  late final _libelleCtrl = ControleurOrthographe(text: widget.champ.libelle);
  late final _uniteCtrl = TextEditingController(text: widget.champ.unite ?? '');
  late bool _compact = widget.champ.params['compact'] == true;
  late bool _precision = widget.champ.params['precision'] == true;
  late bool _texteEditable = widget.champ.texteEditable;

  /// Paramètres de l'échelle (branche `TypeChamp.echelle`) et sa validité.
  late Map<String, Object?> _echelleParams =
      Map<String, Object?>.from(widget.champ.params);
  bool _echelleValide = true;

  /// Référence courante (score / body chart) et nom de l'ancienne référence.
  late String? _scoreUuid = widget.champ.scoreUuid;
  late String? _fondUuid = widget.champ.fondUuid;
  late final List<ControleurOrthographe> _options = [
    for (final o in widget.champ.options) ControleurOrthographe(text: o.libelle),
  ];

  bool get _estCompact => _type.compactable && _compact;

  @override
  void initState() {
    super.initState();
    if (_type.estChoix && _options.isEmpty) {
      _options.add(ControleurOrthographe());
    }
  }

  @override
  void dispose() {
    _libelleCtrl.dispose();
    _uniteCtrl.dispose();
    for (final o in _options) {
      o.dispose();
    }
    super.dispose();
  }

  /// Paramètres du type retenu (les autres sont écartés).
  Map<String, Object?> _params() {
    final params = Map<String, Object?>.from(widget.champ.params)
      ..remove('compact')
      ..remove('precision')
      ..remove('texteEditable');
    if (_type.estChoix) {
      params['options'] = [
        for (final o in _options) OptionChamp(libelle: o.text.trim()).toJson(),
      ];
      if (_estCompact) params['compact'] = true;
      if (_type.precisable && _precision) params['precision'] = true;
      if (_type == TypeChamp.listeDeroulante && _texteEditable) {
        params['texteEditable'] = true;
      }
    }
    if (_type == TypeChamp.mesure) {
      final u = _uniteCtrl.text.trim();
      u.isEmpty ? params.remove('unite') : params['unite'] = u;
    }
    if (_type == TypeChamp.echelle) {
      return {
        ..._echelleParams,
        if (_precision) 'precision': true,
      };
    }
    if (_type == TypeChamp.score) {
      return {if (_scoreUuid != null) 'scoreUuid': _scoreUuid};
    }
    if (_type == TypeChamp.bodyChart) {
      return {if (_fondUuid != null) 'fondUuid': _fondUuid};
    }
    return params;
  }

  /// Ligne `type : nom` + bouton « Changer de … » (R3.29–R3.30).
  Widget _reference(String label, String nom, VoidCallback onChanger) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('$label : $nom',
            style: Theme.of(context).textTheme.bodyMedium),
        const SizedBox(height: 8),
        OutlinedButton.icon(
          onPressed: onChanger,
          icon: const Icon(Icons.swap_horiz),
          label: Text('Changer de ${label.toLowerCase()}'),
        ),
      ],
    );
  }

  String get _nomScore {
    if (_scoreUuid == null) return 'aucun';
    final s = ref.watch(scoreByUuidProvider(_scoreUuid!)).valueOrNull;
    return s?.nom ?? 'introuvable';
  }

  String get _nomFond {
    if (_fondUuid == null) return 'aucun';
    final f = ref.watch(fondBodyChartByUuidProvider(_fondUuid!)).valueOrNull;
    return f?.nom ?? 'introuvable';
  }

  /// Change le score ; remplace le libellé par le nouveau nom seulement s'il
  /// était resté égal à l'ancien (libellé non personnalisé, R3.30).
  Future<void> _changerScore() async {
    final ancienNom = _scoreUuid == null
        ? null
        : ref.read(scoreByUuidProvider(_scoreUuid!)).valueOrNull?.nom;
    final nouveau = await choisirScore(context);
    if (nouveau == null || !mounted) return;
    setState(() {
      _scoreUuid = nouveau.uuid;
      if (_libelleCtrl.text.trim().isEmpty ||
          _libelleCtrl.text.trim() == ancienNom) {
        _libelleCtrl.text = nouveau.nom;
      }
    });
  }

  Future<void> _changerFond() async {
    final ancienNom = _fondUuid == null
        ? null
        : ref.read(fondBodyChartByUuidProvider(_fondUuid!)).valueOrNull?.nom;
    final fond = await choisirFond(context);
    if (fond == null || !mounted) return;
    setState(() {
      _fondUuid = fond.uuid;
      if (_libelleCtrl.text.trim().isEmpty ||
          _libelleCtrl.text.trim() == ancienNom) {
        _libelleCtrl.text = fond.nom;
      }
    });
  }

  void _enregistrer() {
    if (!_formKey.currentState!.validate()) return;
    if (_type == TypeChamp.echelle && !_echelleValide) return;
    final champ = widget.champ.copyWith(
      type: _type,
      libelle: _libelleCtrl.text.trim(),
      params: _params(),
      // Le suivi n'a de sens que pour une valeur chiffrée (R6.6).
      attributs: _type.suiviApplicable
          ? widget.champ.attributs
          : widget.champ.attributs.copyWith(suivi: false),
    );
    Navigator.pop(context, ElementFormResult.enregistrer(champ));
  }

  @override
  Widget build(BuildContext context) {
    return Form(
      key: _formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (_type.estChoix) ...[
            _selecteurType(),
            const SizedBox(height: 16),
          ],
          ChampOrthographe(
            child: TextFormField(
              controller: _libelleCtrl,
              autofocus: true,
              autovalidateMode: AutovalidateMode.onUserInteraction,
              textCapitalization: TextCapitalization.sentences,
              contextMenuBuilder: menuContextuelOrthographe,
              decoration: const InputDecoration(labelText: 'Libellé'),
              validator: (v) => (v == null || v.trim().isEmpty)
                  ? 'Libellé obligatoire'
                  : null,
            ),
          ),
          const SizedBox(height: 16),
          ..._specifique(),
          const SizedBox(height: 24),
          BoutonsFormulaire(
            onEnregistrer: _enregistrer,
            questionSuppression: 'Supprimer ce champ ?',
            detailSuppression:
                '« ${widget.champ.libelle} » sera retiré du modèle.',
          ),
        ],
      ),
    );
  }

  /// Bouton segmenté de conversion entre les trois types à choix ; chaque
  /// segment a son icône (remplacée par la coche) : largeur stable.
  Widget _selecteurType() {
    return SegmentedButton<TypeChamp>(
      segments: [
        for (final t in TypeChamp.typesChoix)
          ButtonSegment(
            value: t,
            icon: Icon(switch (t) {
              TypeChamp.choixMultiple => Icons.check_box_outlined,
              TypeChamp.listeDeroulante => Icons.arrow_drop_down_circle_outlined,
              _ => Icons.radio_button_checked,
            }),
            label: Text(t.libelle),
          ),
      ],
      selected: {_type},
      // Revalide les options (règle « un mot » liée au mode compact).
      onSelectionChanged: (s) => setState(() => _type = s.first),
    );
  }

  List<Widget> _specifique() {
    final aide = Theme.of(context)
        .textTheme
        .bodySmall
        ?.copyWith(color: Colors.grey.shade600);
    switch (_type) {
      case TypeChamp.mesure:
        return [
          TextFormField(
            controller: _uniteCtrl,
            decoration: const InputDecoration(
                labelText: 'Unité (optionnelle)', hintText: 'Ex. mm, °, kg'),
          ),
        ];
      case TypeChamp.texteCourt:
        return [Text('Saisie sur une ligne.', style: aide)];
      case TypeChamp.texteLong:
        return [Text('Saisie sur plusieurs lignes.', style: aide)];
      case TypeChamp.photo:
        return [
          Text('Une ou plusieurs images, prises ou importées, stockées '
              'chiffrées.', style: aide),
        ];
      case TypeChamp.video:
        return [
          Text('Vidéo courte, stockée chiffrée. Les vidéos ne sont jamais '
              'exportées dans le PDF.', style: aide),
        ];
      case TypeChamp.choixMultiple:
      case TypeChamp.choixUnique:
      case TypeChamp.listeDeroulante:
        return _editeurOptions();
      case TypeChamp.echelle:
        return [
          EchelleForm(
            params: widget.champ.params,
            onChanged: (p) => _echelleParams = p,
            onValiditeChange: (v) {
              if (v != _echelleValide) setState(() => _echelleValide = v);
            },
          ),
          const SizedBox(height: 8),
          LigneInterrupteur(
            titre: 'Champ de précision',
            description: 'Un texte court sous la valeur',
            valeur: _precision,
            onChanged: (v) => setState(() => _precision = v),
          ),
        ];
      case TypeChamp.score:
        return [_reference('Score', _nomScore, _changerScore)];
      case TypeChamp.bodyChart:
        return [_reference('Fond', _nomFond, _changerFond)];
    }
  }

  List<Widget> _editeurOptions() {
    return [
      if (_type.compactable)
        LigneInterrupteur(
          titre: 'Compact',
          description:
              'Affichage en une seule ligne, limité à un mot par option',
          valeur: _compact,
          onChanged: (v) => setState(() => _compact = v),
        ),
      const SizedBox(height: 8),
      Text('Options', style: Theme.of(context).textTheme.titleSmall),
      const SizedBox(height: 8),
      for (var i = 0; i < _options.length; i++)
        Padding(
          padding: const EdgeInsets.only(bottom: 8),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: ChampOrthographe(
                  child: TextFormField(
                    // La règle de validation dépend du mode compact.
                    key: ValueKey('option-$i-$_estCompact'),
                    controller: _options[i],
                    autovalidateMode: AutovalidateMode.onUserInteraction,
                    textCapitalization: TextCapitalization.sentences,
                    contextMenuBuilder: menuContextuelOrthographe,
                    decoration: InputDecoration(labelText: 'Option ${i + 1}'),
                    validator: (v) {
                      if (v == null || v.trim().isEmpty) {
                        return 'Libellé obligatoire';
                      }
                      if (_estCompact && !SousChampScore.estUnSeulMot(v)) {
                        return 'Un seul mot en mode compact';
                      }
                      return null;
                    },
                  ),
                ),
              ),
              IconButton(
                tooltip: 'Retirer',
                icon: const Icon(Icons.remove_circle_outline),
                onPressed: _options.length <= 1
                    ? null
                    : () => setState(() => _options.removeAt(i).dispose()),
              ),
            ],
          ),
        ),
      Align(
        alignment: Alignment.centerLeft,
        child: TextButton.icon(
          onPressed: () =>
              setState(() => _options.add(ControleurOrthographe())),
          icon: const Icon(Icons.add),
          label: const Text('Ajouter une option'),
        ),
      ),
      if (_type.precisable)
        LigneInterrupteur(
          titre: 'Champ de précision',
          description: _type == TypeChamp.choixMultiple
              ? 'Un texte court pour chaque option cochée'
              : 'Un texte court sous les options',
          valeur: _precision,
          onChanged: (v) => setState(() => _precision = v),
        ),
      if (_type == TypeChamp.listeDeroulante)
        LigneInterrupteur(
          titre: 'Texte modifiable',
          description: 'Le texte choisi peut être retouché à la saisie',
          valeur: _texteEditable,
          onChanged: (v) => setState(() => _texteEditable = v),
        ),
    ];
  }
}
