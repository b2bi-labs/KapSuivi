import 'package:flutter/material.dart';
import '../../../../../core/orthographe/champ_orthographe.dart';
import '../../../../../core/theme/app_colors.dart';
import '../../../../../core/widgets/app_form_modal.dart';
import '../../../data/models/echelle_definition.dart';
import '../score/couleur_picker.dart';

/// Édition des paramètres d'une **échelle** (R3.12–R3.17), encapsulée pour le
/// formulaire de champ. Gère unité, min / max / pas et la liste des plages de
/// couleur (contiguës, ≤ 5), avec recalage confirmé des plages quand les
/// paramètres changent.
///
/// Expose son état courant via [onChanged] (map `params` partielle :
/// `unite?`, `min`, `max`, `pas`, `plages`), le parent assemblant le champ.
class EchelleForm extends StatefulWidget {
  const EchelleForm({
    super.key,
    required this.params,
    required this.onChanged,
    required this.onValiditeChange,
  });

  /// Paramètres initiaux du champ échelle.
  final Map<String, Object?> params;

  /// Appelé à chaque changement avec les paramètres à enregistrer.
  final ValueChanged<Map<String, Object?>> onChanged;

  /// Signale au parent si l'échelle est valide (bloque l'enregistrement sinon).
  final ValueChanged<bool> onValiditeChange;

  @override
  State<EchelleForm> createState() => _EchelleFormState();
}

class _EchelleFormState extends State<EchelleForm> {
  late final _uniteCtrl =
      TextEditingController(text: widget.params['unite'] as String? ?? '');
  late final _minCtrl = TextEditingController(text: _fmt(_lire('min', 0)));
  late final _maxCtrl = TextEditingController(text: _fmt(_lire('max', 10)));
  late final _pasCtrl = TextEditingController(text: _fmt(_lire('pas', 1)));
  late List<PlageEchelle> _plages = [
    for (final p in (widget.params['plages'] as List? ?? const []))
      PlageEchelle.fromJson(Map<String, dynamic>.from(p as Map)),
  ];

  /// Contrôleurs de libellé **persistants** (un par plage) : recréer un
  /// contrôleur à chaque build réinitialiserait la position du curseur.
  late final List<ControleurOrthographe> _libelleCtrls = [
    for (final p in _plages) ControleurOrthographe(text: p.libelle ?? ''),
  ];

  ErreurEchelle? _erreur;

  double _lire(String cle, double defaut) =>
      (widget.params[cle] as num?)?.toDouble() ?? defaut;

  double get _min => _parse(_minCtrl.text) ?? 0;
  double get _max => _parse(_maxCtrl.text) ?? 10;
  double get _pas => _parse(_pasCtrl.text) ?? 1;

  static double? _parse(String s) => double.tryParse(s.trim().replaceAll(',', '.'));

