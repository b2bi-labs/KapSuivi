import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/database/app_database.dart';
import '../../../traitements/data/repositories/tag_repository.dart';

/// Écran de gestion des tags de traitement (création, édition, suppression).
class TagsSettingsScreen extends ConsumerWidget {
  const TagsSettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tagsAsync = ref.watch(tagsStreamProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Tags de traitement')),
      body: tagsAsync.when(
        loading: () => const Center(child: CircularProgressIndicator.adaptive()),
        error: (e, _) => Center(child: Text('Une erreur est survenue.')),
        data: (tags) {
          if (tags.isEmpty) {
            return Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.label_outline,
                      size: 72, color: Colors.grey.shade300),
                  const SizedBox(height: 12),
                  Text('Aucun tag créé',
                      style: TextStyle(color: Colors.grey.shade500)),
                  const SizedBox(height: 4),
                  const Text(
                    'Créez des tags pour catégoriser vos traitements',
                    style: TextStyle(color: Colors.grey),
                  ),
                ],
              ),
            );
          }
          return ListView.separated(
            padding: const EdgeInsets.all(12),
            itemCount: tags.length,
            separatorBuilder: (_, _) => const SizedBox(height: 4),
            itemBuilder: (ctx, i) {
              final tag = tags[i];
              return Card(
                child: ListTile(
                  leading: Container(
                    width: 28,
                    height: 28,
                    decoration: BoxDecoration(
                      color: Color(tag.couleur),
                      shape: BoxShape.circle,
                    ),
                  ),
                  title: Text(tag.nom),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton(
                        icon: const Icon(Icons.edit_outlined),
                        tooltip: 'Modifier',
                        onPressed: () => _showTagDialog(context, ref, tag: tag),
                      ),
                      IconButton(
                        icon: const Icon(Icons.delete_outline,
                            color: Colors.red),
                        tooltip: 'Supprimer',
                        onPressed: () => _confirmDelete(context, ref, tag),
                      ),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showTagDialog(context, ref),
        icon: const Icon(Icons.add),
        label: const Text('Nouveau tag'),
      ),
    );
  }

  Future<void> _confirmDelete(
      BuildContext context, WidgetRef ref, TraitementTag tag) async {
    final confirm = await showAdaptiveDialog<bool>(
      context: context,
      builder: (_) => AlertDialog.adaptive(
        title: const Text('Supprimer ce tag ?'),
        content: Text(
            'Le tag "${tag.nom}" sera retiré de tous les traitements qui l\'utilisent.'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Annuler')),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            style: FilledButton.styleFrom(backgroundColor: Colors.red),
            child: const Text('Supprimer'),
          ),
        ],
      ),
    );
    if (confirm == true) {
      await ref.read(tagRepositoryProvider).delete(tag.id);
    }
  }

  void _showTagDialog(BuildContext context, WidgetRef ref,
      {TraitementTag? tag}) {
    showAdaptiveDialog(
      context: context,
      builder: (_) => _TagDialog(tag: tag),
    );
  }
}

// ── Dialog création/édition de tag ───────────────────────────────────────────

class _TagDialog extends ConsumerStatefulWidget {
  const _TagDialog({this.tag});
  final TraitementTag? tag;

  @override
  ConsumerState<_TagDialog> createState() => _TagDialogState();
}

class _TagDialogState extends ConsumerState<_TagDialog> {
  late final TextEditingController _nomCtrl;
  late int _couleur;

  // Palette Material Design (couleurs principales, teinte 500)
  static const _palette = [
    0xFFF44336, // Red
    0xFFE91E63, // Pink
    0xFF9C27B0, // Purple
    0xFF673AB7, // Deep Purple
    0xFF3F51B5, // Indigo
    0xFF2196F3, // Blue
    0xFF03A9F4, // Light Blue
    0xFF009688, // Teal
    0xFF4CAF50, // Green
    0xFFFF9800, // Orange
    0xFF795548, // Brown
    0xFF607D8B, // Blue Grey
  ];

  @override
  void initState() {
    super.initState();
    _nomCtrl = TextEditingController(text: widget.tag?.nom ?? '');
    _couleur = widget.tag?.couleur ?? _palette.first;
  }

  @override
  void dispose() {
    _nomCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isEdit = widget.tag != null;
    return AlertDialog.adaptive(
      title: Text(isEdit ? 'Modifier le tag' : 'Nouveau tag'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          TextField(
            controller: _nomCtrl,
            autofocus: true,
            decoration: const InputDecoration(
              labelText: 'Nom du tag',
              prefixIcon: Icon(Icons.label_outline),
            ),
            textCapitalization: TextCapitalization.sentences,
          ),
          const SizedBox(height: 20),
          const Text('Couleur', style: TextStyle(fontWeight: FontWeight.w600)),
          const SizedBox(height: 8),
          Wrap(
            spacing: 10,
            runSpacing: 10,
            children: _palette.map((c) {
              final selected = c == _couleur;
              return GestureDetector(
                onTap: () => setState(() => _couleur = c),
                child: Container(
                  width: 36,
                  height: 36,
                  decoration: BoxDecoration(
                    color: Color(c),
                    shape: BoxShape.circle,
                    border: selected
                        ? Border.all(
                            color: Theme.of(context).colorScheme.onSurface,
                            width: 3)
                        : null,
                  ),
                  child: selected
                      ? const Icon(Icons.check, color: Colors.white, size: 20)
                      : null,
                ),
              );
            }).toList(),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Annuler'),
        ),
        FilledButton(
          onPressed: _save,
          child: Text(isEdit ? 'Enregistrer' : 'Créer'),
        ),
      ],
    );
  }

  Future<void> _save() async {
    final nom = _nomCtrl.text.trim();
    if (nom.isEmpty) return;

    final repo = ref.read(tagRepositoryProvider);
    if (widget.tag != null) {
      await repo.update(widget.tag!.copyWith(nom: nom, couleur: _couleur));
    } else {
      await repo.create(nom: nom, couleur: _couleur);
    }
    if (mounted) Navigator.pop(context);
  }
}
