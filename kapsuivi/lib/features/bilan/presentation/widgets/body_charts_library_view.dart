import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/database/app_database.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/media_service.dart';
import '../../../../core/utils/text_utils.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/app_form_modal.dart';
import '../../../../core/widgets/app_search_field.dart';
import '../../data/repositories/fond_body_chart_repository.dart';
import 'nom_form.dart';

/// Onglet « Body Charts » de la Base Bilan (R5) : librairie des fonds de body
/// chart. Affiche les fonds actifs en grille et permet l'import d'un fond perso
/// (NON chiffré). Un clic sur une carte ouvre le détail grand format (image,
/// renommage, suppression = masquage).
///
/// Aucun fond prédéfini n'est livré pour l'instant (infrastructure prête, images
/// à déposer ultérieurement dans `assets/body_charts/`).
class BodyChartsLibraryView extends ConsumerStatefulWidget {
  const BodyChartsLibraryView({super.key});

  @override
  ConsumerState<BodyChartsLibraryView> createState() =>
      _BodyChartsLibraryViewState();
}

class _BodyChartsLibraryViewState extends ConsumerState<BodyChartsLibraryView> {
  String _requete = '';

  @override
  Widget build(BuildContext context) {
    final fondsAsync = ref.watch(fondsBodyChartActifsProvider);

    return Scaffold(
      body: fondsAsync.when(
        loading: () =>
            const Center(child: CircularProgressIndicator.adaptive()),
        error: (e, _) => const Center(child: Text('Une erreur est survenue.')),
        data: (fonds) {
          if (fonds.isEmpty) {
            return _EmptyState(onImport: () => _import(context, ref));
          }
          final filtres = [
            for (final f in fonds)
              if (TextUtils.correspond(f.nom, _requete)) f,
          ];
          return Column(
            children: [
              AppSearchField(
                hint: 'Rechercher un body chart...',
                onChanged: (v) => setState(() => _requete = v),
              ),
              Expanded(
                child: filtres.isEmpty
                    ? AucunResultat(requete: _requete)
                    : GridView.builder(
                        padding: const EdgeInsets.fromLTRB(12, 4, 12, 90),
                        gridDelegate:
                            const SliverGridDelegateWithMaxCrossAxisExtent(
                          maxCrossAxisExtent: 220,
                          mainAxisSpacing: 12,
                          crossAxisSpacing: 12,
                          childAspectRatio: 0.82,
                        ),
                        itemCount: filtres.length,
                        itemBuilder: (ctx, i) => _FondCard(
                          fond: filtres[i],
                          onTap: () => _ouvrirDetail(context, filtres[i]),
                        ),
                      ),
              ),
            ],
          );
        },
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _import(context, ref),
        backgroundColor: AppColors.accent,
        foregroundColor: Colors.white,
        icon: const Icon(Icons.add_photo_alternate_outlined),
        label: const Text('Importer un fond'),
      ),
    );
  }

  Future<void> _import(BuildContext context, WidgetRef ref) async {
    final picked = await FilePicker.pickFile(type: FileType.image);
    if (picked == null || !context.mounted) return;

    final defaultName = picked.name.split('.').first;
    final nom = await _askName(context, initial: defaultName);
    if (nom == null || nom.trim().isEmpty) return;

    // Le sélecteur ne donne pas toujours un chemin (URI content:// sous
    // Android) : à défaut, copie temporaire, supprimée après l'import.
    final path = picked.path;
    File? copie;
    if (path == null) {
      copie = File('${Directory.systemTemp.path}/fond_${DateTime.now().microsecondsSinceEpoch}_${picked.name}');
      await copie.writeAsBytes(await picked.readAsBytes());
    }
    try {
      await ref
          .read(fondBodyChartRepositoryProvider)
          .importer(copie ?? File(path!), nom: nom.trim());
    } finally {
      if (copie != null && await copie.exists()) await copie.delete();
    }
  }

  /// Ouvre le détail d'un fond (grand format) : image, renommage, suppression.
  Future<void> _ouvrirDetail(BuildContext context, FondBodyChart fond) {
    return showAppFormModal<void>(
      context: context,
      title: 'Body chart',
      maxWidth: 900,
      body: (_) => _FondDetailForm(fond: fond),
    );
  }

  Future<String?> _askName(BuildContext context, {required String initial}) {
    return showAppFormModal<String>(
      context: context,
      title: 'Nom du fond',
      body: (_) => NomForm(
        initial: initial,
        hint: 'Ex. Corps face',
        actionLabel: 'Importer',
      ),
    );
  }
}

/// Carte d'un fond dans la grille : miniature + nom. Toute la carte est
/// cliquable et ouvre le détail.
class _FondCard extends StatelessWidget {
  const _FondCard({required this.fond, required this.onTap});

