import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import '../../../../core/database/app_database.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/text_utils.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/app_form_modal.dart';
import '../../../../core/widgets/app_search_field.dart';
import '../../../../core/widgets/app_snackbar.dart';
import '../../../bilan/data/models/statut_bilan.dart';
import '../../../bilan/data/repositories/bilan_repository.dart';
import '../../../bilan/data/repositories/template_repository.dart';

/// Chemin de l'écran d'un bilan (hors shell, plein écran).
String routeBilan(int patientId, int traitementId, String bilanUuid) =>
    '/patients/$patientId/traitements/$traitementId/bilans/$bilanUuid';

/// Onglet **Bilans** d'un traitement (R7.9, design §10.12) : tous les bilans du
/// traitement, le plus récent d'abord, chacun avec titre, date, statut (couleur
/// **et** texte). Un tap ouvre le bilan. La création passe par le bouton
/// « Nouveau bilan » de la fiche ([ouvrirNouveauBilan]).
class BilansTab extends ConsumerWidget {
  const BilansTab({
    super.key,
    required this.traitementUuid,
    required this.patientId,
    required this.traitementId,
  });

  final String traitementUuid;

  /// `id` locaux du patient et du traitement, uniquement pour les routes.
  final int patientId;
  final int traitementId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final bilansAsync = ref.watch(bilansParTraitementProvider(traitementUuid));
    return bilansAsync.when(
      loading: () => const Center(child: CircularProgressIndicator.adaptive()),
      error: (e, _) => const Center(child: Text('Une erreur est survenue.')),
      data: (bilans) {
        if (bilans.isEmpty) return const _EtatVide();
        return ListView.builder(
          padding: const EdgeInsets.fromLTRB(12, 8, 12, 90),
          itemCount: bilans.length,
          itemBuilder: (context, i) => _CarteBilan(
            bilan: bilans[i],
            onTap: () => context
                .push(routeBilan(patientId, traitementId, bilans[i].uuid)),
          ),
        );
      },
    );
  }
}

class _CarteBilan extends StatelessWidget {
  const _CarteBilan({required this.bilan, required this.onTap});

  final Bilan bilan;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final statut = StatutBilan.fromCode(bilan.statut);
    final couleur = Color(statut.couleur);
    return AppCard(
      onTap: onTap,
      child: ListTile(
        // Laisse l'InkWell d'AppCard imposer le curseur « main ».
        mouseCursor: MouseCursor.defer,
        leading: const CircleAvatar(
          backgroundColor: AppColors.secondary,
          foregroundColor: AppColors.primaryDark,
          child: Icon(Icons.assignment_outlined),
        ),
        title: Text(bilan.titre,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(fontWeight: FontWeight.w600)),
        subtitle: Padding(
          padding: const EdgeInsets.only(top: 4),
          child: Wrap(
            spacing: 12,
            runSpacing: 4,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Text(DateFormat('dd/MM/yyyy').format(bilan.date)),
              // Le statut est signalé par la couleur ET par le texte.
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  CircleAvatar(backgroundColor: couleur, radius: 5),
                  const SizedBox(width: 6),
                  Text(statut.libelle),
                ],
              ),
            ],
          ),
        ),
        trailing: const Icon(Icons.chevron_right),
      ),
    );
  }
}

class _EtatVide extends StatelessWidget {
  const _EtatVide();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.assignment_outlined, size: 56, color: Colors.grey.shade300),
          const SizedBox(height: 12),
          Text('Aucun bilan',
              style: TextStyle(color: Colors.grey.shade500, fontSize: 15)),
          const SizedBox(height: 4),
          Text('Créez un bilan à partir d\'un de vos modèles',
              style: TextStyle(color: Colors.grey.shade400, fontSize: 13)),
        ],
      ),
    );
  }
}

// ── Création ────────────────────────────────────────────────────────────────

/// Parcours « Nouveau bilan » (R7.1, design §10.12) : choix d'un modèle, avertissement
/// éventuel, puis création **immédiate** (titre par défaut, date du jour, « À
/// compléter ») et ouverture du bilan.
Future<void> ouvrirNouveauBilan(
  BuildContext context,
  WidgetRef ref, {
  required String traitementUuid,
  required int patientId,
  required int traitementId,
}) async {
  final messenger = ScaffoldMessenger.of(context);
  final templates = await ref.read(templatesProvider.future);
  if (!context.mounted) return;
  if (templates.isEmpty) {
    showAppSnackBar(
        messenger,
        'Aucun modèle de bilan. Créez-en un dans la Base Bilan pour '
        'commencer.');
    return;
  }

  final template = await showAppFormModal<Template>(
    context: context,
    title: 'Nouveau bilan',
    scrollable: false,
    body: (_) => SelecteurModeleBilan(templates: templates),
  );
  if (template == null || !context.mounted) return;

  final repo = ref.read(bilanRepositoryProvider);
  final problemes = await repo.problemesAvantCreation(template.uuid);
  if (!context.mounted) return;
  if (problemes.isNotEmpty) {
    final continuer = await showAdaptiveDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog.adaptive(
        title: const Text('Modèle incomplet'),
        content: SingleChildScrollView(
          child: Text('Le bilan pourra être créé, mais :\n\n'
              '${problemes.map((p) => '• $p').join('\n')}'),
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: const Text('Annuler')),
          FilledButton(
              onPressed: () => Navigator.pop(dialogContext, true),
              child: const Text('Créer quand même')),
        ],
      ),
    );
    if (continuer != true || !context.mounted) return;
  }

  final String bilanUuid;
  try {
    bilanUuid = await repo.creerDepuisModele(
        traitementUuid: traitementUuid, templateUuid: template.uuid);
  } catch (_) {
    showAppSnackBar(messenger, 'Impossible de créer le bilan.',
        type: TypeMessage.erreur);
    return;
  }
  if (context.mounted) {
    await context.push(routeBilan(patientId, traitementId, bilanUuid));
  }
}

/// Liste des modèles avec recherche par titre (favoris en tête, ordre de la
/// librairie conservé). Ferme le modal avec le [Template] choisi.
class SelecteurModeleBilan extends StatefulWidget {
  const SelecteurModeleBilan({super.key, required this.templates});

  final List<Template> templates;

  @override
  State<SelecteurModeleBilan> createState() => _SelecteurModeleBilanState();
}

class _SelecteurModeleBilanState extends State<SelecteurModeleBilan> {
  String _requete = '';

  @override
  Widget build(BuildContext context) {
    final filtres = [
      for (final t in widget.templates)
        if (TextUtils.correspond(t.nom, _requete)) t,
    ];
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AppSearchField(
          hint: 'Rechercher un modèle...',
          onChanged: (v) => setState(() => _requete = v),
        ),
        Flexible(
          child: filtres.isEmpty
              ? SizedBox(height: 120, child: AucunResultat(requete: _requete))
              : ListView.builder(
                  shrinkWrap: true,
                  padding: const EdgeInsets.fromLTRB(12, 0, 12, 16),
                  itemCount: filtres.length,
                  itemBuilder: (context, i) {
                    final t = filtres[i];
                    return ListTile(
                      leading: Icon(
                        t.favori ? Icons.star : Icons.assignment_outlined,
                        color: t.favori ? AppColors.accent : null,
                      ),
                      title: Text(t.nom),
                      onTap: () => Navigator.pop(context, t),
                    );
                  },
                ),
        ),
      ],
    );
  }
}
