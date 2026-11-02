import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/database/app_database.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/text_utils.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/app_form_modal.dart';
import '../../../../core/widgets/app_search_field.dart';
import '../../../../core/widgets/app_snackbar.dart';
import '../../data/models/template_definition.dart';
import '../../data/repositories/template_repository.dart';
import 'nom_form.dart';

/// Onglet « Modèles » de la Base Bilan (R1) : librairie des modèles de bilan.
///
/// - **Recherche par titre** (`AppSearchField`), insensible à la casse et aux
///   accents ; le filtrage conserve l'ordre de la librairie.
/// - **Favoris en tête** puis ordre alphabétique (tri fourni par
///   [TemplateRepository.watchAll], R1.13). L'étoile de la carte bascule le
///   favori avec une **écriture immédiate** (R1.12).
/// - Création (FAB, puis ouverture de l'éditeur), duplication et suppression
///   (menu de la carte). Un clic sur la carte ouvre l'éditeur plein écran.
class TemplatesLibraryView extends ConsumerStatefulWidget {
  const TemplatesLibraryView({super.key});

  @override
  ConsumerState<TemplatesLibraryView> createState() =>
      _TemplatesLibraryViewState();
}

class _TemplatesLibraryViewState extends ConsumerState<TemplatesLibraryView> {
  String _requete = '';

  TemplateRepository get _repo => ref.read(templateRepositoryProvider);

  @override
  Widget build(BuildContext context) {
    final templatesAsync = ref.watch(templatesProvider);

    return Scaffold(
      body: templatesAsync.when(
        loading: () =>
            const Center(child: CircularProgressIndicator.adaptive()),
        error: (e, _) => const Center(child: Text('Une erreur est survenue.')),
        data: (templates) {
          if (templates.isEmpty) return _EmptyState(onCreate: _creer);
          final filtres = [
            for (final t in templates)
              if (TextUtils.correspond(t.nom, _requete)) t,
          ];
          return Column(
            children: [
              AppSearchField(
                hint: 'Rechercher un modèle...',
                onChanged: (v) => setState(() => _requete = v),
              ),
              Expanded(
                child: filtres.isEmpty
                    ? AucunResultat(requete: _requete)
                    : ListView.builder(
                        padding: const EdgeInsets.fromLTRB(12, 4, 12, 90),
                        itemCount: filtres.length,
                        itemBuilder: (ctx, i) {
                          final t = filtres[i];
                          return _TemplateCard(
                            key: ValueKey(t.uuid),
                            template: t,
                            onOuvrir: () => _ouvrir(t.uuid),
                            onFavori: () =>
                                _repo.definirFavori(t.uuid, !t.favori),
                            onDupliquer: () => _dupliquer(t),
                            onSupprimer: () => _supprimer(t),
                          );
                        },
                      ),
              ),
            ],
          );
        },
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _creer,
        backgroundColor: AppColors.accent,
        foregroundColor: Colors.white,
        icon: const Icon(Icons.add),
        label: const Text('Nouveau modèle'),
      ),
    );
  }

  Future<void> _creer() async {
    final messenger = ScaffoldMessenger.of(context);
    final nom = await showAppFormModal<String>(
      context: context,
      title: 'Nouveau modèle',
      body: (_) =>
          const NomForm(hint: 'Ex. Bilan de l\'épaule', actionLabel: 'Créer'),
    );
    if (nom == null || nom.isEmpty) return;
    final uuid = await _repo.creer(nom);
    showAppSnackBar(messenger, 'Modèle « $nom » créé',
        type: TypeMessage.succes);
    if (mounted) _ouvrir(uuid);
  }

  void _ouvrir(String uuid) => context.push('/base-bilan/modeles/$uuid');

  Future<void> _dupliquer(Template t) async {
    final messenger = ScaffoldMessenger.of(context);
    await _repo.dupliquer(t);
    showAppSnackBar(messenger, 'Modèle « ${t.nom} » dupliqué',
        type: TypeMessage.succes);
  }

