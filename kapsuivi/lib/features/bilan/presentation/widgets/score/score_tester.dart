import 'package:flutter/material.dart';
import '../../../../../core/theme/app_colors.dart';
import '../../../data/models/score_definition.dart';
import 'question_field.dart';

/// Contenu du modal « Tester le score » : le formulaire est rendu tel qu'à la
/// saisie (questions, textes, résultats calculés en direct), avec
/// l'interprétation à la fin. Rien n'est enregistré. Une question non
/// renseignée vaut 0.
class ScoreTester extends StatefulWidget {
  const ScoreTester({super.key, required this.definition});

  final ScoreDefinition definition;

  @override
  State<ScoreTester> createState() => _ScoreTesterState();
}

class _ScoreTesterState extends State<ScoreTester> {
  final Map<String, Object?> _saisie = {};

  /// Incrémenté pour reconstruire les champs (vide les saisies de mesure).
  int _generation = 0;

  void _reinitialiser() => setState(() {
        _saisie.clear();
        _generation++;
      });

  @override
  Widget build(BuildContext context) {
    final def = widget.definition;
    final evaluation = def.evaluer(_saisie);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Align(
          alignment: Alignment.centerRight,
          child: TextButton.icon(
            onPressed: _reinitialiser,
            icon: const Icon(Icons.restart_alt),
            label: const Text('Réinitialiser'),
          ),
        ),
        for (var i = 0; i < def.sousChamps.length; i++)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 8),
            child: _element(def.sousChamps[i], i, evaluation),
          ),
        // Interprétation en fin de formulaire, comme à la réalisation.
        const SizedBox(height: 8),
        _Interpretation(definition: def, evaluation: evaluation),
      ],
    );
  }

  Widget _element(SousChampScore s, int i, EvaluationScore evaluation) {
    if (s.type.estResultat) {
      return QuestionField(
        key: ValueKey('$_generation-$i'),
        element: s,
        resultat: evaluation.resultats[s.id],
        // Un résultat n'est pas saisi : rendu non interactif mais à jour.
        onChanged: (_) {},
      );
    }
    return QuestionField(
      key: ValueKey('$_generation-$i'),
      element: s,
      valeur: _saisie[s.id],
      onChanged: s.type.estQuestion
          ? (v) => setState(() => _saisie[s.id] = v)
          : null,
    );
  }
}

/// Bandeau d'interprétation : texte + couleur retenus (et valeur interprétée en
/// mode simple), ou absence d'interprétation, et erreurs éventuelles.
class _Interpretation extends StatelessWidget {
  const _Interpretation({required this.definition, required this.evaluation});

  final ScoreDefinition definition;
  final EvaluationScore evaluation;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final interp = definition.interpretation;
    final aucuneRegle = interp.mode == ModeInterpretation.simple
        ? interp.plages.isEmpty
        : interp.regles.isEmpty;

    final couleur = evaluation.couleur != null
        ? Color(evaluation.couleur!)
        : AppColors.primary;

    final String texte;
    if (evaluation.estInterprete) {
      texte = evaluation.texte!;
    } else if (aucuneRegle) {
      texte = 'Aucune interprétation définie';
    } else {
      texte = 'Hors interprétation';
    }

    final rid = definition.resultatInterprete;
    final valeur = evaluation.valeurInterpretee != null && rid != null
        ? definition.resultatParId(rid)!.formater(evaluation.valeurInterpretee!)
        : null;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: couleur.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: couleur.withValues(alpha: 0.5)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Interprétation',
              style: theme.textTheme.labelMedium
                  ?.copyWith(color: Colors.grey.shade600)),
          const SizedBox(height: 4),
          Row(
            children: [
              if (valeur != null) ...[
                Text(valeur,
                    style: theme.textTheme.headlineSmall?.copyWith(
                        color: couleur, fontWeight: FontWeight.w700)),
                const SizedBox(width: 16),
              ],
              Expanded(
                child: Text(
                  texte,
                  style: theme.textTheme.titleMedium?.copyWith(
                      color: evaluation.estInterprete
                          ? couleur
                          : theme.hintColor),
                ),
              ),
            ],
          ),
          for (final e in evaluation.erreurs)
            Padding(
              padding: const EdgeInsets.only(top: 6),
              child: Text(e,
                  style: const TextStyle(color: AppColors.error, fontSize: 13)),
            ),
        ],
      ),
    );
  }
}
