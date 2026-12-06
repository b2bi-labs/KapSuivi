import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import '../../../../core/database/app_database.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/app_form_modal.dart';
import '../../../../core/widgets/app_snackbar.dart';
import '../../../../core/widgets/section_tab_bar.dart';
import '../../../patients/data/repositories/patient_repository.dart';
import '../../../patients/presentation/screens/patient_detail_screen.dart'
    show FichePatientVue;
import '../../../settings/presentation/widgets/ouvrir_gestion_tags.dart';
import '../../data/repositories/tag_repository.dart';
import '../../data/repositories/traitement_repository.dart';
import '../memo/onglet_memo.dart';
import '../suivi/onglet_suivi.dart';
import '../widgets/bilans_tab.dart';

/// Détail d'un traitement — sections Bilans / Exercices / Notes (rail interne).
class TraitementDetailScreen extends ConsumerStatefulWidget {
  const TraitementDetailScreen({
    super.key,
    required this.traitementId,
    required this.patientId,
  });
  final String traitementId;
  final String patientId;

  @override
  ConsumerState<TraitementDetailScreen> createState() =>
      _TraitementDetailScreenState();
}

class _TraitementDetailScreenState
    extends ConsumerState<TraitementDetailScreen> {
  int _selectedIndex = 0;

  @override
  Widget build(BuildContext context) {
    final id = int.tryParse(widget.traitementId);
    if (id == null) {
      return const Scaffold(body: Center(child: Text('Identifiant invalide')));
    }

    final patientId = int.tryParse(widget.patientId);
    final traitementAsync = ref.watch(traitementByIdProvider(id));
    final patient = patientId != null
        ? ref.watch(patientByIdProvider(patientId)).valueOrNull
        : null;

    return traitementAsync.when(
      loading: () =>
          const Scaffold(body: Center(child: CircularProgressIndicator.adaptive())),
      error: (e, _) => Scaffold(body: Center(child: Text('Une erreur est survenue.'))),
      data: (t) {
        if (t == null) {
          return Scaffold(
            appBar: AppBar(),
            body: const Center(child: Text('Traitement introuvable')),
          );
        }
        final fmt = DateFormat('dd/MM/yyyy');
        final tags = ref.watch(tagsForTraitementProvider(t.uuid)).valueOrNull ??
            const <TraitementTag>[];
        return Scaffold(
          appBar: AppBar(
            backgroundColor:
                t.estActif ? AppColors.primary : Colors.grey.shade600,
            foregroundColor: Colors.white,
            toolbarHeight: 72,
            title: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                // Nom du patient en premier (contexte)
                if (patient != null)
                  Text(
                    patient.nomComplet,
                    style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.normal,
                        color: Colors.white70),
                  ),
                // Titre + tags sur la même ligne
                Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Flexible(
                      child: Text(
                        t.titre,
                        style: const TextStyle(fontSize: 18),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    if (tags.isNotEmpty) ...[
                      const SizedBox(width: 8),
                      Flexible(
                        child: Wrap(
                          spacing: 6,
                          runSpacing: 4,
                          children: tags
                              .map((tag) => _AppBarTagChip(tag: tag))
                              .toList(),
                        ),
                      ),
                    ],
                  ],
                ),
                Text(
                  t.estActif
                      ? 'Actif · depuis le ${fmt.format(t.dateDebut)}'
                      : 'Clôturé le ${fmt.format(t.dateFin!)}',
                  style: const TextStyle(
                      fontSize: 12, fontWeight: FontWeight.normal),
                ),
              ],
            ),
            actions: [
              // Fiche patient en modal, pour marquer les champs à rappeler dans
              // le Mémo de ce traitement (memo-suivi R1).
              if (patientId != null)
                IconButton(
                  tooltip: 'Fiche patient',
                  icon: const Icon(Icons.assignment_ind_outlined),
                  onPressed: () => _ouvrirFichePatient(patientId, t.uuid),
                ),
              PopupMenuButton<String>(
                onSelected: (v) => _onMenuAction(v, id, t.estActif, t),
                itemBuilder: (_) => [
                  const PopupMenuItem(
                      value: 'editer',
                      child: ListTile(
                        leading: Icon(Icons.edit_outlined),
                        title: Text('Éditer'),
                      )),
                  if (t.estActif)
                    const PopupMenuItem(
                        value: 'cloturer',
                        child: ListTile(
                          leading: Icon(Icons.check_circle_outline),
                          title: Text('Clôturer'),
                        ))
                  else
                    const PopupMenuItem(
                        value: 'reouvrir',
                        child: ListTile(
                          leading: Icon(Icons.replay),
                          title: Text('Réouvrir'),
                        )),
                  const PopupMenuItem(
                      value: 'supprimer',
                      child: ListTile(
                        leading: Icon(Icons.delete_outline, color: Colors.red),
                        title: Text('Supprimer',
                            style: TextStyle(color: Colors.red)),
                      )),
                ],
              ),
            ],
          ),
          body: Column(
            children: [
              SectionTabBar(
                selectedIndex: _selectedIndex,
                onSelected: (i) => setState(() => _selectedIndex = i),
                tabs: const [
                  SectionTab(
                      icon: Icons.sticky_note_2_outlined, label: 'Mémo'),
                  SectionTab(icon: Icons.assignment_outlined, label: 'Bilans'),
                  SectionTab(icon: Icons.timeline_outlined, label: 'Suivi'),
                  SectionTab(
                      icon: Icons.fitness_center_outlined, label: 'Exercices'),
                ],
              ),
              const Divider(height: 1),
              Expanded(child: _buildSection(t, id, patientId)),
            ],
          ),
          // « Nouveau bilan » sur l'onglet Bilans. Mémo et Suivi n'ont pas de
          // bouton flottant (la note, le fil et sa barre de saisie portent
          // leurs propres actions) ; Exercices garde « Ajouter » (phase 4).
          floatingActionButton: _selectedIndex == 0 || _selectedIndex == 2
              ? null
              : FloatingActionButton.extended(
                  onPressed: _selectedIndex == 1 && patientId != null
                      ? () => ouvrirNouveauBilan(
                            context,
                            ref,
                            traitementUuid: t.uuid,
                            patientId: patientId,
                            traitementId: id,
                          )
                      : () {},
                  backgroundColor: AppColors.accent,
                  foregroundColor: Colors.white,
                  icon: const Icon(Icons.add),
                  label: Text(
                      _selectedIndex == 1 ? 'Nouveau bilan' : 'Ajouter'),
                ),
        );
      },
    );
  }

  Widget _buildSection(Traitement t, int id, int? patientId) {
    switch (_selectedIndex) {
      case 0:
        return OngletMemo(
          traitement: t,
          patientId: patientId,
          onOuvrirSuivi: () => setState(() => _selectedIndex = 2),
        );
      case 1:
        if (patientId == null) {
          return const _PlaceholderSection(
              icon: Icons.assignment_outlined, label: 'Patient introuvable');
        }
        return BilansTab(
          traitementUuid: t.uuid,
          patientId: patientId,
          traitementId: id,
        );
      case 2:
        return OngletSuivi(
          traitementUuid: t.uuid,
          patientId: patientId,
          traitementId: id,
        );
      default:
        return const _PlaceholderSection(
            icon: Icons.fitness_center_outlined,
            label: 'Exercices — Phase 4');
    }
  }

  /// Ouvre la fiche du patient dans un modal, en **mode mémo** : plus
  /// d'édition, une bascule d'épingle par champ (R1.1 à R1.3).
  Future<void> _ouvrirFichePatient(int patientId, String traitementUuid) {
    return showAppFormModal<void>(
      context: context,
      title: 'Fiche patient',
      maxWidth: 1000,
      // La fiche défile elle-même : hauteur bornée par le modal.
      scrollable: false,
      body: (_) => Consumer(builder: (context, ref, _) {
        final patient = ref.watch(patientByIdProvider(patientId)).valueOrNull;
        if (patient == null) {
          return const Center(child: CircularProgressIndicator.adaptive());
        }
        return FichePatientVue(
            patient: patient, memoTraitementUuid: traitementUuid);
      }),
    );
  }

  Future<void> _onMenuAction(
      String action, int id, bool estActif, Traitement t) async {
    final repo = ref.read(traitementRepositoryProvider);
    switch (action) {
      case 'editer':
        await showAppFormModal(
          context: context,
          title: 'Éditer le traitement',
          body: (_) => _EditTraitementSheet(traitement: t),
        );
        break;
      case 'cloturer':
        await repo.cloturer(id);
        break;
      case 'reouvrir':
        await repo.reouvrir(id);
        break;
      case 'supprimer':
        final confirm = await showAdaptiveDialog<bool>(
          context: context,
          builder: (dialogContext) => AlertDialog.adaptive(
            title: const Text('Supprimer ce traitement ?'),
            content: const Text(
                'Tous les bilans, exercices et notes associés seront également supprimés.'),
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
        if (confirm == true && mounted) {
          await repo.delete(id);
          if (mounted) context.pop();
        }
        break;
    }
  }
}

/// Chip compact d'un tag affiché dans l'AppBar (fond foncé).
class _AppBarTagChip extends StatelessWidget {
  const _AppBarTagChip({required this.tag});
  final TraitementTag tag;

  @override
  Widget build(BuildContext context) {
    final c = Color(tag.couleur);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: Colors.white24),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          CircleAvatar(backgroundColor: c, radius: 5),
          const SizedBox(width: 5),
          Text(
            tag.nom,
            style: const TextStyle(color: Colors.white, fontSize: 11),
          ),
        ],
      ),
    );
  }
}

