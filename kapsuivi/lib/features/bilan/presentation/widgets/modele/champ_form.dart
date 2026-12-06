import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../../core/orthographe/champ_orthographe.dart';
import '../../../../../core/theme/app_colors.dart';
import '../../../data/models/score_definition.dart' show SousChampScore;
import '../../../data/models/template_definition.dart';
import '../../../data/repositories/fond_body_chart_repository.dart';
import '../../../data/repositories/score_repository.dart';
import 'body_chart_apercu.dart';
import 'echelle_form.dart';
import 'editeur_textes_rapides.dart';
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

  /// Texte long : nombre de lignes et auto-grandissement. Un champ jamais
  /// réglé garde son comportement d'origine (2 lignes, jusqu'à 4) tant que ces
  /// réglages ne sont pas touchés.
  late int _lignes = widget.champ.lignesTexte ?? ChampModele.lignesTexteMin;
  late bool _autoGrandissement = widget.champ.autoGrandissement;
  bool _texteLongRegle = false;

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

  /// Aide à la saisie rapide (texte court / long) : option et textes proposés.
  late bool _aideSaisie = widget.champ.params['aideSaisie'] == true;
  late final List<ControleurOrthographe> _textesRapides = [
    for (final t in (widget.champ.params['aideSaisieTextes'] as List? ?? const []))
      if (t is String) ControleurOrthographe(text: t),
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
    for (final t in _textesRapides) {
      t.dispose();
    }
    super.dispose();
  }

  /// Paramètres du type retenu (les autres sont écartés).
  Map<String, Object?> _params() {
    final params = Map<String, Object?>.from(widget.champ.params)
      ..remove('compact')
      ..remove('precision')
      ..remove('texteEditable')
      ..remove('lignes')
      ..remove('autoGrandissement')
      ..remove('aideSaisie')
      ..remove('aideSaisieTextes');
    if (_type.aideSaisieApplicable && _aideSaisie) {
      // Les lignes vides sont ignorées ; sans aucun texte, l'option n'a pas
      // d'effet et n'est pas enregistrée.
      final textes = [
        for (final t in _textesRapides)
          if (t.text.trim().isNotEmpty) t.text.trim(),
      ];
      if (textes.isNotEmpty) {
        params['aideSaisie'] = true;
        params['aideSaisieTextes'] = textes;
      }
    }
    if (_type == TypeChamp.texteLong &&
        (_texteLongRegle || widget.champ.params.containsKey('lignes'))) {
      params['lignes'] = _lignes;
      if (_autoGrandissement) params['autoGrandissement'] = true;
    }
    if (_type == TypeChamp.mesure && _precision) params['precision'] = true;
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
          const SizedBox(height: 8),
          LigneInterrupteur(
            titre: 'Champ de précision',
            description: 'Un texte court sous la valeur (ex. « au repos »)',
            valeur: _precision,
            onChanged: (v) => setState(() => _precision = v),
          ),
        ];
      case TypeChamp.texteCourt:
        return [
          Text('Saisie sur une ligne.', style: aide),
          const SizedBox(height: 8),
          ..._aideSaisieEditeur(),
        ];
      case TypeChamp.texteLong:
        return [
          _LignesTexteLong(
            lignes: _lignes,
            onChanged: (n) => setState(() {
              _lignes = n;
              _texteLongRegle = true;
            }),
          ),
          const SizedBox(height: 8),
          LigneInterrupteur(
            titre: 'Auto-grandissement',
            description: 'Le champ s\'étend au fil de la saisie, sans défiler. '
                'Sinon sa taille est fixe et le texte défile.',
            valeur: _autoGrandissement,
            onChanged: (v) => setState(() {
              _autoGrandissement = v;
              _texteLongRegle = true;
            }),
          ),
          const SizedBox(height: 8),
          ..._aideSaisieEditeur(),
        ];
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

  /// Option « Aide à la saisie rapide » (texte court / long) : interrupteur
  /// puis, une fois activée, la liste des textes proposés à la saisie.
  List<Widget> _aideSaisieEditeur() {
    return [
      LigneInterrupteur(
        titre: 'Aide à la saisie rapide',
        description: 'Des boutons de textes prêts à insérer, sous le champ '
            'pendant la saisie',
        valeur: _aideSaisie,
        onChanged: (v) => setState(() {
          _aideSaisie = v;
          // Activée sans texte : une première ligne prête à remplir.
          if (v && _textesRapides.isEmpty) {
            _textesRapides.add(ControleurOrthographe());
          }
        }),
      ),
      if (_aideSaisie) ...[
        const SizedBox(height: 8),
        EditeurTextesRapides(
          textes: _textesRapides,
          onReordonner: (de, vers) =>
              setState(() => _textesRapides.insert(vers, _textesRapides.removeAt(de))),
          onAjouter: () =>
              setState(() => _textesRapides.add(ControleurOrthographe())),
          onRetirer: (i) => setState(() => _textesRapides.removeAt(i).dispose()),
        ),
      ],
    ];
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
      // Options réordonnables : poignée de glisser-déposer à gauche (comme les
      // règles d'un score). Clé par contrôleur, pour que le texte suive son
      // option.
      ReorderableListView.builder(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        buildDefaultDragHandles: false,
        itemCount: _options.length,
        onReorderItem: (from, to) {
          if (from == to) return;
          setState(() => _options.insert(to, _options.removeAt(from)));
        },
        proxyDecorator: (child, index, animation) => Material(
          elevation: 6,
          color: Colors.transparent,
          borderRadius: BorderRadius.circular(8),
          child: child,
        ),
        itemBuilder: (context, i) => Padding(
          key: ObjectKey(_options[i]),
          padding: const EdgeInsets.only(bottom: 8),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ReorderableDragStartListener(
                index: i,
                child: const MouseRegion(
                  cursor: SystemMouseCursors.grab,
                  child: Tooltip(
                    message: 'Glisser pour réorganiser',
                    child: Padding(
                      // Aligné sur la ligne de saisie (hors étiquette).
                      padding: EdgeInsets.fromLTRB(0, 14, 8, 14),
                      child: Icon(Icons.drag_indicator,
                          color: AppColors.primaryDark),
                    ),
                  ),
                ),
              ),
              Expanded(
                child: ChampOrthographe(
                  child: TextFormField(
                    // La règle de validation dépend du mode compact.
                    key: ValueKey('option-$_estCompact'),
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

/// Réglage du nombre de lignes d'un texte long : « − N + », de
/// [ChampModele.lignesTexteMin] à [ChampModele.lignesTexteMax].
class _LignesTexteLong extends StatelessWidget {
  const _LignesTexteLong({required this.lignes, required this.onChanged});

  final int lignes;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Nombre de lignes',
                  style: Theme.of(context).textTheme.titleSmall),
              Text(
                'Taille du champ ; le défilement reste actif si la saisie '
                'est plus longue.',
                style: Theme.of(context)
                    .textTheme
                    .bodySmall
                    ?.copyWith(color: Colors.grey.shade600),
              ),
            ],
          ),
        ),
        IconButton(
          tooltip: 'Moins de lignes',
          icon: const Icon(Icons.remove_circle_outline),
          onPressed: lignes <= ChampModele.lignesTexteMin
              ? null
              : () => onChanged(lignes - 1),
        ),
        SizedBox(
          width: 28,
          child: Text('$lignes',
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.titleMedium),
        ),
        IconButton(
          tooltip: 'Plus de lignes',
          icon: const Icon(Icons.add_circle_outline),
          onPressed: lignes >= ChampModele.lignesTexteMax
              ? null
              : () => onChanged(lignes + 1),
        ),
      ],
    );
  }
}