  static String _fmt(double v) =>
      v == v.roundToDouble() ? v.toInt().toString() : v.toString();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _propager());
  }

  @override
  void dispose() {
    _uniteCtrl.dispose();
    _minCtrl.dispose();
    _maxCtrl.dispose();
    _pasCtrl.dispose();
    for (final c in _libelleCtrls) {
      c.dispose();
    }
    super.dispose();
  }

  /// Propage les paramètres **sans** reconstruire (frappe du libellé : la piste
  /// et la validité ne changent pas, inutile de reconstruire les champs).
  void _propagerSansRebuild() {
    _erreur = EchelleOps.valider(min: _min, max: _max, pas: _pas, plages: _plages);
    widget.onValiditeChange(_erreur == null);
    final unite = _uniteCtrl.text.trim();
    widget.onChanged({
      if (unite.isNotEmpty) 'unite': unite,
      'min': _min,
      'max': _max,
      'pas': _pas,
      'plages': [for (final p in _plages) p.toJson()],
    });
  }

  void _propager() {
    final erreur = EchelleOps.valider(
        min: _min, max: _max, pas: _pas, plages: _plages);
    setState(() => _erreur = erreur);
    widget.onValiditeChange(erreur == null);
    final unite = _uniteCtrl.text.trim();
    widget.onChanged({
      if (unite.isNotEmpty) 'unite': unite,
      'min': _min,
      'max': _max,
      'pas': _pas,
      'plages': [for (final p in _plages) p.toJson()],
    });
  }

  /// Applique un changement de min / max / pas avec recalage des plages.
  Future<void> _parametresChanges() async {
    if (_plages.isEmpty) {
      _propager();
      return;
    }
    final recalage =
        EchelleOps.recaler(_plages, min: _min, max: _max, pas: _pas);
    if (recalage.supprimees > 0) {
      final ok = await _confirmer(recalage.supprimees);
      if (ok != true) {
        // Annulé : on garde les plages, l'erreur éventuelle restera signalée.
        _propager();
        return;
      }
    }
    setState(() {
      _plages = recalage.plages;
      _resyncLibelles();
    });
    _propager();
  }

  Future<bool?> _confirmer(int n) => showAdaptiveDialog<bool>(
        context: context,
        builder: (ctx) => AlertDialog.adaptive(
          title: const Text('Recalage des plages'),
          content: Text('$n plage${n > 1 ? 's' : ''} de couleur '
              'ser${n > 1 ? 'ont' : 'a'} supprimée${n > 1 ? 's' : ''} '
              'par ce changement.'),
          actions: [
            TextButton(
                onPressed: () => Navigator.pop(ctx, false),
                child: const Text('Annuler')),
            FilledButton(
                onPressed: () => Navigator.pop(ctx, true),
                child: const Text('Continuer')),
          ],
        ),
      );

  void _ajouterPlage() {
    final couleur = AppColors.palette[_plages.length % AppColors.palette.length];
    final nouvelles = EchelleOps.ajouter(_plages,
        min: _min, max: _max, pas: _pas, couleur: couleur);
    setState(() {
      _plages = nouvelles;
      _resyncLibelles();
    });
    _propager();
  }

  void _supprimerPlage(int i) {
    setState(() {
      _plages = EchelleOps.supprimer(_plages, i);
      _resyncLibelles();
    });
    _propager();
  }

  /// Réaligne les contrôleurs de libellé sur [_plages] (après ajout, suppression
  /// ou recalage) sans perdre les contrôleurs conservés en tête.
  void _resyncLibelles() {
    while (_libelleCtrls.length > _plages.length) {
      _libelleCtrls.removeLast().dispose();
    }
    for (var i = 0; i < _plages.length; i++) {
      if (i < _libelleCtrls.length) {
        _libelleCtrls[i].text = _plages[i].libelle ?? '';
      } else {
        _libelleCtrls.add(ControleurOrthographe(text: _plages[i].libelle ?? ''));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final aide = Theme.of(context)
        .textTheme
        .bodySmall
        ?.copyWith(color: Colors.grey.shade600);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        TextFormField(
          controller: _uniteCtrl,
          decoration: const InputDecoration(
              labelText: 'Unité (optionnelle)', hintText: 'Ex. °, cm, /10'),
          onChanged: (_) => _propager(),
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(child: _nombre(_minCtrl, 'Minimum')),
            const SizedBox(width: 12),
            Expanded(child: _nombre(_maxCtrl, 'Maximum')),
            const SizedBox(width: 12),
            Expanded(child: _nombre(_pasCtrl, 'Pas')),
          ],
        ),
        if (_erreur != null) ...[
          const SizedBox(height: 8),
          Text(_erreur!.message,
              style: TextStyle(color: Theme.of(context).colorScheme.error)),
        ],
        const SizedBox(height: 16),
        Row(
          children: [
            Expanded(
              child: Text('Plages de couleur',
                  style: Theme.of(context).textTheme.titleSmall),
            ),
            TextButton.icon(
              onPressed: _plages.length >= EchelleOps.maxPlages
                  ? null
                  : _ajouterPlage,
              icon: const Icon(Icons.add),
              label: const Text('Ajouter'),
            ),
          ],
        ),
        if (_plages.isEmpty)
          Text('Aucune plage : piste neutre.', style: aide)
        else
          for (var i = 0; i < _plages.length; i++) _lignePlage(i),
      ],
    );
  }

  Widget _nombre(TextEditingController ctrl, String label) => TextFormField(
        controller: ctrl,
        keyboardType:
            const TextInputType.numberWithOptions(decimal: true, signed: true),
        decoration: InputDecoration(labelText: label),
        onChanged: (_) => _parametresChanges(),
      );

  Widget _lignePlage(int i) {
    final p = _plages[i];
    return Padding(
      padding: const EdgeInsets.only(top: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          InkWell(
            onTap: () => _choisirCouleur(i),
            customBorder: const CircleBorder(),
            child: PastilleCouleur(couleur: p.couleur),
          ),
          const SizedBox(width: 12),
          // Début : verrouillé pour la première plage (= minimum).
          SizedBox(
            width: 90,
            child: TextFormField(
              key: ValueKey('debut-$i-${p.debut}'),
              initialValue: _fmt(p.debut),
              enabled: i > 0,
              keyboardType: const TextInputType.numberWithOptions(
                  decimal: true, signed: true),
              decoration: const InputDecoration(labelText: 'Début', isDense: true),
              onChanged: (v) {
                final d = _parse(v);
                if (d != null) {
                  setState(() => _plages[i] = p.copyWith(debut: d));
                  _propager();
                }
              },
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: ChampOrthographe(
              child: TextField(
                controller: _libelleCtrls[i],
                contextMenuBuilder: menuContextuelOrthographe,
                decoration: const InputDecoration(
                    labelText: 'Libellé (optionnel)', isDense: true),
                // Pas de setState : le champ garde sa position de curseur.
                onChanged: (v) {
                  _plages[i] = _plages[i].copyWith(libelle: v.trim());
                  _propagerSansRebuild();
                },
              ),
            ),
          ),
          IconButton(
            tooltip: 'Supprimer la plage',
            icon: const Icon(Icons.remove_circle_outline),
            onPressed: () => _supprimerPlage(i),
          ),
        ],
      ),
    );
  }

  Future<void> _choisirCouleur(int i) async {
    final choix = await showAppFormModal<int>(
      context: context,
      title: 'Couleur de la plage',
      maxWidth: 400,
      body: (ctx) => Wrap(
        spacing: 10,
        runSpacing: 10,
        children: [
          for (final c in AppColors.palette)
            InkWell(
              customBorder: const CircleBorder(),
              onTap: () => Navigator.pop(ctx, c),
              child: Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: Color(c),
                  shape: BoxShape.circle,
                  border: Border.all(
                      color: _plages[i].couleur == c
                          ? Theme.of(ctx).colorScheme.onSurface
                          : Colors.grey.shade400,
                      width: _plages[i].couleur == c ? 3 : 1),
                ),
              ),
            ),
        ],
      ),
    );
    if (choix != null) {
      setState(() => _plages[i] = _plages[i].copyWith(couleur: choix));
      _propager();
    }
  }
}
