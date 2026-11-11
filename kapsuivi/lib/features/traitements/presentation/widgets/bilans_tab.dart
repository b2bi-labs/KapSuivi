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
import '../../../bilan/data/repositories/bilan_tag_repository.dart';
import '../../../bilan/presentation/widgets/tags/tags_bilan.dart';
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

class _CarteBilan extends ConsumerWidget {
  const _CarteBilan({required this.bilan, required this.onTap});

  final Bilan bilan;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tags = ref.watch(tagsDuBilanProvider(bilan.uuid)).valueOrNull ??
        const <BilanTag>[];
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
              for (final tag in tags) TagBilanPuce(tag: tag),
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

/// Choix fait dans le formulaire « Nouveau bilan ».
sealed class ChoixNouveauBilan {
  const ChoixNouveauBilan();
}

/// Bilan initial créé depuis un modèle de la librairie.
class DepuisModele extends ChoixNouveauBilan {
  const DepuisModele(this.template);
  final Template template;
}

/// Bilan de suivi dérivé d'un bilan précédent du traitement (R8.4).
class DepuisBilan extends ChoixNouveauBilan {
  const DepuisBilan(this.bilan);
  final Bilan bilan;
}

/// Parcours « Nouveau bilan » (R7.1, R8.4, design §10.12) : choix d'un bilan
/// existant à dériver ou d'un modèle, avertissement éventuel (modèle seulement),
/// puis création **immédiate** et ouverture du bilan.
///
///  - depuis un **modèle** : « [MODÈLE] - Initial », date du jour, « À compléter » ;
///  - depuis un **bilan existant** : même structure et mêmes valeurs,
///    « [MODÈLE] - Suivi », date du jour, « À compléter ».
Future<void> ouvrirNouveauBilan(
  BuildContext context,
  WidgetRef ref, {
  required String traitementUuid,
  required int patientId,
  required int traitementId,
}) async {
  final messenger = ScaffoldMessenger.of(context);
  final templates = await ref.read(templatesProvider.future);
  final bilans =
      await ref.read(bilansParTraitementProvider(traitementUuid).future);
  if (!context.mounted) return;
  if (templates.isEmpty && bilans.isEmpty) {
    showAppSnackBar(
        messenger,
        'Aucun modèle de bilan. Créez-en un dans la Base Bilan pour '
        'commencer.');
    return;
  }

  final choix = await showAppFormModal<ChoixNouveauBilan>(
    context: context,
    title: 'Nouveau bilan',
    scrollable: false,
    maxWidth: 560,
    body: (_) => NouveauBilanForm(templates: templates, bilans: bilans),
  );
  if (choix == null || !context.mounted) return;

  final repo = ref.read(bilanRepositoryProvider);

  // Seul un bilan créé depuis un modèle peut être incomplet : une copie
  // reprend une structure déjà instanciée.
  if (choix is DepuisModele) {
    final problemes = await repo.problemesAvantCreation(choix.template.uuid);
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
  }

  final String bilanUuid;
  try {
    bilanUuid = switch (choix) {
      DepuisModele(:final template) => await repo.creerDepuisModele(
          traitementUuid: traitementUuid, templateUuid: template.uuid),
      DepuisBilan(:final bilan) =>
        await repo.copierBilan(sourceBilanUuid: bilan.uuid),
    };
  } catch (_) {
    showAppSnackBar(messenger, 'Impossible de créer le bilan.',
        type: TypeMessage.erreur);
    return;
  }
  if (context.mounted) {
    await context.push(routeBilan(patientId, traitementId, bilanUuid));
  }
}

/// Formulaire « Nouveau bilan » à deux onglets : **Depuis un bilan existant**
/// (suivi) et **Depuis un nouveau modèle** (bilan initial). Chaque liste a sa
/// recherche par titre. Ferme le modal avec un [ChoixNouveauBilan].
class NouveauBilanForm extends StatefulWidget {
  const NouveauBilanForm({
    super.key,
    required this.templates,
    required this.bilans,
  });

  final List<Template> templates;

  /// Bilans du traitement, le plus récent d'abord.
  final List<Bilan> bilans;