  Future<void> _supprimer(Template t) async {
    final messenger = ScaffoldMessenger.of(context);
    final confirm = await showAdaptiveDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog.adaptive(
        title: const Text('Supprimer ce modèle ?'),
        content: Text('Le modèle « ${t.nom} » sera définitivement supprimé. '
            'Les bilans déjà réalisés ne sont pas affectés.'),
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
    if (confirm != true) return;
    await _repo.supprimer(t.uuid);
    showAppSnackBar(messenger, 'Modèle « ${t.nom} » supprimé',
        type: TypeMessage.succes);
  }
}

/// Carte d'un modèle : nom, résumé de la structure, **étoile de favori**
/// (outline / pleine) et menu Dupliquer / Supprimer.
class _TemplateCard extends StatelessWidget {
  const _TemplateCard({
    super.key,
    required this.template,
    required this.onOuvrir,
    required this.onFavori,
    required this.onDupliquer,
    required this.onSupprimer,
  });

  final Template template;
  final VoidCallback onOuvrir;
  final VoidCallback onFavori;
  final VoidCallback onDupliquer;
  final VoidCallback onSupprimer;

  String get _details {
    final def = TemplateDefinition.decode(template.structure);
    final s = def.sections.length;
    final c = def.noeuds.where((n) => n.element is ChampModele).length;
    return [
      if (template.preLivre) 'Pré-livré',
      '$s section${s > 1 ? 's' : ''}',
      c == 0 ? 'aucun champ' : '$c champ${c > 1 ? 's' : ''}',
    ].join(' · ');
  }

  @override
  Widget build(BuildContext context) {
    final favori = template.favori;
    return AppCard(
      onTap: onOuvrir,
      child: ListTile(
        // Laisse l'InkWell d'AppCard imposer le curseur « main ».
        mouseCursor: MouseCursor.defer,
        leading: const CircleAvatar(
          backgroundColor: AppColors.secondary,
          foregroundColor: AppColors.primaryDark,
          child: Icon(Icons.assignment_outlined),
        ),
        title: Text(template.nom,
            style: const TextStyle(fontWeight: FontWeight.w600)),
        subtitle: Text(_details, maxLines: 1, overflow: TextOverflow.ellipsis),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            IconButton(
              tooltip: favori ? 'Retirer des favoris' : 'Ajouter aux favoris',
              onPressed: onFavori,
              icon: Icon(
                favori ? Icons.star : Icons.star_border,
                color: favori ? AppColors.accent : null,
              ),
            ),
            PopupMenuButton<String>(
              tooltip: 'Actions',
              onSelected: (v) => switch (v) {
                'dupliquer' => onDupliquer(),
                'supprimer' => onSupprimer(),
                _ => null,
              },
              itemBuilder: (_) => const [
                PopupMenuItem(
                  value: 'dupliquer',
                  child: ListTile(
                    leading: Icon(Icons.copy_outlined),
                    title: Text('Dupliquer'),
                  ),
                ),
                PopupMenuItem(
                  value: 'supprimer',
                  child: ListTile(
                    leading: Icon(Icons.delete_outline, color: Colors.red),
                    title:
                        Text('Supprimer', style: TextStyle(color: Colors.red)),
                  ),
                ),
              ],
            ),
          ],
        ),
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
          Icon(Icons.assignment_outlined,
              size: 56, color: Colors.grey.shade300),
          const SizedBox(height: 12),
          Text('Aucun modèle de bilan',
              style: TextStyle(color: Colors.grey.shade500, fontSize: 15)),
          const SizedBox(height: 4),
          Text('Créez un modèle pour structurer vos bilans',
              style: TextStyle(color: Colors.grey.shade400, fontSize: 13)),
          const SizedBox(height: 16),
          OutlinedButton.icon(
            onPressed: onCreate,
            icon: const Icon(Icons.add),
            label: const Text('Nouveau modèle'),
          ),
        ],
      ),
    );
  }
}
