import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/date_input_formatter.dart';
import '../../../../core/utils/breakpoints.dart';
import '../../../../core/utils/ins_validator.dart';
import '../../../../core/utils/media_service.dart';
import '../../../../core/utils/text_utils.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/app_form_modal.dart';
import '../../../../core/widgets/corps_sans_app_bar.dart';
import '../../../../core/widgets/app_snackbar.dart';
import '../widgets/gender_selector.dart';
import '../../data/repositories/patient_repository.dart';
import '../../../../core/database/app_database.dart';

/// Écran principal — liste des patients.
class PatientsScreen extends ConsumerStatefulWidget {
  const PatientsScreen({super.key});

  @override
  ConsumerState<PatientsScreen> createState() => _PatientsScreenState();
}

class _PatientsScreenState extends ConsumerState<PatientsScreen> {
  final _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final query = _searchController.text;
    final patientsAsync = ref.watch(patientsSearchProvider(query));

    // Écran large : le rail indique déjà « Patients », pas d'AppBar ; le bouton
    // de tri passe sur la ligne de recherche.
    final large = estEcranLarge(context);
    final triBouton = IconButton(
      icon: const Icon(Icons.sort),
      tooltip: 'Trier',
      onPressed: () {},
    );

    final contenu = Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _searchController,
                    textInputAction: TextInputAction.search,
                    decoration: InputDecoration(
                      hintText: 'Rechercher un patient...',
                      prefixIcon: const Icon(Icons.search),
                      isDense: true,
                      // Croix d'effacement à droite, visible dès qu'il y a une
                      // recherche.
                      suffixIcon: query.isEmpty
                          ? null
                          : IconButton(
                              tooltip: 'Effacer',
                              icon: const Icon(Icons.close),
                              onPressed: () {
                                _searchController.clear();
                                setState(() {});
                              },
                            ),
                    ),
                    onChanged: (_) => setState(() {}),
                  ),
                ),
                if (large) triBouton,
              ],
            ),
          ),
          Expanded(
            child: patientsAsync.when(
              loading: () =>
                  const Center(child: CircularProgressIndicator.adaptive()),
              error: (e, _) =>
                  Center(child: Text('Une erreur est survenue.')),
              data: (patients) {
                if (patients.isEmpty) {
                  return _buildEmptyState(query);
                }
                return ListView.builder(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 12, vertical: 8),
                  itemCount: patients.length,
                  itemBuilder: (ctx, i) =>
                      _PatientCard(patient: patients[i]),
                );
              },
            ),
          ),
        ],
      );

    return Scaffold(
      appBar: large
          ? null
          : AppBar(
              title: const Text('Patients'),
              actions: [triBouton],
            ),
      body: large ? CorpsSansAppBar(child: contenu) : contenu,
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showAddPatientSheet(context),
        icon: const Icon(Icons.person_add),
        label: const Text('Nouveau patient'),
      ),
    );
  }

  Widget _buildEmptyState(String query) {
    if (query.isNotEmpty) {
      return Center(
        child: Text(
          'Aucun résultat pour "$query"',
          style: const TextStyle(color: Colors.grey),
        ),
      );
    }
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.people_outline, size: 80, color: Colors.grey.shade300),
          const SizedBox(height: 16),
          Text(
            'Aucun patient enregistré',
            style: Theme.of(context)
                .textTheme
                .titleMedium
                ?.copyWith(color: Colors.grey.shade500),
          ),
          const SizedBox(height: 8),
          const Text(
            'Appuyez sur + pour ajouter votre premier patient',
            style: TextStyle(color: Colors.grey),
          ),
        ],
      ),
    );
  }

  void _showAddPatientSheet(BuildContext context) {
    showAppFormModal(
      context: context,
      title: 'Nouveau patient',
      body: (_) => const _AddPatientSheet(),
    );
  }
}

// ── Card patient ─────────────────────────────────────────────────────────────

class _PatientCard extends ConsumerWidget {
  const _PatientCard({required this.patient});

  final Patient patient;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final dateFormatter = DateFormat('dd/MM/yyyy');

    return AppCard(
      onTap: () => context.go('/patients/${patient.id}'),
      child: ListTile(
        // Laisse l'InkWell d'AppCard décider du curseur (sinon le ListTile
        // sans onTap impose le curseur basique et masque le « main »).
        mouseCursor: MouseCursor.defer,
        leading: _AvatarThumb(patient: patient),
        title: Text(
          patient.nomAffichage,
          style: theme.textTheme.titleMedium
              ?.copyWith(fontWeight: FontWeight.w600),
        ),
        subtitle: Text(
          'Né(e) le ${dateFormatter.format(patient.dateNaissance)}',
          style: theme.textTheme.bodySmall,
        ),
        trailing: const Icon(Icons.chevron_right),
      ),
    );
  }
}

