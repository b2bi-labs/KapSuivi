import 'package:flutter/material.dart';
import '../../../../../core/common/formula/formula.dart';
import '../../../../../core/theme/app_colors.dart';

/// Champ de saisie d'une formule (résultat de score ou condition de règle) :
/// vérification en direct via [verifier] (R4.9), insertion des [identifiants]
/// au curseur et aide-mémoire de la syntaxe.
class FormuleInput extends StatefulWidget {
  const FormuleInput({
    super.key,
    required this.controller,
    required this.verifier,
    required this.identifiants,
    this.label = 'Formule',
    this.hint,
    this.aide,
  });

  final TextEditingController controller;
  final FormulaCheck Function(String formule) verifier;
  final List<String> identifiants;
  final String label;
  final String? hint;

  /// Ligne d'aide spécifique (ex. « vrai si ≠ 0 » pour une condition).
  final String? aide;

  @override
  State<FormuleInput> createState() => _FormuleInputState();
}

class _FormuleInputState extends State<FormuleInput> {
  void _inserer(String id) {
    final ctrl = widget.controller;
    final sel = ctrl.selection;
    final text = ctrl.text;
    final start = sel.isValid ? sel.start : text.length;
    final end = sel.isValid ? sel.end : text.length;
    ctrl.value = TextEditingValue(
      text: text.replaceRange(start, end, id),
      selection: TextSelection.collapsed(offset: start + id.length),
    );
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final text = widget.controller.text;
    final vide = text.trim().isEmpty;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        TextField(
          controller: widget.controller,
          keyboardType: TextInputType.multiline,
          textInputAction: TextInputAction.newline,
          minLines: 2,
          maxLines: 6,
          style: const TextStyle(fontFamily: 'monospace', fontSize: 16),
          decoration: InputDecoration(
            labelText: widget.label,
            hintText: widget.hint,
            alignLabelWithHint: true,
          ),
          onChanged: (_) => setState(() {}),
        ),
        const SizedBox(height: 8),
        if (!vide) _Statut(check: widget.verifier(text)),
        const SizedBox(height: 12),
        if (widget.identifiants.isEmpty)
          Text('Aucun identifiant disponible.',
              style: TextStyle(color: theme.hintColor))
        else
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final id in widget.identifiants)
                ActionChip(
                  tooltip: 'Insérer $id',
                  label: Text(id,
                      style: const TextStyle(fontFamily: 'monospace')),
                  onPressed: () => _inserer(id),
                ),
            ],
          ),
        const SizedBox(height: 12),
        _AideSyntaxe(aide: widget.aide),
      ],
    );
  }
}

class _Statut extends StatelessWidget {
  const _Statut({required this.check});
  final FormulaCheck check;

  @override
  Widget build(BuildContext context) {
    if (check.isValid) {
      return const Row(
        children: [
          Icon(Icons.check_circle, color: AppColors.success, size: 18),
          SizedBox(width: 6),
          Text('Formule valide', style: TextStyle(color: AppColors.success)),
        ],
      );
    }
    final e = check.error!;
    final pos = e.position != null ? ' (position ${e.position! + 1})' : '';
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Icon(Icons.error_outline, color: AppColors.error, size: 18),
        const SizedBox(width: 6),
        Expanded(
          child: Text('${e.message}$pos',
              style: const TextStyle(color: AppColors.error)),
        ),
      ],
    );
  }
}

class _AideSyntaxe extends StatelessWidget {
  const _AideSyntaxe({this.aide});
  final String? aide;

  @override
  Widget build(BuildContext context) {
    final style = Theme.of(context).textTheme.bodySmall;
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.secondaryLight.withValues(alpha: 0.35),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (aide != null) ...[
            Text(aide!, style: style?.copyWith(fontWeight: FontWeight.w600)),
            const SizedBox(height: 4),
          ],
          Text('Opérateurs : +  -  *  /  MOD', style: style),
          Text('Comparaisons : =  !=  <  <=  >  >=', style: style),
          Text('Logique : AND  OR  NOT (vrai = 1, faux = 0)', style: style),
          Text('IF(condition, si vrai, si faux)  ·  MIN(a, b, …)  ·  '
              'MAX(a, b, …)', style: style),
          Text('Une question non renseignée vaut 0.', style: style),
        ],
      ),
    );
  }
}
