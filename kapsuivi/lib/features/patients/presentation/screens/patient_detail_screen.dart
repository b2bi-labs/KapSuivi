import 'package:drift/drift.dart' show Value;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';
import '../../../../core/database/app_database.dart';
import '../../../../core/orthographe/champ_orthographe.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/app_form_modal.dart';
import '../../../../core/widgets/app_snackbar.dart';
import '../../../../core/widgets/instantanes_video.dart';
import '../../../../core/widgets/recadrage_image.dart';
import '../../../../core/widgets/section_tab_bar.dart';
import '../../../../core/utils/date_input_formatter.dart';
import '../../../../core/utils/ins_validator.dart';
import '../../../../core/utils/media_service.dart';
import '../../../../core/utils/text_utils.dart';
import '../../../settings/presentation/widgets/ouvrir_gestion_tags.dart';
import '../../../traitements/data/repositories/memo_repository.dart';
import '../../../traitements/data/repositories/tag_repository.dart';
import '../../../traitements/data/repositories/traitement_repository.dart';
import '../../../traitements/domain/memo_champs_patient.dart';
import '../../data/repositories/patient_repository.dart';
import '../widgets/gender_selector.dart';

/// Fiche complète d'un patient — onglets : Infos / Bilans / Exercices / Notes.
class PatientDetailScreen extends ConsumerWidget {
  const PatientDetailScreen({super.key, required this.patientId});

  final String patientId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final id = int.tryParse(patientId);
    if (id == null) {
      return const Scaffold(body: Center(child: Text('Identifiant invalide')));
    }

    final patientAsync = ref.watch(patientByIdProvider(id));

    return patientAsync.when(
      loading: () => const Scaffold(
        body: Center(child: CircularProgressIndicator.adaptive()),
      ),
      error: (e, _) => Scaffold(
        body: Center(child: Text('Une erreur est survenue.')),
      ),
      data: (patient) {
        if (patient == null) {
          return Scaffold(
            appBar: AppBar(),
            body: const Center(child: Text('Patient introuvable')),
          );
        }
        return _PatientDetailView(patient: patient);
      },
    );
  }
}

// ── Vue principale ───────────────────────────────────────────────────────────

class _PatientDetailView extends ConsumerStatefulWidget {
  const _PatientDetailView({required this.patient});
  final Patient patient;

  @override
  ConsumerState<_PatientDetailView> createState() => _PatientDetailViewState();
}

class _PatientDetailViewState extends ConsumerState<_PatientDetailView> {
  int _selectedIndex = 0;

  Future<void> _confirmDelete() async {
    final confirmed = await showAdaptiveDialog<bool>(
      context: context,
      useRootNavigator: true, // contourne le sous-navigateur du NestedScrollView
      builder: (dialogCtx) => AlertDialog.adaptive(
        title: const Text('Supprimer ce patient ?'),
        content: Text(
          'Cette action supprimera définitivement ${widget.patient.nomComplet} '
          'et tous ses documents. Elle est irréversible.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogCtx, false),
            child: const Text('Annuler'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogCtx, true),
            style: FilledButton.styleFrom(backgroundColor: Colors.red),
            child: const Text('Supprimer'),
          ),
        ],
      ),
    );
    if (confirmed == true && mounted) {
      await ref.read(patientRepositoryProvider).delete(widget.patient.id);
      if (mounted) context.go('/patients');
    }
  }

  @override
  Widget build(BuildContext context) {
    final p = widget.patient;

    // Bandeau primary → avatar en secondary (surbrillance)
    const avatarBg = AppColors.secondary;
    const avatarFg = AppColors.primaryDark;

    return Scaffold(
      body: Column(
        children: [
          // ── Bandeau condensé ──────────────────────────────────────────────
          _CondensedHeader(
            patient: p,
            avatarBg: avatarBg,
            avatarFg: avatarFg,
            age: _age(p.dateNaissance),
            onBack: () => context.pop(),
            onDelete: _confirmDelete,
            onAvatarTap: () => _pickAvatar(p),
          ),
          // ── Navigation horizontale ────────────────────────────────────────
          SectionTabBar(
            selectedIndex: _selectedIndex,
            onSelected: (i) => setState(() => _selectedIndex = i),
            tabs: const [
              SectionTab(
                  icon: Icons.medical_services_outlined, label: 'Traitements'),
              SectionTab(icon: Icons.info_outline, label: 'Infos'),
            ],
          ),
          const Divider(height: 1),
          // ── Contenu ───────────────────────────────────────────────────────
          Expanded(
            child: _selectedIndex == 0
                ? _TraitementsTab(patientId: p.id, patientUuid: p.uuid)
                : FichePatientVue(patient: p),
          ),
        ],
      ),
      floatingActionButton: _selectedIndex == 0
          ? FloatingActionButton.extended(
              onPressed: () => _showNewTraitementSheet(p.uuid),
              backgroundColor: AppColors.accent,
              foregroundColor: Colors.white,
              icon: const Icon(Icons.add),
              label: const Text('Nouveau traitement'),
            )
          : null,
    );
  }

  void _showNewTraitementSheet(String patientUuid) {
    showAppFormModal(
      context: context,
      title: 'Nouveau traitement',
      body: (_) => _NewTraitementSheet(patientUuid: patientUuid),
    );
  }

  Future<void> _pickAvatar(Patient patient) async {
    final result = await MediaService.showSourcePicker(context);
    if (!mounted || result.action == MediaPickerAction.cancelled) return;

    final media = ref.read(mediaServiceProvider);
    if (result.action == MediaPickerAction.delete) {
      if (patient.avatarPath != null) {
        await media.deleteMedia(patient.avatarPath!);
        await ref.read(patientRepositoryProvider).updateAvatar(patient.id, null);
      }
      return;
    }

    // Image d'avatar : caméra, galerie ou image extraite d'une vidéo.
    Uint8List? octets;
    if (result.action == MediaPickerAction.video) {
      final images = await choisirInstantanesVideo(context, ref,
          patientUuid: patient.uuid, max: 1, maxCote: 1024);
      octets = images == null || images.isEmpty ? null : images.first.octets;
    } else {
      octets = await media.choisirImageAvatar(
          result.action == MediaPickerAction.camera
              ? ImageSource.camera
              : ImageSource.gallery);
    }
    if (octets == null || !mounted) return;

    // Recadrage carré (l'avatar s'affiche dans un rond).
    final retenues = await recadrerSerie(
        context, [(octets: octets, ext: 'jpg')],
        ratio: 1);
    if (retenues.isEmpty || !mounted) return;

    final path = await media.saveAvatarBytes(patient.uuid, retenues.first.octets);
    if (mounted) {
      await ref.read(patientRepositoryProvider).updateAvatar(patient.id, path);
    }
  }


  String _age(DateTime dob) {
    final now = DateTime.now();
    int mois = (now.year - dob.year) * 12 + now.month - dob.month;
    if (now.day < dob.day) mois--;
    if (mois < 24) {
      if (mois >= 1) return '$mois mois';
      final jours = DateTime(now.year, now.month, now.day)
          .difference(DateTime(dob.year, dob.month, dob.day))
          .inDays;
      return jours <= 1 ? '$jours jour' : '$jours jours';
    }
    int age = now.year - dob.year;
    if (now.month < dob.month ||
        (now.month == dob.month && now.day < dob.day)) {
      age--;
    }
    return '$age ans';
  }
}

