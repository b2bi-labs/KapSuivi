import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../../core/theme/app_colors.dart';
import '../../../../../core/widgets/app_form_modal.dart';
import '../../../data/models/score_definition.dart';
import '../../../data/models/template_definition.dart';
import '../../../data/repositories/score_repository.dart';
import '../score/score_tester.dart';

/// Aperçu d'un champ **score** dans la page (éditeur et réalisation, R3.31–R3.32) :
/// libellé, bouton **Réaliser** (ouvre le testeur en mode aperçu — rien
/// enregistré) et la liste des **résultats** « — » + zone d'interprétation
/// vide. La définition est lue **à la volée** dans la librairie (R4.7) ;
/// « Score introuvable » si l'uuid n'existe plus (R3.33).
class ScoreApercu extends ConsumerWidget {
  const ScoreApercu({super.key, required this.champ});

  final ChampModele champ;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final uuid = champ.scoreUuid;
    if (uuid == null) {
      return const _Etat(
          icone: Icons.calculate_outlined, texte: 'Aucun score sélectionné');
    }
    final scoreAsync = ref.watch(scoreByUuidProvider(uuid));
    return scoreAsync.when(
      loading: () => const SizedBox(
          height: 48, child: Center(child: CircularProgressIndicator.adaptive())),
      error: (_, _) => const _Etat(
          icone: Icons.error_outline, texte: 'Score introuvable', erreur: true),
      data: (score) {
        if (score == null) {
          return const _Etat(
              icone: Icons.error_outline,
              texte: 'Score introuvable',
              erreur: true);
        }
        final def = ScoreDefinition.decode(score.definition);
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () => _realiser(context, score.nom, def),
                    icon: const Icon(Icons.play_arrow),
                    label: const Text('Réaliser'),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            ScoreResume(definition: def),
          ],
        );
      },
    );
  }

  /// Ouvre le testeur en mode aperçu (R3.32) : rien n'est enregistré.
  void _realiser(BuildContext context, String nom, ScoreDefinition def) {
    showAppFormModal<void>(
      context: context,
      title: nom,
      maxWidth: 720,
      body: (_) => ScoreTester(definition: def),
    );
  }
}

/// Résumé d'un score : liste des résultats (valeur « — » tant que non réalisé)
/// + zone d'interprétation. Partagé éditeur / réalisation (R3.31).
class ScoreResume extends StatelessWidget {
  const ScoreResume({
    super.key,
    required this.definition,
    this.evaluation,
    this.valeursStockees,
    this.afficherInterpretation = true,
  });

  final ScoreDefinition definition;

  /// Évaluation réelle (testeur) ; null = aperçu (valeurs « — »).
  final EvaluationScore? evaluation;

  /// Résultats **stockés** d'un bilan réalisé (la page ne recalcule pas, design
  /// §10.10) : prioritaires sur [evaluation] ; une valeur `null` = non calculée.
  final Map<String, double?>? valeursStockees;

  /// Faux : seuls les résultats sont listés (la page du bilan affiche
  /// l'interprétation à part, modifiable).
  final bool afficherInterpretation;

  @override
  Widget build(BuildContext context) {
    final resultats = [
      for (final s in definition.sousChamps)
        if (s.type.estResultat) s,
    ];
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey.shade300),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final r in resultats)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 2),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(r.libelle.isEmpty ? r.id : r.libelle,
                      style: theme.textTheme.bodyMedium),
                  Text(
                    _valeur(r),
                    style: theme.textTheme.titleMedium
                        ?.copyWith(fontWeight: FontWeight.w700),
                  ),
                ],
              ),
            ),
          if (afficherInterpretation) ...[
            const Divider(),
            Text(
              _interpretation(),
              style: theme.textTheme.bodyMedium?.copyWith(
                  color: evaluation?.estInterprete == true
                      ? (evaluation?.couleur != null
                          ? Color(evaluation!.couleur!)
                          : AppColors.primary)
                      : theme.hintColor),
            ),
          ],
        ],
      ),
    );
  }

  String _valeur(SousChampScore r) {
    final stockees = valeursStockees;
    final v = stockees != null ? stockees[r.id] : evaluation?.resultats[r.id]?.value;
    return v == null ? '—' : r.formater(v);
  }

  String _interpretation() {
    final e = evaluation;
    if (e == null) return 'Interprétation : à réaliser';
    if (e.estInterprete) return e.texte!;
    return 'Interprétation : —';
  }
}

class _Etat extends StatelessWidget {
  const _Etat({required this.icone, required this.texte, this.erreur = false});
  final IconData icone;
  final String texte;
  final bool erreur;

  @override
  Widget build(BuildContext context) {
    final couleur = erreur ? AppColors.error : Colors.grey.shade600;
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: couleur.withValues(alpha: 0.4)),
      ),
      child: Row(
        children: [
          Icon(icone, color: couleur, size: 20),
          const SizedBox(width: 8),
          Text(texte, style: TextStyle(color: couleur)),
        ],
      ),
    );
  }
}
