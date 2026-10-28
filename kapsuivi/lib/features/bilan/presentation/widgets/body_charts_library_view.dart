import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/database/app_database.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/app_form_modal.dart';
import '../../data/repositories/fond_body_chart_repository.dart';

/// Onglet « Body Charts » de la Base Bilan (R5) : librairie des fonds de body
/// chart. Affiche les fonds actifs, permet l'import d'un fond perso (NON
/// chiffré) et le masquage.
///
/// Aucun fond prédéfini n'est livré pour l'instant (infrastructure prête, images
/// à déposer ultérieurement dans `assets/body_charts/`).
class BodyChartsLibraryView extends ConsumerWidget {
  const BodyChartsLibraryView({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final fondsAsync = ref.watch(fondsBodyChartActifsProvider);

    return Scaffold(
      body: fondsAsync.when(
        loading: () =>
            const Center(child: CircularProgressIndicator.adaptive()),
        error: (e, _) => Center(child: Text('Erreur : $e')),
        data: (fonds) {
          if (fonds.isEmpty) {
            return _EmptyState(onImport: () => _import(context, ref));
          }
          return GridView.builder(
            padding: const EdgeInsets.fromLTRB(12, 12, 12, 90),
            gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
              maxCrossAxisExtent: 220,
              mainAxisSpacing: 12,
              crossAxisSpacing: 12,
              childAspectRatio: 0.82,
            ),
            itemCount: fonds.length,
            itemBuilder: (ctx, i) => _FondCard(
              fond: fonds[i],
              onMasquer: () => _masquer(context, ref, fonds[i]),
            ),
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
    final picked = await FilePicker.platform.pickFiles(
      type: FileType.image,
      withData: false,
    );
    final path = picked?.files.single.path;
    if (path == null) return;
    if (!context.mounted) return;

    final defaultName = picked!.files.single.name.split('.').first;
    final nom = await _askName(context, initial: defaultName);
    if (nom == null || nom.trim().isEmpty) return;

    await ref
        .read(fondBodyChartRepositoryProvider)
        .importer(File(path), nom: nom.trim());
  }

  Future<void> _masquer(
      BuildContext context, WidgetRef ref, FondBodyChart fond) async {
    final confirm = await showAdaptiveDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog.adaptive(
        title: const Text('Retirer ce fond ?'),
        content: Text(
            'Le fond « ${fond.nom} » sera retiré de la librairie. Les bilans '
            'qui l\'utilisent déjà ne sont pas affectés.'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: const Text('Annuler')),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            style: FilledButton.styleFrom(backgroundColor: Colors.red),
            child: const Text('Retirer'),
          ),
        ],
      ),
    );
    if (confirm == true) {
      await ref.read(fondBodyChartRepositoryProvider).supprimer(fond.uuid);
    }
  }

  Future<String?> _askName(BuildContext context, {required String initial}) {
    return showAppFormModal<String>(
      context: context,
      title: 'Nom du fond',
      body: (_) => _NomFondForm(initial: initial),
    );
  }
}

/// Formulaire de saisie du nom d'un fond (dans `showAppFormModal`).
class _NomFondForm extends StatefulWidget {
  const _NomFondForm({required this.initial});

  final String initial;

  @override
  State<_NomFondForm> createState() => _NomFondFormState();
}

class _NomFondFormState extends State<_NomFondForm> {
  late final TextEditingController _controller =
      TextEditingController(text: widget.initial);

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _submit() {
    final nom = _controller.text.trim();
    if (nom.isEmpty) return;
    Navigator.pop(context, nom);
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        TextField(
          controller: _controller,
          autofocus: true,
          textInputAction: TextInputAction.done,
          decoration: const InputDecoration(
            labelText: 'Nom',
            hintText: 'Ex. Corps face',
          ),
          onSubmitted: (_) => _submit(),
        ),
        const SizedBox(height: 20),
        FilledButton.icon(
          onPressed: _submit,
          icon: const Icon(Icons.check),
          label: const Text('Importer'),
        ),
      ],
    );
  }
}

class _FondCard extends StatelessWidget {
  const _FondCard({required this.fond, required this.onMasquer});

  final FondBodyChart fond;
  final VoidCallback onMasquer;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      padding: EdgeInsets.zero,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(
            child: ClipRRect(
              borderRadius:
                  const BorderRadius.vertical(top: Radius.circular(16)),
              child: Image.file(
                File(fond.imagePath),
                fit: BoxFit.contain,
                errorBuilder: (context, error, stack) => Container(
                  color: Colors.grey.shade100,
                  child: Icon(Icons.broken_image_outlined,
                      color: Colors.grey.shade400, size: 40),
                ),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 8, 4, 4),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    fond.nom,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontWeight: FontWeight.w600),
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.visibility_off_outlined, size: 20),
                  tooltip: 'Retirer de la librairie',
                  onPressed: onMasquer,
                ),
              ],
            ),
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
