import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../../core/theme/app_colors.dart';
import '../../../../../core/utils/text_utils.dart';
import '../../../../../core/widgets/app_search_field.dart';
import '../../../../../core/database/app_database.dart';
import '../../../data/models/score_definition.dart';
import '../../../data/repositories/score_repository.dart';
import '../score/score_tester.dart';

/// Sélecteur de **score** (R3.27–R3.28) : toucher une ligne sélectionne
/// directement, un bouton « Aperçu » par ligne ouvre le testeur (`ScoreTester`,
/// rien d'enregistré). Retourne le [Score] choisi (nom compris, pour le libellé
/// par défaut), ou null si annulé.
Future<Score?> choisirScore(BuildContext context) {
  return showDialog<Score>(
    context: context,
    builder: (_) => const Dialog(child: _SelecteurScore()),
  );
}

class _SelecteurScore extends ConsumerStatefulWidget {
  const _SelecteurScore();

  @override
  ConsumerState<_SelecteurScore> createState() => _SelecteurScoreState();
}

class _SelecteurScoreState extends ConsumerState<_SelecteurScore> {
  String _requete = '';

  /// Score en cours d'aperçu (null = liste).
  Score? _apercu;

  @override
  Widget build(BuildContext context) {
    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 560, maxHeight: 640),
      child: _apercu == null ? _liste() : _vueApercu(_apercu!),
    );
  }

  Widget _liste() {
    final scoresAsync = ref.watch(scoresProvider);
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        _entete('Choisir un score'),
        AppSearchField(
          hint: 'Rechercher un score',
          onChanged: (v) => setState(() => _requete = v),
        ),
        Flexible(
          child: scoresAsync.when(
            loading: () =>
                const Center(child: CircularProgressIndicator.adaptive()),
            error: (_, _) => const Center(child: Text('Erreur de chargement.')),
            data: (scores) {
              final filtres = [
                for (final s in scores)
                  if (TextUtils.correspond(s.nom, _requete)) s,
              ];
              if (scores.isEmpty) {
                return const _Vide('Aucun score dans la librairie.');
              }
              if (filtres.isEmpty) {
                return _Vide('Aucun résultat pour « $_requete ».');
              }
              return ListView.builder(
                shrinkWrap: true,
                itemCount: filtres.length,
                itemBuilder: (_, i) => ListTile(
                  leading: const Icon(Icons.calculate_outlined),
                  title: Text(filtres[i].nom),
                  // Bouton d'aperçu : ouvre le testeur ; le reste de la ligne
                  // sélectionne directement le score.
                  trailing: IconButton(
                    tooltip: 'Aperçu',
                    icon: const Icon(Icons.visibility_outlined),
                    onPressed: () => setState(() => _apercu = filtres[i]),
                  ),
                  onTap: () => Navigator.pop(context, filtres[i]),
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _vueApercu(Score score) {
    final def = ScoreDefinition.decode(score.definition);
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        _entete(score.nom),
        Flexible(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
            child: ScoreTester(definition: def),
          ),
        ),
        const Divider(height: 1),
        Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            children: [
              TextButton.icon(
                onPressed: () => setState(() => _apercu = null),
                icon: const Icon(Icons.arrow_back),
                label: const Text('Retour à la recherche'),
              ),
              const Spacer(),
              FilledButton.icon(
                onPressed: () => Navigator.pop(context, score),
                icon: const Icon(Icons.check),
                label: const Text('Choisir ce score'),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _entete(String titre) => Padding(
        padding: const EdgeInsets.fromLTRB(16, 16, 8, 8),
        child: Row(
          children: [
            Expanded(
              child: Text(titre,
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      color: AppColors.primary, fontWeight: FontWeight.w600)),
            ),
            IconButton(
              icon: const Icon(Icons.close),
              onPressed: () => Navigator.pop(context),
            ),
          ],
        ),
      );
}

class _Vide extends StatelessWidget {
  const _Vide(this.texte);
  final String texte;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.all(32),
        child: Center(
          child: Text(texte,
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.grey.shade600)),
        ),
      );
}
