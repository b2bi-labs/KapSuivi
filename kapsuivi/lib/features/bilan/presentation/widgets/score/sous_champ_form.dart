import 'package:flutter/material.dart';
import '../../../../../core/common/formula/formula.dart';
import '../../../../../core/orthographe/champ_orthographe.dart';
import '../../../../../core/theme/app_colors.dart';
import '../../../data/models/score_definition.dart';
import 'formule_input.dart';

/// Résultat du formulaire d'élément : une valeur à enregistrer, ou une demande
/// de suppression.
class SousChampFormResult {
  const SousChampFormResult.enregistrer(SousChampScore this.valeur)
      : supprimer = false;
  const SousChampFormResult.supprimer()
      : valeur = null,
        supprimer = true;

  final SousChampScore? valeur;
  final bool supprimer;
}

/// Formulaire de création / édition d'un élément du score (dans
/// `showAppFormModal`) : question valuée, texte statique ou résultat de score.
/// Ferme le modal avec un [SousChampFormResult].
class SousChampForm extends StatefulWidget {
  const SousChampForm({
    super.key,
    required this.definition,
    this.index,
    this.typeInitial,
  });

  /// Définition en cours d'édition (unicité des identifiants, vérification des
  /// formules de résultat, dont les références circulaires).
  final ScoreDefinition definition;

  /// Index de l'élément édité, ou null pour une création.
  final int? index;

  /// Type à la création ([TypeSousChamp.texte], [TypeSousChamp.resultat], ou
  /// null pour une question).
  final TypeSousChamp? typeInitial;

  @override
  State<SousChampForm> createState() => _SousChampFormState();
}

class _OptionCtrls {
  _OptionCtrls({String libelle = '', String valeur = ''})
      : libelle = ControleurOrthographe(text: libelle),
        valeur = TextEditingController(text: valeur);

  final ControleurOrthographe libelle;
  final TextEditingController valeur;

  void dispose() {
    libelle.dispose();
    valeur.dispose();
  }
}

class _SousChampFormState extends State<SousChampForm> {
  final _formKey = GlobalKey<FormState>();
  late TypeSousChamp _type;
  late final TextEditingController _idCtrl;
  late final ControleurOrthographe _libelleCtrl;
  late final TextEditingController _uniteCtrl;
  late final TextEditingController _minCtrl;
  late final TextEditingController _maxCtrl;
  late final TextEditingController _formuleCtrl;
  late int _decimales;
  late bool _compact;
  late StyleTexte _styleTexte;
  late bool _gras;
  late bool _italique;
  final List<_OptionCtrls> _options = [];

  SousChampScore? get _initial =>
      widget.index != null ? widget.definition.sousChamps[widget.index!] : null;
  bool get _isEdit => widget.index != null;
  bool get _estTexte => _type == TypeSousChamp.texte;
  bool get _estResultat => _type == TypeSousChamp.resultat;

  /// Identifiants des **autres** éléments (unicité).
  Set<String> get _autresIds => {
        for (var i = 0; i < widget.definition.sousChamps.length; i++)
          if (i != widget.index &&
              widget.definition.sousChamps[i].type.aIdentifiant)
            widget.definition.sousChamps[i].id,
      };

  @override
  void initState() {
    super.initState();
    final s = _initial;
    final def = widget.definition;
    _type = s?.type ?? widget.typeInitial ?? TypeSousChamp.mesure;
    final idPropose = _type == TypeSousChamp.resultat
        ? def.prochainIdentifiantResultat()
        : def.prochainIdentifiantQuestion();
    _idCtrl = TextEditingController(text: s?.id ?? idPropose);
    _libelleCtrl = ControleurOrthographe(text: s?.libelle ?? '');
    _uniteCtrl = TextEditingController(text: s?.unite ?? '');
    _minCtrl = TextEditingController(text: _fmt(s?.min));
    _maxCtrl = TextEditingController(text: _fmt(s?.max));
    _formuleCtrl = TextEditingController(text: s?.formule ?? '');
    _decimales = s?.decimales ?? 0;
    _compact = s?.compact ?? false;
    _styleTexte = s?.styleTexte ?? StyleTexte.texte;
    _gras = s?.gras ?? false;
    _italique = s?.italique ?? false;
    for (final o in s?.options ?? const <OptionValuee>[]) {
      _options.add(_OptionCtrls(libelle: o.libelle, valeur: _fmt(o.valeur)));
    }
    if (_options.isEmpty) _options.add(_OptionCtrls());
  }