// ── Bandeau condensé ─────────────────────────────────────────────────────────

/// En-tête compact : flèche retour + avatar + nom + chips, sur une ligne.
/// Les chips passent en seconde ligne automatiquement (Wrap) si manque de place.
class _CondensedHeader extends StatelessWidget {
  const _CondensedHeader({
    required this.patient,
    required this.avatarBg,
    required this.avatarFg,
    required this.age,
    required this.onBack,
    required this.onDelete,
    required this.onAvatarTap,
  });

  final Patient patient;
  final Color avatarBg;
  final Color avatarFg;
  final String? age;
  final VoidCallback onBack;
  final VoidCallback onDelete;
  final VoidCallback onAvatarTap;

  @override
  Widget build(BuildContext context) {
    final p = patient;
    final chips = <Widget>[
      if (p.sexe != null)
        _InfoChip(
          label: switch (p.sexe) {
            'M' => 'Homme',
            'F' => 'Femme',
            'ND' => 'Non défini',
            _ => 'Non défini',
          },
          icon: switch (p.sexe) {
            'M' => Icons.male,
            'F' => Icons.female,
            _ => Icons.wc_outlined,
          },
        ),
      if (age != null)
        _InfoChip(label: age!, icon: Icons.cake_outlined),
    ];

    return Container(
      color: AppColors.primary,
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(4, 6, 8, 10),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              IconButton(
                icon: const Icon(Icons.arrow_back, color: Colors.white),
                tooltip: 'Retour',
                onPressed: onBack,
              ),
              _PatientAvatar(
                patient: p,
                radius: 22,
                avatarBg: avatarBg,
                avatarFg: avatarFg,
                onTap: onAvatarTap,
              ),
              const SizedBox(width: 12),
              // Nom + chips : Wrap pour retomber en 2e ligne si nécessaire
              Expanded(
                child: Wrap(
                  crossAxisAlignment: WrapCrossAlignment.center,
                  spacing: 8,
                  runSpacing: 4,
                  children: [
                    Text(
                      p.nomComplet,
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                        fontSize: 18,
                      ),
                    ),
                    ...chips,
                  ],
                ),
              ),
              IconButton(
                icon: const Icon(Icons.delete_outline, color: Color(0xFFFFB4AB)),
                tooltip: 'Supprimer',
                onPressed: onDelete,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ── Avatar cliquable ─────────────────────────────────────────────────────────

/// Avatar patient — affiche la photo (déchiffrée) si disponible, sinon les
/// initiales. Un badge caméra indique qu'il est cliquable.
class _PatientAvatar extends ConsumerWidget {
  const _PatientAvatar({
    required this.patient,
    required this.radius,
    required this.avatarBg,
    required this.avatarFg,
    this.onTap,
  });

  final Patient patient;
  final double radius;
  final Color avatarBg;
  final Color avatarFg;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final bytes = patient.avatarPath == null
        ? null
        : ref.watch(avatarBytesProvider(patient.avatarPath)).valueOrNull;

    return GestureDetector(
      onTap: onTap,
      child: Stack(
        children: [
          CircleAvatar(
            radius: radius,
            backgroundColor: avatarBg,
            backgroundImage: bytes != null ? MemoryImage(bytes) : null,
            child: bytes != null
                ? null
                : Text(
                    patient.initiales,
                    style: TextStyle(
                      fontSize: radius * 0.65,
                      fontWeight: FontWeight.bold,
                      color: avatarFg,
                    ),
                  ),
          ),
          if (onTap != null)
            Positioned(
              right: 0,
              bottom: 0,
              child: Container(
                width: radius * 0.75,
                height: radius * 0.75,
                decoration: BoxDecoration(
                  color: AppColors.accent,
                  shape: BoxShape.circle,
                  border: Border.all(color: Colors.white, width: 1.5),
                ),
                child: Icon(
                  Icons.camera_alt,
                  size: radius * 0.4,
                  color: Colors.white,
                ),
              ),
            ),
        ],
      ),
    );
  }
}

// ── Onglet Traitements ───────────────────────────────────────────────────────

class _TraitementsTab extends ConsumerWidget {
  const _TraitementsTab({required this.patientId, required this.patientUuid});

  /// id local du patient, uniquement pour construire la route.
  final int patientId;

  /// Identité stable du patient : clé des liens vers ses traitements.
  final String patientUuid;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final traitementsAsync =
        ref.watch(traitementsByPatientProvider(patientUuid));

    return traitementsAsync.when(
      loading: () => const Center(child: CircularProgressIndicator.adaptive()),
      error: (e, _) => Center(child: Text('Une erreur est survenue.')),
      data: (list) {
        if (list.isEmpty) {
          return Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.medical_services_outlined,
                    size: 72, color: Colors.grey.shade300),
                const SizedBox(height: 12),
                Text('Aucun traitement',
                    style: TextStyle(color: Colors.grey.shade500)),
                const SizedBox(height: 4),
                const Text('Appuyez sur + pour créer un traitement',
                    style: TextStyle(color: Colors.grey)),
              ],
            ),
          );
        }
        return ListView.builder(
          padding: const EdgeInsets.fromLTRB(12, 12, 12, 90),
          itemCount: list.length,
          itemBuilder: (ctx, i) => _TraitementCard(data: list[i], patientId: patientId),
        );
      },
    );
  }
}

