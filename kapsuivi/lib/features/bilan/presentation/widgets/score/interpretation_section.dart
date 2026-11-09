import 'package:flutter/material.dart';
import '../../../../../core/theme/app_colors.dart';
import '../../../../../core/widgets/app_card.dart';
import '../../../../../core/widgets/app_form_modal.dart';
import '../../../data/models/score_definition.dart';
import '../liste_deroulante.dart';
import 'couleur_picker.dart';
import 'plage_form.dart';
import 'regle_form.dart';

/// Section « Interprétation » de l'éditeur de score (une seule par score).
///
/// - **Simple** : plages de valeurs sur **un** résultat choisi dans une liste.
/// - **Avancé** : règles ordonnées (conditions booléennes) ; la première vraie
///   l'emporte.
///
/// Les plages et les règles sont conservées toutes deux : changer de mode ne
/// perd rien. Les modifications vont dans le brouillon ([onChanged]).
class InterpretationSection extends StatelessWidget {
  const InterpretationSection({
    super.key,
    required this.definition,
    required this.onChanged,
  });

  final ScoreDefinition definition;
  final ValueChanged<ScoreDefinition> onChanged;

  Interpretation get _interp => definition.interpretation;

  void _maj(Interpretation i) => onChanged(definition.copyWith(interpretation: i));

  @override
  Widget build(BuildContext context) {
    final simple = _interp.mode == ModeInterpretation.simple;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Align(
          alignment: Alignment.centerLeft,
          child: SegmentedButton<ModeInterpretation>(
            segments: const [
              ButtonSegment(
                value: ModeInterpretation.simple,
                icon: Icon(Icons.linear_scale),
                label: Text('Simple'),
              ),
              ButtonSegment(
                value: ModeInterpretation.avance,
                icon: Icon(Icons.rule),
                label: Text('Avancé'),
              ),
            ],
            selected: {_interp.mode},
            onSelectionChanged: (s) => _maj(_interp.copyWith(mode: s.first)),
          ),
        ),
        const SizedBox(height: 8),
        Text(
          simple
              ? 'Plages de valeurs appliquées à un résultat.'
              : 'Règles testées dans l\'ordre : la première condition vraie '
                  'donne l\'interprétation.',
          style: TextStyle(color: Colors.grey.shade600),
        ),
        const SizedBox(height: 12),
        if (simple) ..._simple(context) else ..._avance(context),
      ],
    );
  }

  // ── Mode simple ───────────────────────────────────────────────────────────

  List<Widget> _simple(BuildContext context) {
    final resultats = definition.resultats;
    final plages = _interp.plages;
    final erreurs = _interp.verifierPlages();
    final selection = definition.resultatInterprete;

    return [
      if (resultats.isEmpty)
        const _Info('Ajoutez un résultat de score pour définir des plages.')
      else
        ListeDeroulante<String>(
          valeur: selection,
          decoration: const InputDecoration(labelText: 'Résultat interprété'),
          options: [
            for (final r in resultats)
              (
                valeur: r.id,
                libelle: r.libelle.isEmpty ? r.id : '${r.id} · ${r.libelle}',
              ),
          ],
          onChanged: (id) => _maj(_interp.copyWith(resultatId: id)),
        ),
      const SizedBox(height: 12),
      if (plages.isEmpty)
        const _Info('Aucune plage : seule la valeur du résultat sera affichée.'),
      if (erreurs.isNotEmpty) _Alertes(erreurs: erreurs),
      for (var i = 0; i < plages.length; i++)
        AppCard(
          onTap: () => _ouvrirPlage(context, index: i),
          child: ListTile(
            mouseCursor: MouseCursor.defer,
            leading: PastilleCouleur(couleur: plages[i].couleur),
            title: Text(plages[i].texte,
                style: const TextStyle(fontWeight: FontWeight.w600)),
            subtitle: Text(_intervalle(plages[i],
                derniere: i == plages.length - 1)),
            trailing: const Icon(Icons.edit_outlined, size: 20),
          ),
        ),
      const SizedBox(height: 8),
      Align(
        alignment: Alignment.centerLeft,
        child: OutlinedButton.icon(
          onPressed: () => _ouvrirPlage(context),
          icon: const Icon(Icons.add),
          label: const Text('Ajouter une plage'),
        ),
      ),
    ];
  }

  Future<void> _ouvrirPlage(BuildContext context, {int? index}) async {
    final plages = _interp.plages;
    final initial = index != null ? plages[index] : null;
    final result = await showAppFormModal<PlageFormResult>(
      context: context,
      title: initial == null ? 'Nouvelle plage' : 'Modifier la plage',
      maxWidth: 560,
      body: (_) => PlageForm(
        initial: initial,
        minPropose: plages.isEmpty ? 0 : plages.last.max,
      ),
    );
    if (result == null) return;
    final liste = [...plages];
    if (result.supprimer) {
      liste.removeAt(index!);
    } else if (index != null) {
      liste[index] = result.valeur!;
    } else {
      liste.add(result.valeur!);
    }
    _maj(_interp.copyWith(plages: liste));
  }

  static String _intervalle(PlageInterpretation p, {required bool derniere}) =>
      '[ ${formatNombre(p.min)} ; ${formatNombre(p.max)} ${derniere ? ']' : '['}';

  // ── Mode avancé ──────────────────────────────────────────────────────────

  List<Widget> _avance(BuildContext context) {
    final regles = _interp.regles;
    return [
      if (regles.isEmpty)
        const _Info('Aucune règle : aucune interprétation ne sera proposée.'),
      ReorderableListView.builder(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        buildDefaultDragHandles: false,
        itemCount: regles.length,
        onReorderItem: (from, to) {
          if (from == to) return;
          final liste = [...regles];
          liste.insert(to, liste.removeAt(from));
          _maj(_interp.copyWith(regles: liste));
        },
        proxyDecorator: (child, index, animation) => Material(
          elevation: 6,
          color: Colors.transparent,
          borderRadius: BorderRadius.circular(16),
          child: child,
        ),
        itemBuilder: (ctx, i) => _RegleCard(
          key: ObjectKey(regles[i]),
          index: i,
          regle: regles[i],
          onModifier: () => _ouvrirRegle(context, index: i),
        ),
      ),
      const SizedBox(height: 8),
      Align(
        alignment: Alignment.centerLeft,
        child: OutlinedButton.icon(
          onPressed: () => _ouvrirRegle(context),
          icon: const Icon(Icons.add),
          label: const Text('Ajouter une règle'),
        ),
      ),
    ];
  }

  Future<void> _ouvrirRegle(BuildContext context, {int? index}) async {
    final regles = _interp.regles;
    final initial = index != null ? regles[index] : null;
    final result = await showAppFormModal<RegleFormResult>(
      context: context,
      title: initial == null ? 'Nouvelle règle' : 'Modifier la règle',
      maxWidth: 640,
      body: (_) => RegleForm(definition: definition, initial: initial),
    );
    if (result == null) return;
    final liste = [...regles];
    if (result.supprimer) {
      liste.removeAt(index!);
    } else if (index != null) {
      liste[index] = result.valeur!;
    } else {
      liste.add(result.valeur!);
    }
    _maj(_interp.copyWith(regles: liste));
  }
}