  final FondBodyChart fond;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(
            child: Padding(
              padding: const EdgeInsets.all(8),
              child: _FondImage(path: fond.imagePath),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
            child: Text(
              fond.nom,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
          ),
        ],
      ),
    );
  }
}

/// Image d'un fond (fichier NON chiffré), avec repli si le fichier est absent.
class _FondImage extends ConsumerWidget {
  const _FondImage({required this.path});

  final String path;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final erreur = Container(
      color: Colors.grey.shade100,
      alignment: Alignment.center,
      child: Icon(Icons.broken_image_outlined,
          color: Colors.grey.shade400, size: 40),
    );
    return ref.watch(octetsFondProvider(path)).when(
      data: (octets) => octets == null
          ? erreur
          : Image.memory(octets,
              fit: BoxFit.contain, errorBuilder: (_, _, _) => erreur),
      loading: () => const SizedBox.shrink(),
      error: (_, _) => erreur,
    );
  }
}

/// Détail d'un fond (dans `showAppFormModal` grand format) : image en entier,
/// renommage et suppression.
class _FondDetailForm extends ConsumerStatefulWidget {
  const _FondDetailForm({required this.fond});

  final FondBodyChart fond;

  @override
  ConsumerState<_FondDetailForm> createState() => _FondDetailFormState();
}

class _FondDetailFormState extends ConsumerState<_FondDetailForm> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nomCtrl =
      TextEditingController(text: widget.fond.nom);
  bool _busy = false;

  @override
  void dispose() {
    _nomCtrl.dispose();
    super.dispose();
  }

  Future<void> _enregistrer() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _busy = true);
    final nom = _nomCtrl.text.trim();
    if (nom != widget.fond.nom) {
      await ref
          .read(fondBodyChartRepositoryProvider)
          .renommer(widget.fond.uuid, nom);
    }
    if (mounted) Navigator.pop(context);
  }

  Future<void> _supprimer() async {
    final confirm = await showAdaptiveDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog.adaptive(
        title: const Text('Supprimer ce fond ?'),
        content: Text(
            'Le fond « ${widget.fond.nom} » sera retiré de la librairie. Les '
            'bilans qui l\'utilisent déjà ne sont pas affectés.'),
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
    if (confirm != true || !mounted) return;
    setState(() => _busy = true);
    await ref
        .read(fondBodyChartRepositoryProvider)
        .supprimer(widget.fond.uuid);
    if (mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final imageHeight = MediaQuery.sizeOf(context).height * 0.55;

    return Form(
      key: _formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Image en entier, grand format.
          Container(
            height: imageHeight,
            decoration: BoxDecoration(
              color: Colors.grey.shade50,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: Colors.grey.shade300),
            ),
            padding: const EdgeInsets.all(8),
            child: _FondImage(path: widget.fond.imagePath),
          ),
          const SizedBox(height: 20),
          TextFormField(
            controller: _nomCtrl,
            enabled: !_busy,
            autovalidateMode: AutovalidateMode.onUserInteraction,
            textInputAction: TextInputAction.done,
            decoration: const InputDecoration(labelText: 'Nom'),
            validator: (v) =>
                (v == null || v.trim().isEmpty) ? 'Nom obligatoire' : null,
            onFieldSubmitted: (_) => _enregistrer(),
          ),
          const SizedBox(height: 20),
          Row(
            children: [
              OutlinedButton.icon(
                onPressed: _busy ? null : _supprimer,
                style: OutlinedButton.styleFrom(
                  foregroundColor: Colors.red,
                  side: const BorderSide(color: Colors.red),
                ),
                icon: const Icon(Icons.delete_outline),
                label: const Text('Supprimer'),
              ),
              const Spacer(),
              FilledButton.icon(
                onPressed: _busy ? null : _enregistrer,
                icon: const Icon(Icons.check),
                label: const Text('Enregistrer'),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState({required this.onImport});

  final VoidCallback onImport;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.accessibility_new_outlined,
              size: 56, color: Colors.grey.shade300),
          const SizedBox(height: 12),
          Text('Aucun fond de body chart',
              style: TextStyle(color: Colors.grey.shade500, fontSize: 15)),
          const SizedBox(height: 4),
          Text('Importez un schéma pour commencer',
              style: TextStyle(color: Colors.grey.shade400, fontSize: 13)),
          const SizedBox(height: 16),
          OutlinedButton.icon(
            onPressed: onImport,
            icon: const Icon(Icons.add_photo_alternate_outlined),
            label: const Text('Importer un fond'),
          ),
        ],
      ),
    );
  }
}
