import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../bilan/data/repositories/bilan_tag_repository.dart';
import '../widgets/gestion_tags_view.dart';

/// Gestion des **tags de bilan** (R7.20), distincte des tags de traitement.
/// Supprimer un tag le retire de tous les bilans.
class TagsBilanSettingsScreen extends ConsumerWidget {
  const TagsBilanSettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final repo = ref.read(bilanTagRepositoryProvider);
    return GestionTagsView(
      titre: 'Tags de Bilan',
      tags: ref.watch(bilanTagsProvider).whenData((liste) => [
            for (final t in liste)
              TagVue(cle: t.uuid, nom: t.nom, couleur: t.couleur),
          ]),
      descriptionVide: 'Créez des tags pour classer vos bilans',
      avertissementSuppression: (t) =>
          'Le tag "${t.nom}" sera retiré de tous les bilans qui l\'utilisent.',
      onCreer: (nom, couleur) async {
        await repo.creer(nom: nom, couleur: couleur);
      },
      onModifier: (t, nom, couleur) =>
          repo.modifier(t.cle, nom: nom, couleur: couleur),
      onSupprimer: (t) => repo.supprimer(t.cle),
    );
  }
}
