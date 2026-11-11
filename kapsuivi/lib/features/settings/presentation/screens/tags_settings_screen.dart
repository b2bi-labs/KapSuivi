import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../traitements/data/repositories/tag_repository.dart';
import '../widgets/gestion_tags_view.dart';

/// Écran de gestion des tags de traitement (création, édition, suppression).
/// Présentation partagée avec les tags de bilan : [GestionTagsView].
class TagsSettingsScreen extends ConsumerWidget {
  const TagsSettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tags = ref.watch(tagsStreamProvider);
    final repo = ref.read(tagRepositoryProvider);

    // Le dépôt identifie un tag par son `id` local : on le retrouve par `uuid`.
    Future<void> avecTag(
      TagVue vue,
      Future<void> Function(int id) action,
    ) async {
      for (final t in tags.valueOrNull ?? const []) {
        if (t.uuid == vue.cle) {
          await action(t.id);
          return;
        }
      }
    }

    return GestionTagsView(
      titre: 'Tags de Traitement',
      tags: tags.whenData((liste) => [
            for (final t in liste)
              TagVue(cle: t.uuid, nom: t.nom, couleur: t.couleur),
          ]),
      descriptionVide: 'Créez des tags pour catégoriser vos traitements',
      avertissementSuppression: (t) =>
          'Le tag "${t.nom}" sera retiré de tous les traitements qui l\'utilisent.',
      onCreer: (nom, couleur) async {
        await repo.create(nom: nom, couleur: couleur);
      },
      onModifier: (vue, nom, couleur) => avecTag(vue, (id) async {
        final tag = tags.valueOrNull!.firstWhere((t) => t.id == id);
        await repo.update(tag.copyWith(nom: nom, couleur: couleur));
      }),
      onSupprimer: (vue) => avecTag(vue, (id) async {
        await repo.delete(id);
      }),
    );
  }
}
