import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/database/app_database.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/text_utils.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/app_form_modal.dart';
import '../../../../core/widgets/app_search_field.dart';
import '../../data/models/score_definition.dart';
import '../../data/repositories/score_repository.dart';
import 'nom_form.dart';

/// Onglet « Scores » de la Base Bilan (R4) : liste des scores de la librairie.
/// Un clic ouvre le détail plein écran ; le FAB crée un nouveau score.
class ScoresLibraryView extends ConsumerStatefulWidget {
  const ScoresLibraryView({super.key});

  @override
  ConsumerState<ScoresLibraryView> createState() => _ScoresLibraryViewState();
}

class _ScoresLibraryViewState extends ConsumerState<ScoresLibraryView> {
  String _requete = '';

  @override
  Widget build(BuildContext context) {
    final scoresAsync = ref.watch(scoresProvider);

    return Scaffold(
      body: scoresAsync.when(
        loading: () =>
            const Center(child: CircularProgressIndicator.adaptive()),
        error: (e, _) => const Center(child: Text('Une erreur est survenue.')),
        data: (scores) {
          if (scores.isEmpty) {
            return _EmptyState(onCreate: () => _creer(context, ref));
          }
          final filtres = [
            for (final s in scores)
              if (TextUtils.correspond(s.nom, _requete)) s,
          ];
          return Column(
            children: [
              AppSearchField(
                hint: 'Rechercher un score...',
                onChanged: (v) => setState(() => _requete = v),
              ),
              Expanded(
                child: filtres.isEmpty
                    ? AucunResultat(requete: _requete)
                    : ListView.builder(
                        padding: const EdgeInsets.fromLTRB(12, 4, 12, 90),
                        itemCount: filtres.length,
                        itemBuilder: (ctx, i) => _ScoreCard(score: filtres[i]),
                      ),
              ),
            ],
          );
        },
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _creer(context, ref),
        backgroundColor: AppColors.accent,
        foregroundColor: Colors.white,
        icon: const Icon(Icons.add),
        label: const Text('Nouveau score'),
      ),
    );
  }

  Future<void> _creer(BuildContext context, WidgetRef ref) async {
    final nom = await showAppFormModal<String>(
      context: context,
      title: 'Nouveau score',
      body: (_) =>
          const NomForm(hint: 'Ex. Score de Constant', actionLabel: 'Créer'),
    );
    if (nom == null || nom.isEmpty) return;
    final uuid = await ref.read(scoreRepositoryProvider).creer(nom);
    if (context.mounted) context.push('/base-bilan/scores/$uuid');
  }
}

class _ScoreCard extends StatelessWidget {
  const _ScoreCard({required this.score});

  final Score score;

  @override
  Widget build(BuildContext context) {
    final def = ScoreDefinition.decode(score.definition);
    final n = def.questions.length;
    final r = def.resultats.length;
    final details = [
      '$n question${n > 1 ? 's' : ''}',
      r == 0 ? 'aucun résultat' : '$r résultat${r > 1 ? 's' : ''}',
    ].join(' · ');

    return AppCard(
      onTap: () => context.push('/base-bilan/scores/${score.uuid}'),
      child: ListTile(
        // Laisse l'InkWell d'AppCard imposer le curseur « main ».
        mouseCursor: MouseCursor.defer,
        leading: const CircleAvatar(
          backgroundColor: AppColors.secondary,
          foregroundColor: AppColors.primaryDark,
          child: Icon(Icons.calculate_outlined),
        ),
        title: Text(score.nom,
            style: const TextStyle(fontWeight: FontWeight.w600)),
        subtitle: Text(details, maxLines: 1, overflow: TextOverflow.ellipsis),
        trailing: const Icon(Icons.chevron_right),
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState({required this.onCreate});

  final VoidCallback onCreate;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.calculate_outlined, size: 56, color: Colors.grey.shade300),
          const SizedBox(height: 12),
          Text('Aucun score',
              style: TextStyle(color: Colors.grey.shade500, fontSize: 15)),
          const SizedBox(height: 4),
          Text('Créez un score pour automatiser une cotation',
              style: TextStyle(color: Colors.grey.shade400, fontSize: 13)),
          const SizedBox(height: 16),
          OutlinedButton.icon(
            onPressed: onCreate,
            icon: const Icon(Icons.add),
            label: const Text('Nouveau score'),
          ),
        ],
      ),
    );
  }
}