class _TraitementCard extends StatelessWidget {
  const _TraitementCard({required this.data, required this.patientId});

  /// id local du patient (route de la fiche traitement).
  final int patientId;
  final TraitementAvecTags data;

  @override
  Widget build(BuildContext context) {
    final t = data.traitement;
    final fmt = DateFormat('dd/MM/yyyy');
    final theme = Theme.of(context);

    return AppCard(
      onTap: () =>
          context.push('/patients/$patientId/traitements/${t.id}'),
      padding: const EdgeInsets.all(16),
      child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      t.titre,
                      style: theme.textTheme.titleMedium
                          ?.copyWith(fontWeight: FontWeight.w600),
                    ),
                  ),
                  // Badge statut
                  Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: t.estActif
                          ? AppColors.success.withValues(alpha: 0.15)
                          : Colors.grey.withValues(alpha: 0.2),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      t.estActif ? 'Actif' : 'Clôturé',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: t.estActif
                            ? AppColors.success
                            : Colors.grey.shade700,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              Row(
                children: [
                  Icon(Icons.calendar_today_outlined,
                      size: 14, color: theme.hintColor),
                  const SizedBox(width: 4),
                  Text(
                    t.estActif
                        ? 'Depuis le ${fmt.format(t.dateDebut)}'
                        : '${fmt.format(t.dateDebut)} → ${fmt.format(t.dateFin!)}',
                    style: theme.textTheme.bodySmall,
                  ),
                ],
              ),
              if (data.tags.isNotEmpty) ...[
                const SizedBox(height: 10),
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: data.tags.map((tag) {
                    final c = Color(tag.couleur);
                    return Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color: c.withValues(alpha: 0.15),
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(color: c.withValues(alpha: 0.4)),
                      ),
                      child: Text(
                        tag.nom,
                        style: TextStyle(
                            fontSize: 12,
                            color: c,
                            fontWeight: FontWeight.w500),
                      ),
                    );
                  }).toList(),
                ),
              ],
            ],
      ),
    );
  }
}

// ── Sheet nouveau traitement ─────────────────────────────────────────────────

class _NewTraitementSheet extends ConsumerStatefulWidget {
  const _NewTraitementSheet({required this.patientUuid});
  final String patientUuid;

  @override
  ConsumerState<_NewTraitementSheet> createState() =>
      _NewTraitementSheetState();
}

class _NewTraitementSheetState extends ConsumerState<_NewTraitementSheet> {
  final _titreCtrl = TextEditingController();
  final Set<String> _selectedTagUuids = {};
  bool _saving = false;

  @override
  void dispose() {
    _titreCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final tagsAsync = ref.watch(tagsStreamProvider);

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
                          valueColor: AlwaysStoppedAnimation<Color>(
                              Colors.white),
                        ))
                  : const Icon(Icons.check),
              label: const Text('Créer le traitement'),
            ),
          ),
        ],
    );
  }

  Future<void> _save() async {
    setState(() => _saving = true);
    try {
      await ref.read(traitementRepositoryProvider).create(
            patientUuid: widget.patientUuid,
            titre: _titreCtrl.text,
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

// ── Chip décoratif dans le header ────────────────────────────────────────────

class _InfoChip extends StatelessWidget {
  const _InfoChip({required this.label, required this.icon});
  final String label;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: AppColors.secondary.withValues(alpha: 0.3),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.secondary.withValues(alpha: 0.6)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: Colors.white),
          const SizedBox(width: 4),
          Text(label,
              style: const TextStyle(color: Colors.white, fontSize: 12)),
        ],
      ),
    );
  }
}