class _PlaceholderSection extends StatelessWidget {
  const _PlaceholderSection({required this.icon, required this.label});
  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 56, color: Colors.grey.shade300),
          const SizedBox(height: 12),
          Text(label,
              style: TextStyle(color: Colors.grey.shade400, fontSize: 15)),
        ],
      ),
    );
  }
}

// ── Sheet édition traitement ─────────────────────────────────────────────────

/// Permet de modifier le titre et les tags d'un traitement existant.
class _EditTraitementSheet extends ConsumerStatefulWidget {
  const _EditTraitementSheet({required this.traitement});
  final Traitement traitement;

  @override
  ConsumerState<_EditTraitementSheet> createState() =>
      _EditTraitementSheetState();
}

class _EditTraitementSheetState extends ConsumerState<_EditTraitementSheet> {
  late final TextEditingController _titreCtrl;
  final Set<String> _selectedTagUuids = {};
  bool _tagsInitialized = false;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _titreCtrl = TextEditingController(text: widget.traitement.titre);
  }

  @override
  void dispose() {
    _titreCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final tagsAsync = ref.watch(tagsStreamProvider);
    // Pré-sélection des tags actuels du traitement (une seule fois), dès que
    // le stream a résolu la liste.
    ref.listen<AsyncValue<List<TraitementTag>>>(
      tagsForTraitementProvider(widget.traitement.uuid),
      (prev, next) {
        next.whenData((currentTags) {
          if (!_tagsInitialized && mounted) {
            setState(() {
              _tagsInitialized = true;
              _selectedTagUuids.addAll(currentTags.map((t) => t.uuid));
            });
          }
        });
      },
    );
    // Cas où le stream a déjà une valeur au premier build (seed synchrone).
    if (!_tagsInitialized) {
      final current =
          ref.read(tagsForTraitementProvider(widget.traitement.uuid)).valueOrNull;
      if (current != null) {
        _tagsInitialized = true;
        _selectedTagUuids.addAll(current.map((t) => t.uuid));
      }
    }

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
          TextField(
            controller: _titreCtrl,
            autofocus: true,
            decoration: const InputDecoration(
              labelText: 'Titre du traitement *',
              prefixIcon: Icon(Icons.title),
              hintText: 'Ex: Rééducation lombaire',
            ),
            textCapitalization: TextCapitalization.sentences,
            onChanged: (_) => setState(() {}),
          ),
          const SizedBox(height: 20),
          Row(
            children: [
              const Text('Tags', style: TextStyle(fontWeight: FontWeight.w600)),
              const Spacer(),
              TextButton.icon(
                icon: const Icon(Icons.settings, size: 16),
                label: const Text('Gérer'),
                onPressed: () => ouvrirGestionTagsTraitement(context),
              ),
            ],
          ),
          const SizedBox(height: 4),
          tagsAsync.when(
            loading: () => const SizedBox.shrink(),
            error: (_, _) => const SizedBox.shrink(),
            data: (tags) {
              if (tags.isEmpty) {
                return const Padding(
                  padding: EdgeInsets.symmetric(vertical: 8),
                  child: Text(
                    'Aucun tag. Créez-en dans les paramètres.',
                    style: TextStyle(color: Colors.grey, fontSize: 13),
                  ),
                );
              }
              return Wrap(
                spacing: 8,
                runSpacing: 8,
                children: tags.map((tag) {
                  final c = Color(tag.couleur);
                  final selected = _selectedTagUuids.contains(tag.uuid);
                  return FilterChip(
                    label: Text(
                      tag.nom,
                      style: TextStyle(
                        color: selected
                            ? AppColors.textPrimaryLight
                            : Colors.grey.shade600,
                        fontWeight:
                            selected ? FontWeight.w600 : FontWeight.normal,
                      ),
                    ),
                    selected: selected,
                    showCheckmark: false,
                    backgroundColor: Colors.grey.shade100,
                    avatar: CircleAvatar(
                      backgroundColor: selected ? c : Colors.grey.shade400,
                      radius: 8,
                    ),
                    selectedColor: c.withValues(alpha: 0.2),
                    side: BorderSide(
                        color: selected ? c : Colors.grey.shade300),
                    onSelected: (v) => setState(() {
                      if (v) {
                        _selectedTagUuids.add(tag.uuid);
                      } else {
                        _selectedTagUuids.remove(tag.uuid);
                      }
                    }),
                  );
                }).toList(),
              );
            },
          ),
          const SizedBox(height: 24),
          SizedBox(
            width: double.infinity,
            child: FilledButton.icon(
              onPressed: (_saving || _titreCtrl.text.trim().isEmpty)
                  ? null
                  : _save,
              icon: _saving
                  ? const SizedBox(
                      width: 16,
                      height: 16,
                      child: CircularProgressIndicator.adaptive(
                        strokeWidth: 2,
                        valueColor:
                            AlwaysStoppedAnimation<Color>(Colors.white),
                      ))
                  : const Icon(Icons.check),
              label: const Text('Enregistrer'),
            ),
          ),
        ],
    );
  }

  Future<void> _save() async {
    setState(() => _saving = true);
    try {
      final updated =
          widget.traitement.copyWith(titre: _titreCtrl.text.trim());
      await ref.read(traitementRepositoryProvider).updateTraitement(
            updated,
            tagUuids: _selectedTagUuids.toList(),
          );
      if (mounted) Navigator.pop(context);
    } catch (e) {
      setState(() => _saving = false);
      if (mounted) {
        showAppSnackBar(ScaffoldMessenger.of(context), 'Une erreur est survenue.',
            type: TypeMessage.erreur);
      }
    }
  }
}