/// Bloc d'une règle : poignée de glisser-déposer, numéro d'ordre, modifier ;
/// puis condition et interprétation.
class _RegleCard extends StatelessWidget {
  const _RegleCard({
    super.key,
    required this.index,
    required this.regle,
    required this.onModifier,
  });

  final int index;
  final RegleInterpretation regle;
  final VoidCallback onModifier;

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.symmetric(vertical: 6),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            color: AppColors.secondaryLight.withValues(alpha: 0.35),
            padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
            child: Row(
              children: [
                ReorderableDragStartListener(
                  index: index,
                  child: const MouseRegion(
                    cursor: SystemMouseCursors.grab,
                    child: Tooltip(
                      message: 'Glisser pour réorganiser',
                      child: Padding(
                        padding: EdgeInsets.all(8),
                        child: Icon(Icons.drag_indicator,
                            color: AppColors.primaryDark),
                      ),
                    ),
                  ),
                ),
                Text('Règle ${index + 1}',
                    style: const TextStyle(
                        fontWeight: FontWeight.w700,
                        color: AppColors.primaryDark)),
                const Spacer(),
                IconButton(
                  tooltip: 'Modifier',
                  visualDensity: VisualDensity.compact,
                  icon: const Icon(Icons.edit_outlined, size: 20),
                  onPressed: onModifier,
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 10, 16, 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Si  ${regle.condition}',
                    style: const TextStyle(
                        fontFamily: 'monospace', color: AppColors.primaryDark)),
                const SizedBox(height: 6),
                Row(
                  children: [
                    PastilleCouleur(couleur: regle.couleur),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(regle.texte,
                          style: const TextStyle(fontWeight: FontWeight.w600)),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Info extends StatelessWidget {
  const _Info(this.texte);
  final String texte;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 6),
        child: Text(texte, style: TextStyle(color: Colors.grey.shade500)),
      );
}

class _Alertes extends StatelessWidget {
  const _Alertes({required this.erreurs});
  final List<String> erreurs;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.warning.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.warning.withValues(alpha: 0.5)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(Icons.warning_amber_rounded, color: AppColors.warning),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [for (final e in erreurs) Text(e)],
            ),
          ),
        ],
      ),
    );
  }
}