// ── Fiche patient : 3 blocs en flex-wrap, édition par bloc ────────────────────

/// Corps de la fiche patient (3 blocs en flex-wrap). Deux modes :
///  - **normal** (onglet Infos de la fiche) : un crayon par bloc ouvre son
///    formulaire d'édition ;
///  - **mémo** ([memoTraitementUuid] renseigné, modal ouvert depuis un
///    traitement) : plus d'édition ; chaque ligne porte une **bascule mémo**
///    (épingle) qui marque le champ pour ce traitement. Une bascule n'écrit que
///    `traitement_memo_patient`, jamais la valeur du patient (spec `memo-suivi`,
///    R1.2, R1.3, R2.3). Tous les champs sont proposés, renseignés ou non.
class FichePatientVue extends ConsumerWidget {
  const FichePatientVue({
    super.key,
    required this.patient,
    this.memoTraitementUuid,
  });

  final Patient patient;

  /// `uuid` du traitement dont on règle le mémo ; null = fiche ordinaire.
  final String? memoTraitementUuid;

  static const double _blockMinWidth = 360;

  bool get _modeMemo => memoTraitementUuid != null;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final fmt = DateFormat('dd/MM/yyyy');
    final actifs = _modeMemo
        ? ref.watch(champsPatientMemoProvider(memoTraitementUuid!)).valueOrNull ??
            const <String>{}
        : null;

