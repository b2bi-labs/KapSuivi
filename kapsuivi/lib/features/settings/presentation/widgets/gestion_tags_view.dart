import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/app_form_modal.dart';

/// Vue neutre d'un tag (nom, couleur ARGB) identifiée par [cle] : permet de
/// gérer avec le même écran les tags de traitement et les tags de bilan.
class TagVue {
  const TagVue({required this.cle, required this.nom, required this.couleur});

  final String cle;
  final String nom;
  final int couleur;
}

/// Écran de gestion d'une librairie de tags (liste, création, modification,
/// suppression avec confirmation), partagé par « Tags de traitement » et
/// « Tags de bilan » (design §10.13). Les accès aux données restent chez
/// l'appelant, par les rappels.
class GestionTagsView extends StatelessWidget {
  const GestionTagsView({
    super.key,
    required this.titre,
    required this.tags,
    required this.descriptionVide,
    required this.avertissementSuppression,
    required this.onCreer,
    required this.onModifier,
    required this.onSupprimer,
  });

  /// Titre de l'AppBar.
  final String titre;
  final AsyncValue<List<TagVue>> tags;

  /// Sous-titre de l'état vide (ex. « Créez des tags pour catégoriser… »).
  final String descriptionVide;

  /// Phrase de confirmation de suppression pour un tag.
  final String Function(TagVue tag) avertissementSuppression;

  final Future<void> Function(String nom, int couleur) onCreer;
  final Future<void> Function(TagVue tag, String nom, int couleur) onModifier;
  final Future<void> Function(TagVue tag) onSupprimer;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(titre)),
      body: tags.when(
        loading: () =>
            const Center(child: CircularProgressIndicator.adaptive()),
        error: (e, _) => const Center(child: Text('Une erreur est survenue.')),
        data: (liste) {
          if (liste.isEmpty) {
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
                  Text(descriptionVide,
                      style: const TextStyle(color: Colors.grey)),
                ],
              ),
            );
          }
          return ListView.separated(
            padding: const EdgeInsets.all(12),
            itemCount: liste.length,
            separatorBuilder: (_, _) => const SizedBox(height: 4),
            itemBuilder: (ctx, i) {
              final tag = liste[i];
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
                        onPressed: () => _formulaire(context, tag: tag),
                      ),
                      IconButton(
                        icon: const Icon(Icons.delete_outline,
                            color: Colors.red),
                        tooltip: 'Supprimer',
                        onPressed: () => _confirmerSuppression(context, tag),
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
        onPressed: () => _formulaire(context),
        icon: const Icon(Icons.add),
        label: const Text('Nouveau tag'),
      ),
    );
  }

  Future<void> _confirmerSuppression(BuildContext context, TagVue tag) async {
    final confirme = await showAdaptiveDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog.adaptive(
        title: const Text('Supprimer ce tag ?'),
        content: Text(avertissementSuppression(tag)),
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
    if (confirme == true) await onSupprimer(tag);
  }

  void _formulaire(BuildContext context, {TagVue? tag}) {
    showAppFormModal<void>(
      context: context,
      title: tag == null ? 'Nouveau tag' : 'Modifier le tag',
      body: (_) => _FormulaireTag(
        tag: tag,
        onEnregistrer: (nom, couleur) => tag == null
            ? onCreer(nom, couleur)
            : onModifier(tag, nom, couleur),
      ),
    );
  }
}

// ── Formulaire création / édition (showAppFormModal) ────────────────────────

class _FormulaireTag extends StatefulWidget {
  const _FormulaireTag({this.tag, required this.onEnregistrer});

  final TagVue? tag;
  final Future<void> Function(String nom, int couleur) onEnregistrer;

  @override
  State<_FormulaireTag> createState() => _FormulaireTagState();
}

class _FormulaireTagState extends State<_FormulaireTag> {
  late final TextEditingController _nom =
      TextEditingController(text: widget.tag?.nom ?? '');
  late int _couleur = widget.tag?.couleur ?? AppColors.palette.first;

  @override
  void dispose() {
    _nom.dispose();
    super.dispose();
  }

  Future<void> _enregistrer() async {
    final nom = _nom.text.trim();
    if (nom.isEmpty) return;
    await widget.onEnregistrer(nom, _couleur);
    if (mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final edition = widget.tag != null;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        TextField(
          controller: _nom,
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
          children: AppColors.palette.map((c) {
            final selectionnee = c == _couleur;
            return GestureDetector(
              onTap: () => setState(() => _couleur = c),
              child: Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: Color(c),
                  shape: BoxShape.circle,
                  border: selectionnee
                      ? Border.all(
                          color: Theme.of(context).colorScheme.onSurface,
                          width: 3)
                      : null,
                ),
                child: selectionnee
                    ? const Icon(Icons.check, color: Colors.white, size: 20)
                    : null,
              ),
            );
          }).toList(),
        ),
        const SizedBox(height: 20),
        FilledButton.icon(
          onPressed: _enregistrer,
          icon: const Icon(Icons.check),
          label: Text(edition ? 'Enregistrer' : 'Créer'),
        ),
      ],
    );
  }
}