  @override
  void dispose() {
    _idCtrl.dispose();
    _libelleCtrl.dispose();
    _uniteCtrl.dispose();
    _minCtrl.dispose();
    _maxCtrl.dispose();
    _formuleCtrl.dispose();
    for (final o in _options) {
      o.dispose();
    }
    super.dispose();
  }

  static String _fmt(double? v) => v == null ? '' : formatNombre(v);

  String? _validerNombreOptionnel(String? v) {
    if (v == null || v.trim().isEmpty) return null;
    return parseNombre(v) == null ? 'Nombre invalide' : null;
  }

  String? _validerNombreObligatoire(String? v) {
    if (v == null || v.trim().isEmpty) return 'Valeur obligatoire';
    return parseNombre(v) == null ? 'Nombre invalide' : null;
  }

  /// Élément tel que saisi dans le formulaire.
  SousChampScore _construire() {
    final unite = _uniteCtrl.text.trim();
    final avecUnite = _type == TypeSousChamp.mesure || _estResultat;
    final avecOptions =
        _type == TypeSousChamp.cases || _type == TypeSousChamp.radio;
    return SousChampScore(
      id: _estTexte ? '' : _idCtrl.text.trim(),
      libelle: _libelleCtrl.text.trim(),
      type: _type,
      unite: avecUnite && unite.isNotEmpty ? unite : null,
      min: _type == TypeSousChamp.mesure ? parseNombre(_minCtrl.text) : null,
      max: _type == TypeSousChamp.mesure ? parseNombre(_maxCtrl.text) : null,
      options: !avecOptions
          ? const []
          : [
              for (final o in _options)
                OptionValuee(
                  libelle: o.libelle.text.trim(),
                  valeur: parseNombre(o.valeur.text) ?? 0,
                ),
            ],
      formule: _estResultat ? _formuleCtrl.text.trim() : null,
      decimales: _estResultat ? _decimales : 0,
      compact: avecOptions && _compact,
      styleTexte: _estTexte ? _styleTexte : StyleTexte.texte,
      gras: _estTexte && _gras,
      italique: _estTexte && _italique,
    );
  }

  /// Vérifie la formule du résultat en la replaçant dans la définition (pour
  /// tenir compte des autres résultats et des références circulaires).
  FormulaCheck _verifierFormule(String formule) {
    final courant = _construire();
    final element = SousChampScore(
      id: courant.id.isEmpty ? '_' : courant.id,
      libelle: courant.libelle,
      type: TypeSousChamp.resultat,
      formule: formule,
    );
    final liste = [...widget.definition.sousChamps];
    if (widget.index != null) {
      liste[widget.index!] = element;
    } else {
      liste.add(element);
    }
    return widget.definition
        .copyWith(sousChamps: liste)
        .verifierResultat(element.id);
  }

  void _enregistrer() {
    if (!_formKey.currentState!.validate()) return;
    Navigator.pop(context, SousChampFormResult.enregistrer(_construire()));
  }