    final blocs = <Widget>[
      _buildAdministratif(context, ref, fmt, actifs),
      _buildSante(context, ref, actifs),
      _buildModeDeVie(context, ref, actifs),
    ];

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (_modeMemo)
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Text(
                'Épinglez les informations à rappeler dans le Mémo de ce '
                'traitement. La fiche du patient n\'est pas modifiée.',
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: AppColors.textSecondaryLight,
                    ),
              ),
            ),
          LayoutBuilder(
            builder: (context, constraints) {
              // Nombre de colonnes selon la largeur disponible.
              final columns =
                  (constraints.maxWidth / _blockMinWidth).floor().clamp(1, 3);
              if (columns == 1) {
                return Column(
                  children: [
                    for (final b in blocs)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: b,
                      ),
                  ],
                );
              }
              const spacing = 12.0;
              final itemWidth =
                  (constraints.maxWidth - spacing * (columns - 1)) / columns;
              return Wrap(
                spacing: spacing,
                runSpacing: spacing,
                children: [
                  for (final b in blocs)
                    SizedBox(width: itemWidth, child: b),
                ],
              );
            },
          ),
          const SizedBox(height: 12),
          Text(
            'Créé le ${fmt.format(patient.dateCreation)} · '
            'Modifié le ${fmt.format(patient.dateMiseAJour)}',
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: AppColors.textSecondaryLight,
                ),
            textAlign: TextAlign.center,
          ),
          // Espace du bouton flottant (fiche ordinaire seulement).
          SizedBox(height: _modeMemo ? 8 : 80),
        ],
      ),
    );
  }

  /// Ligne d'un champ : en mode mémo, avec sa bascule (épinglée si [actifs] la
  /// contient).
  _InfoRow _ligne(
    WidgetRef ref,
    Set<String>? actifs,
    ChampPatientMemo champ, {
    required String label,
    required String value,
    required IconData icon,
    bool copyable = false,
    bool multiline = false,
  }) {
    return _InfoRow(
      label: label,
      value: value,
      icon: icon,
      copyable: copyable,
      multiline: multiline,
      memo: actifs?.contains(champ.cle),
      onMemo: actifs == null
          ? null
          : (v) => ref
              .read(memoRepositoryProvider)
              .basculerChampPatientMemo(memoTraitementUuid!, champ.cle, v),
    );
  }

  // ── Bloc Administratif ────────────────────────────────────────────────────
  Widget _buildAdministratif(BuildContext context, WidgetRef ref,
      DateFormat fmt, Set<String>? actifs) {
    String genre() {
      switch (patient.sexe) {
        case 'M':
          return 'Homme';
        case 'F':
          return 'Femme';
        case 'ND':
          return 'Non défini';
        default:
          return '—';
      }
    }

    return _SectionCard(
      title: 'Administratif',
      icon: Icons.badge,
      accentColor: AppColors.primary,
      onEdit: _modeMemo ? null : () => _editAdministratif(context, ref),
      children: [
        _ligne(ref, actifs, ChampPatientMemo.nom,
            label: 'Nom', value: patient.nom, icon: Icons.badge_outlined),
        _ligne(ref, actifs, ChampPatientMemo.prenom,
            label: 'Prénom',
            value: patient.prenom,
            icon: Icons.person_outline),
        _ligne(ref, actifs, ChampPatientMemo.dateNaissance,
            label: 'Date de naissance',
            value: fmt.format(patient.dateNaissance),
            icon: Icons.cake_outlined),
        _ligne(ref, actifs, ChampPatientMemo.numeroSecu,
            label: 'NIR',
            value: patient.numeroSecu != null
                ? InsValidator.format(patient.numeroSecu!)
                : '—',
            icon: Icons.credit_card_outlined,
            copyable: patient.numeroSecu != null),
        _ligne(ref, actifs, ChampPatientMemo.email,
            label: 'Email',
            value: patient.email ?? '—',
            icon: Icons.email_outlined,
            copyable: patient.email != null),
        _ligne(ref, actifs, ChampPatientMemo.sexe,
            label: 'Genre', value: genre(), icon: Icons.wc_outlined),
      ],
    );
  }

  // ── Bloc Données de santé ────────────────────────────────────────────────
  Widget _buildSante(
      BuildContext context, WidgetRef ref, Set<String>? actifs) {
    final empty = patient.medecinTraitant == null &&
        patient.antecedents == null &&
        patient.antecedentsFamiliaux == null &&
        patient.traitementsEnCours == null;
    return _SectionCard(
      title: 'Données de santé',
      icon: Icons.local_hospital,
      accentColor: AppColors.accent,
      onEdit: _modeMemo ? null : () => _editSante(context, ref),
      children: [
        if (empty && !_modeMemo)
          const _EmptyField(label: 'Aucune donnée de santé renseignée')
        else ...[
          _ligne(ref, actifs, ChampPatientMemo.medecinTraitant,
              label: 'Médecin traitant',
              value: patient.medecinTraitant ?? '—',
              icon: Icons.medical_services_outlined),
          _ligne(ref, actifs, ChampPatientMemo.antecedents,
              label: 'Antécédents du patient',
              value: patient.antecedents ?? '—',
              icon: Icons.history_edu_outlined,
              multiline: true),
          _ligne(ref, actifs, ChampPatientMemo.antecedentsFamiliaux,
              label: 'Antécédents familiaux',
              value: patient.antecedentsFamiliaux ?? '—',
              icon: Icons.family_restroom_outlined,
              multiline: true),
          _ligne(ref, actifs, ChampPatientMemo.traitementsEnCours,
              label: 'Traitements',
              value: patient.traitementsEnCours ?? '—',
              icon: Icons.medication_outlined,
              multiline: true),
        ],
      ],
    );
  }

  // ── Bloc Mode de vie ──────────────────────────────────────────────────────
  Widget _buildModeDeVie(
      BuildContext context, WidgetRef ref, Set<String>? actifs) {
    final empty = patient.activiteProfession == null &&
        patient.loisirs == null &&
        patient.habitudesConsommation == null;
    return _SectionCard(
      title: 'Mode de vie',
      icon: Icons.self_improvement,
      accentColor: AppColors.secondaryDark,
      onEdit: _modeMemo ? null : () => _editModeDeVie(context, ref),
      children: [
        if (empty && !_modeMemo)
          const _EmptyField(label: 'Aucune information de mode de vie')
        else ...[
          _ligne(ref, actifs, ChampPatientMemo.activiteProfession,
              label: 'Activité / Profession',
              value: patient.activiteProfession ?? '—',
              icon: Icons.work_outline,
              multiline: true),
          _ligne(ref, actifs, ChampPatientMemo.loisirs,
              label: 'Loisirs',
              value: patient.loisirs ?? '—',
              icon: Icons.sports_esports_outlined,
              multiline: true),
          _ligne(ref, actifs, ChampPatientMemo.habitudesConsommation,
              label: 'Habitudes de consommation',
              value: patient.habitudesConsommation ?? '—',
              icon: Icons.local_bar_outlined,
              multiline: true),
        ],
      ],
    );
  }

  void _editAdministratif(BuildContext context, WidgetRef ref) {
    showAppFormModal(
      context: context,
      title: 'Administratif',
      body: (_) => _AdministratifForm(patient: patient),
    );
  }

  void _editSante(BuildContext context, WidgetRef ref) {
    showAppFormModal(
      context: context,
      title: 'Données de santé',
      body: (_) => _SanteForm(patient: patient),
    );
  }

  void _editModeDeVie(BuildContext context, WidgetRef ref) {
    showAppFormModal(
      context: context,
      title: 'Mode de vie',
      body: (_) => _ModeDeVieForm(patient: patient),
    );
  }
}
// ── Section card dual-tone ───────────────────────────────────────────────────

class _SectionCard extends StatelessWidget {
  const _SectionCard({
    required this.title,
    required this.icon,
    required this.accentColor,
    required this.children,
    this.onEdit,
  });

  final String title;
  final IconData icon;
  final Color accentColor;
  final List<Widget> children;

  /// Si fourni, affiche un bouton crayon à droite de l'en-tête.
  final VoidCallback? onEdit;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      decoration: BoxDecoration(
        color: isDark ? AppColors.cardDark : AppColors.cardLight,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isDark
              ? Colors.white.withValues(alpha: 0.07)
              : accentColor.withValues(alpha: 0.2),
        ),
        boxShadow: isDark
            ? null
            : [
                BoxShadow(
                  color: accentColor.withValues(alpha: 0.06),
                  blurRadius: 8,
                  offset: const Offset(0, 2),
                ),
              ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // En-tête dual-tone
          Container(
            padding:
                const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            decoration: BoxDecoration(
              color: accentColor.withValues(alpha: isDark ? 0.15 : 0.08),
              borderRadius:
                  const BorderRadius.vertical(top: Radius.circular(15)),
            ),
            child: Row(
              children: [
                Icon(icon, size: 20, color: accentColor),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    title,
                    style: TextStyle(
                      color: accentColor,
                      fontWeight: FontWeight.w600,
                      fontSize: 13,
                      letterSpacing: 0.5,
                    ),
                  ),
                ),
                if (onEdit != null)
                  IconButton(
                    icon: Icon(Icons.edit_outlined,
                        size: 18, color: accentColor),
                    tooltip: 'Modifier',
                    visualDensity: VisualDensity.compact,
                    padding: EdgeInsets.zero,
                    constraints:
                        const BoxConstraints(minWidth: 32, minHeight: 32),
                    onPressed: onEdit,
                  ),
              ],
            ),
          ),
          // Contenu
          Padding(
            padding: const EdgeInsets.all(4),
            child: Column(children: children),
          ),
        ],
      ),
    );
  }
}