  @override
  State<NouveauBilanForm> createState() => _NouveauBilanFormState();
}

class _NouveauBilanFormState extends State<NouveauBilanForm> {
  /// 0 = depuis un bilan existant, 1 = depuis un nouveau modèle. Premier
  /// onglet par défaut dès qu'il existe un bilan à dériver.
  late int _onglet = widget.bilans.isNotEmpty || widget.templates.isEmpty ? 0 : 1;
  String _requete = '';

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(24, 4, 24, 0),
          // Une icône par segment : largeur stable à la sélection.
          child: SegmentedButton<int>(
            segments: const [
              ButtonSegment(
                  value: 0,
                  icon: Icon(Icons.copy_all_outlined),
                  label: Text('Depuis un bilan existant')),
              ButtonSegment(
                  value: 1,
                  icon: Icon(Icons.note_add_outlined),
                  label: Text('Depuis un nouveau modèle')),
            ],
            selected: {_onglet},
            onSelectionChanged: (s) => setState(() {
              _onglet = s.first;
              _requete = '';
            }),
          ),
        ),
        Flexible(
          // Clé par onglet : la recherche repart vide d'un onglet à l'autre.
          child: _onglet == 0
              ? _ListeBilans(
                  key: const ValueKey('bilans'),
                  bilans: widget.bilans,
                  requete: _requete,
                  onRequete: (v) => setState(() => _requete = v),
                )
              : _ListeModeles(
                  key: const ValueKey('modeles'),
                  templates: widget.templates,
                  requete: _requete,
                  onRequete: (v) => setState(() => _requete = v),
                ),
        ),
      ],
    );
  }
}

class _ListeBilans extends StatelessWidget {
  const _ListeBilans({
    super.key,
    required this.bilans,
    required this.requete,
    required this.onRequete,
  });

  final List<Bilan> bilans;
  final String requete;
  final ValueChanged<String> onRequete;

  @override
  Widget build(BuildContext context) {
    if (bilans.isEmpty) {
      return const Padding(
        padding: EdgeInsets.all(32),
        child: Text(
          'Aucun bilan à dériver dans ce traitement. Choisissez « Depuis un '
          'nouveau modèle ».',
          textAlign: TextAlign.center,
          style: TextStyle(color: Colors.grey),
        ),
      );
    }
    final filtres = [
      for (final b in bilans)
        if (TextUtils.correspond(b.titre, requete)) b,
    ];
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AppSearchField(
          hint: 'Rechercher un bilan...',
          initialValue: requete,
          onChanged: onRequete,
        ),
        Flexible(
          child: filtres.isEmpty
              ? SizedBox(height: 120, child: AucunResultat(requete: requete))
              : ListView.builder(
                  shrinkWrap: true,
                  padding: const EdgeInsets.fromLTRB(12, 0, 12, 16),
                  itemCount: filtres.length,
                  itemBuilder: (context, i) {
                    final b = filtres[i];
                    final statut = StatutBilan.fromCode(b.statut);
                    return ListTile(
                      leading: const Icon(Icons.assignment_outlined),
                      title: Text(b.titre),
                      subtitle: Text('${DateFormat('dd/MM/yyyy').format(b.date)}'
                          ' · ${statut.libelle}'),
                      onTap: () => Navigator.pop(context, DepuisBilan(b)),
                    );
                  },
                ),
        ),
      ],
    );
  }
}

class _ListeModeles extends StatelessWidget {
  const _ListeModeles({
    super.key,
    required this.templates,
    required this.requete,
    required this.onRequete,
  });

  final List<Template> templates;
  final String requete;
  final ValueChanged<String> onRequete;

  @override
  Widget build(BuildContext context) {
    if (templates.isEmpty) {
      return const Padding(
        padding: EdgeInsets.all(32),
        child: Text(
          'Aucun modèle de bilan. Créez-en un dans la Base Bilan.',
          textAlign: TextAlign.center,
          style: TextStyle(color: Colors.grey),
        ),
      );
    }
    final filtres = [
      for (final t in templates)
        if (TextUtils.correspond(t.nom, requete)) t,
    ];
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AppSearchField(
          hint: 'Rechercher un modèle...',
          initialValue: requete,
          onChanged: onRequete,
        ),
        Flexible(
          child: filtres.isEmpty
              ? SizedBox(height: 120, child: AucunResultat(requete: requete))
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
                      onTap: () => Navigator.pop(context, DepuisModele(t)),
                    );
                  },
                ),
        ),
      ],
    );
  }
}