// ── Miniature avatar ─────────────────────────────────────────────────────────

class _AvatarThumb extends ConsumerWidget {
  const _AvatarThumb({required this.patient});
  final Patient patient;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final bytes = patient.avatarPath == null
        ? null
        : ref.watch(avatarBytesProvider(patient.avatarPath)).valueOrNull;
    return CircleAvatar(
      backgroundColor: AppColors.primary,
      backgroundImage: bytes != null ? MemoryImage(bytes) : null,
      child: bytes != null
          ? null
          : Text(
              patient.initiales,
              style: const TextStyle(
                  color: Colors.white, fontWeight: FontWeight.bold),
            ),
    );
  }
}

// ── Sheet création patient ────────────────────────────────────────────────────

class _AddPatientSheet extends ConsumerStatefulWidget {
  const _AddPatientSheet();

  @override
  ConsumerState<_AddPatientSheet> createState() => _AddPatientSheetState();
}

class _AddPatientSheetState extends ConsumerState<_AddPatientSheet> {
  final _formKey = GlobalKey<FormState>();
  final _nomController = TextEditingController();
  final _prenomController = TextEditingController();
  final _nirController = TextEditingController();
  final _emailController = TextEditingController();
  final _ddnController = TextEditingController();
  String? _sexe;
  bool _sexeTouchedByUser = false;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _nirController.addListener(_onNirChanged);
  }

  /// Pré-remplit le genre depuis le NIR tant que l'utilisateur n'a pas
  /// explicitement choisi une valeur.
  void _onNirChanged() {
    if (_sexeTouchedByUser) return;
    final sexeFromNir = InsValidator.sexeFromNir(_nirController.text);
    if (sexeFromNir != null && sexeFromNir != _sexe) {
      setState(() => _sexe = sexeFromNir);
    }
  }

  @override
  void dispose() {
    _nomController.dispose();
    _prenomController.dispose();
    _nirController.dispose();
    _emailController.dispose();
    _ddnController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Form(
      key: _formKey,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          TextFormField(
            controller: _nomController,
            decoration: const InputDecoration(
              labelText: 'Nom *',
              prefixIcon: Icon(Icons.person_outline),
            ),
            textCapitalization: TextCapitalization.characters,
            inputFormatters: [UpperCaseTextFormatter()],
            autovalidateMode: AutovalidateMode.onUserInteraction,
            validator: (v) =>
                v == null || v.trim().isEmpty ? 'Champ obligatoire' : null,
          ),
          const SizedBox(height: 12),
          TextFormField(
            controller: _prenomController,
            decoration: const InputDecoration(
              labelText: 'Prénom *',
              prefixIcon: Icon(Icons.person_outline),
            ),
            textCapitalization: TextCapitalization.words,
            inputFormatters: [NameCaseTextFormatter()],
            autovalidateMode: AutovalidateMode.onUserInteraction,
            validator: (v) =>
                v == null || v.trim().isEmpty ? 'Champ obligatoire' : null,
          ),
          const SizedBox(height: 12),
          TextFormField(
            controller: _ddnController,
            decoration: const InputDecoration(
              labelText: 'Date de naissance *',
              prefixIcon: Icon(Icons.cake_outlined),
              hintText: '13/10/1992',
            ),
            keyboardType: TextInputType.number,
            inputFormatters: [DateInputFormatter()],
            autovalidateMode: AutovalidateMode.onUserInteraction,
            validator: (v) {
              if (v == null || v.trim().isEmpty) return 'Champ obligatoire';
              return DateInputFormatter.validator(v);
            },
          ),
          const SizedBox(height: 12),
          TextFormField(
            controller: _nirController,
            decoration: InputDecoration(
              labelText: 'NIR (N° Sécurité Sociale)',
              prefixIcon: const Icon(Icons.badge_outlined),
              hintText: '1 23 45 67 890 123 45',
              suffixIcon: _nirController.text.isNotEmpty
                  ? IconButton(
                      icon: const Icon(Icons.clear, size: 18),
                      onPressed: () {
                        _nirController.clear();
                        setState(() {});
                      },
                    )
                  : null,
            ),
            keyboardType: TextInputType.text,
            inputFormatters: [NirInputFormatter()],
            autovalidateMode: AutovalidateMode.onUserInteraction,
            validator: InsValidator.validate,
            onChanged: (_) => setState(() {}),
          ),
          const SizedBox(height: 12),
          TextFormField(
            controller: _emailController,
            decoration: const InputDecoration(
              labelText: 'Email',
              prefixIcon: Icon(Icons.email_outlined),
              hintText: 'patient@exemple.fr',
            ),
            keyboardType: TextInputType.emailAddress,
            autovalidateMode: AutovalidateMode.onUserInteraction,
            validator: _emailValidator,
          ),
          const SizedBox(height: 16),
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
          SizedBox(
            width: double.infinity,
            child: FilledButton.icon(
              onPressed: _saving ? null : _savePatient,
              icon: _saving
                  ? const SizedBox(
                      width: 16,
                      height: 16,
                      child: CircularProgressIndicator.adaptive(
                          strokeWidth: 2,
                          valueColor:
                              AlwaysStoppedAnimation<Color>(Colors.white)))
                  : const Icon(Icons.check),
              label: const Text('Créer le patient'),
            ),
          ),
        ],
      ),
    );
  }

  static String? _emailValidator(String? v) {
    if (v == null || v.trim().isEmpty) return null;
    if (!RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(v.trim())) {
      return 'Adresse e-mail invalide';
    }
    return null;
  }

  Future<void> _savePatient() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _saving = true);
    try {
      final prenom = TextUtils.toNameCase(_prenomController.text);
      final nom = _nomController.text.trim().toUpperCase();
      final dateNaissance = DateInputFormatter.parse(_ddnController.text)!;
      final nir = _nirController.text.isEmpty
          ? null
          : InsValidator.clean(_nirController.text);
      final repo = ref.read(patientRepositoryProvider);

      // Détection de doublon avant insertion.
      final existing = await repo.findDuplicate(
        nom: nom,
        prenom: prenom,
        dateNaissance: dateNaissance,
        numeroSecu: nir,
      );
      if (existing != null) {
        if (!mounted) return;
        final confirm = await _confirmDuplicate(existing, nir);
        if (confirm != true) {
          if (mounted) setState(() => _saving = false);
          return;
        }
      }

      final id = await repo.create(
            nom: nom,
            prenom: prenom,
            dateNaissance: dateNaissance,
            sexe: _sexe,
            numeroSecu: nir,
            email: _emailController.text.isEmpty
                ? null
                : _emailController.text.trim(),
          );
      if (mounted) {
        // Messenger et routeur capturés avant la fermeture du modal.
        final messenger = ScaffoldMessenger.of(context);
        final routeur = GoRouter.of(context);
        Navigator.pop(context);
        showAppSnackBar(messenger, '$prenom $nom ajouté',
            type: TypeMessage.succes);
        // La fiche du patient s'ouvre (au lieu de rester sur la liste).
        routeur.go('/patients/$id');
      }
    } catch (e) {
      setState(() => _saving = false);
      if (mounted) {
        showAppSnackBar(ScaffoldMessenger.of(context), 'Une erreur est survenue.',
            type: TypeMessage.erreur);
      }
    }
  }

  /// Dialog d'avertissement en cas de doublon potentiel. Retourne true si
  /// l'utilisateur confirme la création malgré tout.
  Future<bool?> _confirmDuplicate(Patient existing, String? nir) {
    final sameNir =
        nir != null && nir.isNotEmpty && existing.numeroSecu == nir;
    final fmt = DateFormat('dd/MM/yyyy');
    return showAdaptiveDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog.adaptive(
        title: Text(sameNir
            ? 'NIR déjà enregistré'
            : 'Patient potentiellement existant'),
        content: Text(
          sameNir
              ? 'Un patient avec ce NIR existe déjà :\n'
                  '${existing.nom} ${existing.prenom} '
                  '(né(e) le ${fmt.format(existing.dateNaissance)}).\n\n'
                  'Créer quand même un nouveau patient ?'
              : 'Un patient avec les mêmes nom, prénom et date de naissance '
                  'existe déjà :\n'
                  '${existing.nom} ${existing.prenom} '
                  '(né(e) le ${fmt.format(existing.dateNaissance)}).\n\n'
                  'Créer quand même un nouveau patient ?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Annuler'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Créer quand même'),
          ),
        ],
      ),
    );
  }
}