// ── Ligne d'information ──────────────────────────────────────────────────────

class _InfoRow extends StatelessWidget {
  const _InfoRow({
    required this.label,
    required this.value,
    required this.icon,
    this.copyable = false,
    this.multiline = false,
    this.memo,
    this.onMemo,
  });

  final String label;
  final String value;
  final IconData icon;
  final bool copyable;
  final bool multiline;

  /// Mode mémo : le champ est épinglé (`true`), ou non (`false`) ; null hors
  /// de ce mode (pas de bascule).
  final bool? memo;
  final ValueChanged<bool>? onMemo;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final labelColor = isDark
        ? AppColors.textSecondaryDark
        : AppColors.textSecondaryLight;
    final valueColor = isDark
        ? AppColors.textPrimaryDark
        : AppColors.textPrimaryLight;

    return InkWell(
      borderRadius: BorderRadius.circular(12),
      onTap: copyable
          ? () {
              Clipboard.setData(ClipboardData(text: value));
              showAppSnackBar(ScaffoldMessenger.of(context), '$label copié',
                  duration: const Duration(seconds: 2));
            }
          : null,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        child: Row(
          crossAxisAlignment: multiline
              ? CrossAxisAlignment.start
              : CrossAxisAlignment.center,
          children: [
            Icon(icon, size: 20, color: labelColor),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (label.isNotEmpty)
                    Text(label,
                        style: theme.textTheme.labelSmall
                            ?.copyWith(color: labelColor)),
                  Text(
                    value,
                    style: theme.textTheme.bodyMedium
                        ?.copyWith(color: valueColor),
                  ),
                ],
              ),
            ),
            if (copyable)
              Icon(Icons.copy_outlined, size: 16, color: labelColor),
            if (memo != null)
              // Bascule mémo : épingle pleine sur pastille `secondary` quand
              // le champ est épinglé, comme les attributs d'un bloc de bilan.
              IconButton(
                key: ValueKey('memo-$label'),
                tooltip: memo!
                    ? 'Retirer du mémo du traitement'
                    : 'Épingler dans le mémo du traitement',
                isSelected: memo,
                icon: const Icon(Icons.push_pin_outlined, size: 20),
                selectedIcon: const Icon(Icons.push_pin, size: 20),
                style: IconButton.styleFrom(
                  foregroundColor:
                      memo! ? AppColors.primaryDark : labelColor,
                  backgroundColor: memo! ? AppColors.secondary : null,
                  visualDensity: VisualDensity.compact,
                ),
                onPressed: onMemo == null ? null : () => onMemo!(!memo!),
              ),
          ],
        ),
      ),
    );
  }
}

class _EmptyField extends StatelessWidget {
  const _EmptyField({required this.label});
  final String label;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
      child: Text(
        label,
        style: Theme.of(context).textTheme.bodySmall?.copyWith(
              color: AppColors.textSecondaryLight,
              fontStyle: FontStyle.italic,
            ),
      ),
    );
  }
}

// ── Sheet d'édition ──────────────────────────────────────────────────────────

// ── Formulaires d'édition par bloc ───────────────────────────────────────────

/// Champ de formulaire réutilisable par les formulaires de bloc patient.
Widget _patientField(
  BuildContext context,
  TextEditingController ctrl,
  String label,
  IconData icon, {
  TextInputType keyboard = TextInputType.text,
  TextCapitalization capitalization = TextCapitalization.none,
  bool required = false,
  int maxLines = 1,
  String? Function(String?)? validator,
  List<TextInputFormatter>? inputFormatters,
  Widget? suffixIcon,
  String? hintText,
  void Function(String)? onChanged,
  AutovalidateMode? autovalidateMode,
}) {
  return Padding(
    padding: const EdgeInsets.only(bottom: 12),
    // Correction orthographique seulement pour les blocs de texte libre.
    child: ChampOrthographe(
      child: TextFormField(
        controller: ctrl,
        decoration: InputDecoration(
          labelText: label,
          prefixIcon: Icon(icon),
          suffixIcon: suffixIcon,
          hintText: hintText,
          alignLabelWithHint: maxLines > 1,
        ),
        keyboardType: keyboard,
        textCapitalization: capitalization,
        maxLines: maxLines,
        contextMenuBuilder: maxLines > 1
            ? menuContextuelOrthographe
            : (context, state) => AdaptiveTextSelectionToolbar.editableText(
                  editableTextState: state,
                ),
        inputFormatters: inputFormatters,
        onChanged: onChanged,
        autovalidateMode: autovalidateMode,
        validator: validator ??
            (required
                ? (v) =>
                    v == null || v.trim().isEmpty ? 'Champ obligatoire' : null
                : null),
      ),
    ),
  );
}