  Future<void> _supprimer() async {
    final libelle = switch (_type) {
      TypeSousChamp.texte => 'ce texte',
      TypeSousChamp.resultat => 'ce résultat',
      _ => 'cette question',
    };
    final confirm = await showAdaptiveDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog.adaptive(
        title: Text('Supprimer $libelle ?'),
        content: Text(_estTexte
            ? 'Ce texte sera retiré du formulaire.'
            : '« ${_initial!.libelle} » sera supprimé. Les formules qui '
                'l\'utilisent deviendront invalides.'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: const Text('Annuler')),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            style: FilledButton.styleFrom(backgroundColor: Colors.red),
            child: const Text('Supprimer'),
          ),
        ],
      ),
    );
    if (confirm == true && mounted) {
      Navigator.pop(context, const SousChampFormResult.supprimer());
    }
  }

  @override
  Widget build(BuildContext context) {
    return Form(
      key: _formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (_estTexte) ...[
            Wrap(
              spacing: 12,
              runSpacing: 8,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                SegmentedButton<StyleTexte>(
                  segments: const [
                    ButtonSegment(
                        value: StyleTexte.texte,
                        icon: Icon(Icons.notes),
                        label: Text('Texte')),
                    ButtonSegment(
                        value: StyleTexte.titre,
                        icon: Icon(Icons.title),
                        label: Text('Titre')),
                  ],
                  selected: {_styleTexte},
                  onSelectionChanged: (s) =>
                      setState(() => _styleTexte = s.first),
                ),
                // Sélection multiple : chaque format actif porte une coche.
                SegmentedButton<String>(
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
                  selected: {
                    if (_gras) 'gras',
                    if (_italique) 'italique',
                  },
                  onSelectionChanged: (s) => setState(() {
                    _gras = s.contains('gras');
                    _italique = s.contains('italique');
                  }),
                ),
              ],
            ),
            const SizedBox(height: 16),
            ChampOrthographe(
              child: TextFormField(
                controller: _libelleCtrl,
                // Aperçu immédiat de la mise en forme dans la saisie.
                style: TextStyle(
                  fontWeight: _gras
                      ? FontWeight.w700
                      : (_styleTexte == StyleTexte.titre
                          ? FontWeight.w600
                          : FontWeight.normal),
                  fontStyle: _italique ? FontStyle.italic : FontStyle.normal,
                  fontSize: _styleTexte == StyleTexte.titre ? 16 : null,
                  color:
                      _styleTexte == StyleTexte.titre ? AppColors.primary : null,
                ),
                autofocus: !_isEdit,
                autovalidateMode: AutovalidateMode.onUserInteraction,
                textCapitalization: TextCapitalization.sentences,
                keyboardType: TextInputType.multiline,
                textInputAction: TextInputAction.newline,
                minLines: 3,
                maxLines: 10,
                contextMenuBuilder: menuContextuelOrthographe,
                decoration: const InputDecoration(
                  labelText: 'Texte',
                  hintText: 'Consigne, titre de partie, information…',
                  alignLabelWithHint: true,
                ),
                validator: (v) => (v == null || v.trim().isEmpty)
                    ? 'Texte obligatoire'
                    : null,
              ),
            ),
          ] else ...[
            if (!_estResultat) ...[
              // Chaque segment a une icône (remplacée par la coche une fois
              // sélectionné) : la largeur reste stable.
              SegmentedButton<TypeSousChamp>(
                segments: [
                  for (final t in TypeSousChamp.values)
                    if (t.estQuestion)
                      ButtonSegment(
                          value: t,
                          icon: Icon(switch (t) {
                            TypeSousChamp.mesure => Icons.straighten,
                            TypeSousChamp.cases => Icons.check_box_outlined,
                            _ => Icons.radio_button_checked,
                          }),
                          label: Text(t.libelle)),
                ],
                selected: {_type},
                onSelectionChanged: (s) => setState(() => _type = s.first),
              ),
              const SizedBox(height: 16),
            ],
            _identifiantEtLibelle(),
            const SizedBox(height: 16),
            if (_type == TypeSousChamp.mesure)
              ..._buildMesure()
            else if (_estResultat)
              ..._buildResultat()
            else
              ..._buildOptions(),
          ],
          const SizedBox(height: 24),
          Row(
            children: [
              if (_isEdit)
                OutlinedButton.icon(
                  onPressed: _supprimer,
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

  Widget _identifiantEtLibelle() {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: 150,
          child: TextFormField(
            controller: _idCtrl,
            autovalidateMode: AutovalidateMode.onUserInteraction,
            decoration: InputDecoration(
              labelText: 'Identifiant',
              suffixIcon: Tooltip(
                message: 'Référence de cette valeur dans les formules '
                    '(ex. q1 + r2)',
                triggerMode: TooltipTriggerMode.tap,
                child: Icon(Icons.help_outline,
                    size: 18, color: Colors.grey.shade600),
              ),
            ),
            validator: (v) =>
                SousChampScore.validerIdentifiant((v ?? '').trim(), _autresIds),
            onChanged: (_) => setState(() {}),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: ChampOrthographe(
            child: TextFormField(
              controller: _libelleCtrl,
              autofocus: !_isEdit,
              autovalidateMode: AutovalidateMode.onUserInteraction,
              textCapitalization: TextCapitalization.sentences,
              contextMenuBuilder: menuContextuelOrthographe,
              decoration: const InputDecoration(labelText: 'Libellé'),
              validator: (v) => (v == null || v.trim().isEmpty)
                  ? 'Libellé obligatoire'
                  : null,
            ),
          ),
        ),
      ],
    );
  }

  List<Widget> _buildResultat() {
    final ids = [
      for (var i = 0; i < widget.definition.sousChamps.length; i++)
        if (i != widget.index &&
            widget.definition.sousChamps[i].type.aIdentifiant)
          widget.definition.sousChamps[i].id,
    ];
    return [
      FormuleInput(
        controller: _formuleCtrl,
        hint: 'Ex. q1 + q2 * 2',
        identifiants: ids,
        verifier: _verifierFormule,
      ),
      const SizedBox(height: 16),
      Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: TextFormField(
              controller: _uniteCtrl,
              decoration: const InputDecoration(
                  labelText: 'Unité (optionnelle)', hintText: 'Ex. points, %'),
            ),
          ),
          const SizedBox(width: 16),
          SizedBox(
            width: 140,
            child: DropdownButtonFormField<int>(
              initialValue: _decimales,
              decoration: const InputDecoration(labelText: 'Décimales'),
              items: [
                for (var d = 0; d <= 3; d++)
                  DropdownMenuItem(value: d, child: Text('$d')),
              ],
              onChanged: (d) => setState(() => _decimales = d ?? 0),
            ),
          ),
        ],
      ),
    ];
  }

  List<Widget> _buildMesure() {
    const nombre = TextInputType.numberWithOptions(decimal: true, signed: true);
    return [
      TextFormField(
        controller: _uniteCtrl,
        decoration: const InputDecoration(
            labelText: 'Unité (optionnelle)', hintText: 'Ex. mm, °, kg'),
      ),
      const SizedBox(height: 12),
      Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: TextFormField(
              controller: _minCtrl,
              keyboardType: nombre,
              autovalidateMode: AutovalidateMode.onUserInteraction,
              decoration:
                  const InputDecoration(labelText: 'Minimum (optionnel)'),
              validator: _validerNombreOptionnel,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: TextFormField(
              controller: _maxCtrl,
              keyboardType: nombre,
              autovalidateMode: AutovalidateMode.onUserInteraction,
              decoration:
                  const InputDecoration(labelText: 'Maximum (optionnel)'),
              validator: (v) {
                final err = _validerNombreOptionnel(v);
                if (err != null) return err;
                final min = parseNombre(_minCtrl.text);
                final max = parseNombre(v ?? '');
                if (min != null && max != null && min >= max) {
                  return 'Doit être supérieur au minimum';
                }
                return null;
              },
            ),
          ),
        ],
      ),
    ];
  }

  List<Widget> _buildOptions() {
    const nombre = TextInputType.numberWithOptions(decimal: true, signed: true);
    return [
      Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Compact', style: Theme.of(context).textTheme.titleSmall),
                Text(
                  'Affichage en une seule ligne, limité à un mot par option',
                  style: Theme.of(context)
                      .textTheme
                      .bodySmall
                      ?.copyWith(color: Colors.grey.shade600),
                ),
              ],
            ),
          ),
          // Switch Material 3 réduit pour rester proportionné à la ligne.
          Transform.scale(
            scale: 0.8,
            child: Switch(
              value: _compact,
              materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
              onChanged: (v) => setState(() => _compact = v),
            ),
          ),
        ],
      ),
      const SizedBox(height: 8),
      Text(
        _type == TypeSousChamp.cases
            ? 'Options (valeur comptée si cochée, somme des options cochées)'
            : 'Options (valeur de l\'option choisie)',
        style: Theme.of(context).textTheme.titleSmall,
      ),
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
                    controller: _options[i].libelle,
                    autovalidateMode: AutovalidateMode.onUserInteraction,
                    textCapitalization: TextCapitalization.sentences,
                    contextMenuBuilder: menuContextuelOrthographe,
                    decoration: InputDecoration(labelText: 'Option ${i + 1}'),
                    validator: (v) {
                      if (v == null || v.trim().isEmpty) {
                        return 'Libellé obligatoire';
                      }
                      if (_compact && !SousChampScore.estUnSeulMot(v)) {
                        return 'Un seul mot en mode compact';
                      }
                      return null;
                    },
                  ),
                ),
              ),
              const SizedBox(width: 12),
              SizedBox(
                width: 100,
                child: TextFormField(
                  controller: _options[i].valeur,
                  keyboardType: nombre,
                  autovalidateMode: AutovalidateMode.onUserInteraction,
                  decoration: const InputDecoration(labelText: 'Valeur'),
                  validator: _validerNombreObligatoire,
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
          onPressed: () => setState(() => _options.add(_OptionCtrls())),
          icon: const Icon(Icons.add),
          label: const Text('Ajouter une option'),
        ),
      ),
    ];
  }
}