/// Bouton d'enregistrement standard d'un formulaire de bloc.
Widget _saveButton({required bool saving, required VoidCallback? onPressed}) {
  return SizedBox(
    width: double.infinity,
    child: FilledButton.icon(
      onPressed: saving ? null : onPressed,
      icon: saving
          ? const SizedBox(
              width: 16,
              height: 16,
              child: CircularProgressIndicator.adaptive(
                strokeWidth: 2,
                valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
              ))
          : const Icon(Icons.check),
      label: const Text('Enregistrer'),
    ),
  );
}

// ── Bloc Administratif ────────────────────────────────────────────────────────

class _AdministratifForm extends ConsumerStatefulWidget {
  const _AdministratifForm({required this.patient});
  final Patient patient;

  @override
  ConsumerState<_AdministratifForm> createState() =>
      _AdministratifFormState();
}

class _AdministratifFormState extends ConsumerState<_AdministratifForm> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nomCtrl;
  late final TextEditingController _prenomCtrl;
  late final TextEditingController _ddnCtrl;
  late final TextEditingController _nirCtrl;
  late final TextEditingController _emailCtrl;
  String? _sexe;
  bool _sexeTouchedByUser = false;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    final p = widget.patient;
    _nomCtrl = TextEditingController(text: p.nom);
    _prenomCtrl = TextEditingController(text: p.prenom);
    _ddnCtrl = TextEditingController(
        text: DateInputFormatter.format(p.dateNaissance));
    _nirCtrl = TextEditingController(
        text: p.numeroSecu != null ? InsValidator.format(p.numeroSecu!) : '');
    _emailCtrl = TextEditingController(text: p.email ?? '');
    _sexe = p.sexe;
    _nirCtrl.addListener(_onNirChanged);
  }

  void _onNirChanged() {
    if (_sexeTouchedByUser) return;
    if (widget.patient.sexe != null) return; // ne pré-remplit que si null
    final s = InsValidator.sexeFromNir(_nirCtrl.text);
    if (s != null && s != _sexe) setState(() => _sexe = s);
  }

  @override
  void dispose() {
    _nomCtrl.dispose();
    _prenomCtrl.dispose();
    _ddnCtrl.dispose();
    _nirCtrl.dispose();
    _emailCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Form(
      key: _formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _patientField(context, _nomCtrl, 'Nom *', Icons.badge_outlined,
              capitalization: TextCapitalization.characters,
              required: true,
              autovalidateMode: AutovalidateMode.onUserInteraction,
              inputFormatters: [UpperCaseTextFormatter()]),
          _patientField(
              context, _prenomCtrl, 'Prénom *', Icons.person_outline,
              capitalization: TextCapitalization.words,
              required: true,
              autovalidateMode: AutovalidateMode.onUserInteraction,
              inputFormatters: [NameCaseTextFormatter()]),
          _patientField(
            context,
            _ddnCtrl,
            'Date de naissance *',
            Icons.cake_outlined,
            keyboard: TextInputType.number,
            hintText: '13/10/1992',
            inputFormatters: [DateInputFormatter()],
            autovalidateMode: AutovalidateMode.onUserInteraction,
            validator: (v) {
              if (v == null || v.trim().isEmpty) return 'Champ obligatoire';
              return DateInputFormatter.validator(v);
            },
          ),
          _patientField(
            context,
            _nirCtrl,
            'NIR (N° Sécurité Sociale)',
            Icons.credit_card_outlined,
            keyboard: TextInputType.text,
            inputFormatters: [NirInputFormatter()],
            autovalidateMode: AutovalidateMode.onUserInteraction,
            validator: InsValidator.validate,
            onChanged: (_) => setState(() {}),
            suffixIcon: _nirCtrl.text.isNotEmpty
                ? IconButton(
                    icon: const Icon(Icons.clear, size: 18),
                    onPressed: () {
                      _nirCtrl.clear();
                      setState(() {});
                    },
                  )
                : null,
          ),
          _patientField(context, _emailCtrl, 'Email', Icons.email_outlined,
              keyboard: TextInputType.emailAddress,
              autovalidateMode: AutovalidateMode.onUserInteraction,
              validator: (v) {
            if (v == null || v.trim().isEmpty) return null;
            if (!RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(v.trim())) {
              return 'Adresse e-mail invalide';
            }
            return null;
          }),
          const SizedBox(height: 4),
          const Text('Genre', style: TextStyle(fontWeight: FontWeight.w600)),
          const SizedBox(height: 8),
          GenderSelector(
            value: _sexe,
            onChanged: (v) => setState(() {
              _sexe = v;
              _sexeTouchedByUser = true;
            }),
          ),
          const SizedBox(height: 24),
          _saveButton(saving: _saving, onPressed: _save),
        ],
      ),
    );
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _saving = true);
    final updated = widget.patient.copyWith(
      nom: _nomCtrl.text.trim().toUpperCase(),
      prenom: TextUtils.toNameCase(_prenomCtrl.text),
      dateNaissance: DateInputFormatter.parse(_ddnCtrl.text)!,
      numeroSecu: Value(
          _nirCtrl.text.isEmpty ? null : InsValidator.clean(_nirCtrl.text)),
      email: Value(_emailCtrl.text.isEmpty ? null : _emailCtrl.text.trim()),
      sexe: Value(_sexe),
      dateMiseAJour: DateTime.now(),
    );
    await _persist(ref, context, updated, () => mounted, () {
      if (mounted) setState(() => _saving = false);
    });
  }
}

// ── Bloc Données de santé ──────────────────────────────────────────────────

class _SanteForm extends ConsumerStatefulWidget {
  const _SanteForm({required this.patient});
  final Patient patient;

  @override
  ConsumerState<_SanteForm> createState() => _SanteFormState();
}

class _SanteFormState extends ConsumerState<_SanteForm> {
  late final TextEditingController _medecinCtrl;
  late final ControleurOrthographe _antecedentsCtrl;
  late final ControleurOrthographe _antecedentsFamCtrl;
  late final ControleurOrthographe _traitementsCtrl;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    final p = widget.patient;
    _medecinCtrl = TextEditingController(text: p.medecinTraitant ?? '');
    _antecedentsCtrl = ControleurOrthographe(text: p.antecedents ?? '');
    _antecedentsFamCtrl =
        ControleurOrthographe(text: p.antecedentsFamiliaux ?? '');
    _traitementsCtrl =
        ControleurOrthographe(text: p.traitementsEnCours ?? '');
  }

  @override
  void dispose() {
    _medecinCtrl.dispose();
    _antecedentsCtrl.dispose();
    _antecedentsFamCtrl.dispose();
    _traitementsCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _patientField(context, _medecinCtrl, 'Médecin traitant',
            Icons.medical_services_outlined),
        _patientField(context, _antecedentsCtrl, 'Antécédents du patient',
            Icons.history_edu_outlined,
            maxLines: 4),
        _patientField(context, _antecedentsFamCtrl, 'Antécédents familiaux',
            Icons.family_restroom_outlined,
            maxLines: 4),
        _patientField(context, _traitementsCtrl, 'Traitements',
            Icons.medication_outlined,
            maxLines: 4),
        const SizedBox(height: 12),
        _saveButton(saving: _saving, onPressed: _save),
      ],
    );
  }

  Future<void> _save() async {
    setState(() => _saving = true);
    String? v(TextEditingController c) =>
        c.text.trim().isEmpty ? null : c.text.trim();
    final updated = widget.patient.copyWith(
      medecinTraitant: Value(v(_medecinCtrl)),
      antecedents: Value(v(_antecedentsCtrl)),
      antecedentsFamiliaux: Value(v(_antecedentsFamCtrl)),
      traitementsEnCours: Value(v(_traitementsCtrl)),
      dateMiseAJour: DateTime.now(),
    );
    await _persist(ref, context, updated, () => mounted, () {
      if (mounted) setState(() => _saving = false);
    });
  }
}

// ── Bloc Mode de vie ────────────────────────────────────────────────────────

class _ModeDeVieForm extends ConsumerStatefulWidget {
  const _ModeDeVieForm({required this.patient});
  final Patient patient;

  @override
  ConsumerState<_ModeDeVieForm> createState() => _ModeDeVieFormState();
}

class _ModeDeVieFormState extends ConsumerState<_ModeDeVieForm> {
  late final ControleurOrthographe _activiteCtrl;
  late final ControleurOrthographe _loisirsCtrl;
  late final ControleurOrthographe _habitudesCtrl;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    final p = widget.patient;
    _activiteCtrl = ControleurOrthographe(text: p.activiteProfession ?? '');
    _loisirsCtrl = ControleurOrthographe(text: p.loisirs ?? '');
    _habitudesCtrl =
        ControleurOrthographe(text: p.habitudesConsommation ?? '');
  }

  @override
  void dispose() {
    _activiteCtrl.dispose();
    _loisirsCtrl.dispose();
    _habitudesCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _patientField(context, _activiteCtrl, 'Activité / Profession',
            Icons.work_outline,
            maxLines: 3),
        _patientField(
            context, _loisirsCtrl, 'Loisirs', Icons.sports_esports_outlined,
            maxLines: 3),
        _patientField(context, _habitudesCtrl, 'Habitudes de consommation',
            Icons.local_bar_outlined,
            maxLines: 3),
        const SizedBox(height: 12),
        _saveButton(saving: _saving, onPressed: _save),
      ],
    );
  }

  Future<void> _save() async {
    setState(() => _saving = true);
    String? v(TextEditingController c) =>
        c.text.trim().isEmpty ? null : c.text.trim();
    final updated = widget.patient.copyWith(
      activiteProfession: Value(v(_activiteCtrl)),
      loisirs: Value(v(_loisirsCtrl)),
      habitudesConsommation: Value(v(_habitudesCtrl)),
      dateMiseAJour: DateTime.now(),
    );
    await _persist(ref, context, updated, () => mounted, () {
      if (mounted) setState(() => _saving = false);
    });
  }
}

/// Persistance commune aux 3 formulaires de bloc : update + feedback.
Future<void> _persist(
  WidgetRef ref,
  BuildContext context,
  Patient updated,
  bool Function() isMounted,
  VoidCallback onError,
) async {
  // Capture les API dépendantes du contexte avant l'await asynchrone.
  final navigator = Navigator.of(context);
  final messenger = ScaffoldMessenger.of(context);
  try {
    await ref.read(patientRepositoryProvider).update(updated);
    if (isMounted()) {
      navigator.pop();
      showAppSnackBar(messenger, 'Patient mis à jour',
          type: TypeMessage.succes);
    }
  } catch (e) {
    onError();
    if (isMounted()) {
      showAppSnackBar(messenger, 'Une erreur est survenue.',
          type: TypeMessage.erreur);
    }
  }
}

