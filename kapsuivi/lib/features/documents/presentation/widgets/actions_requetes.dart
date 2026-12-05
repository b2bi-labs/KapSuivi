import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/database/app_database.dart';
import '../../../../core/widgets/app_form_modal.dart';
import '../../../../core/widgets/app_snackbar.dart';
import '../../data/models/filtre_documents.dart';
import '../../data/repositories/requete_document_repository.dart';
import '../providers/filtre_documents_provider.dart';
import 'requete_nom_form.dart';

/// Applique une requête favorite : son filtre **remplace** le filtre courant.
void appliquerRequete(WidgetRef ref, RequeteDocument requete) {
  ref
      .read(filtreDocumentsProvider.notifier)
      .appliquerRequete(requete.uuid, FiltreDocuments.decode(requete.filtre));
}

/// « Enregistrer le filtre actuel… » : demande un nom, puis crée la requête.
/// Si une requête porte déjà ce nom, propose de la **remplacer**.
Future<void> enregistrerFiltreActuel(BuildContext context, WidgetRef ref) async {
  final messenger = ScaffoldMessenger.of(context);
  final repo = ref.read(requeteDocumentRepositoryProvider);
  final notifier = ref.read(filtreDocumentsProvider.notifier);

  final nom = await showAppFormModal<String>(
    context: context,
    title: 'Enregistrer la requête',
    body: (_) => const RequeteNomForm(),
  );
  if (nom == null || !context.mounted) return;

  final filtre = ref.read(filtreDocumentsProvider).filtre;
  try {
    final existante = await repo.trouverParNom(nom);
    if (existante != null) {
      if (!context.mounted) return;
      final remplacer = await showAdaptiveDialog<bool>(
        context: context,
        builder: (ctx) => AlertDialog.adaptive(
          title: const Text('Requête existante'),
          content: Text(
              'Une requête « ${existante.nom} » existe déjà. La remplacer par '
              'le filtre actuel ?'),
          actions: [
            TextButton(
                onPressed: () => Navigator.pop(ctx, false),
                child: const Text('Annuler')),
            FilledButton(
                onPressed: () => Navigator.pop(ctx, true),
                child: const Text('Remplacer')),
          ],
        ),
      );
      if (remplacer != true) return;
      await repo.remplacerFiltre(existante.uuid, filtre);
      notifier.marquerEnregistree(existante.uuid);
      showAppSnackBar(messenger, 'Requête « ${existante.nom} » remplacée',
          type: TypeMessage.succes);
      return;
    }
    final uuid = await repo.creer(nom, filtre);
    notifier.marquerEnregistree(uuid);
    showAppSnackBar(messenger, 'Requête « $nom » enregistrée',
        type: TypeMessage.succes);
  } catch (_) {
    showAppSnackBar(messenger, 'Impossible d\'enregistrer la requête.',
        type: TypeMessage.erreur);
  }
}

/// « Mettre à jour la requête » : le filtre actuel remplace celui de la requête
/// appliquée.
Future<void> mettreAJourRequete(BuildContext context, WidgetRef ref) async {
  final messenger = ScaffoldMessenger.of(context);
  final etat = ref.read(filtreDocumentsProvider);
  final uuid = etat.requeteUuid;
  if (uuid == null) return;
  try {
    await ref
        .read(requeteDocumentRepositoryProvider)
        .remplacerFiltre(uuid, etat.filtre);
    ref.read(filtreDocumentsProvider.notifier).marquerEnregistree(uuid);
    showAppSnackBar(messenger, 'Requête mise à jour', type: TypeMessage.succes);
  } catch (_) {
    showAppSnackBar(messenger, 'Impossible de mettre à jour la requête.',
        type: TypeMessage.erreur);
  }
}

/// Renomme une requête. Un nom déjà pris par une autre requête est refusé.
Future<void> renommerRequete(
    BuildContext context, WidgetRef ref, RequeteDocument requete) async {
  final messenger = ScaffoldMessenger.of(context);
  final repo = ref.read(requeteDocumentRepositoryProvider);
  final nom = await showAppFormModal<String>(
    context: context,
    title: 'Renommer la requête',
    body: (_) => RequeteNomForm(nomInitial: requete.nom),
  );
  if (nom == null || nom == requete.nom) return;
  try {
    if (await repo.trouverParNom(nom, sauf: requete.uuid) != null) {
      showAppSnackBar(messenger, 'Une requête « $nom » existe déjà.',
          type: TypeMessage.erreur);
      return;
    }
    await repo.renommer(requete.uuid, nom);
    showAppSnackBar(messenger, 'Requête renommée', type: TypeMessage.succes);
  } catch (_) {
    showAppSnackBar(messenger, 'Impossible de renommer la requête.',
        type: TypeMessage.erreur);
  }
}

/// Supprime une requête après confirmation. Le filtre courant reste en place.
Future<void> supprimerRequete(
    BuildContext context, WidgetRef ref, RequeteDocument requete) async {
  final messenger = ScaffoldMessenger.of(context);
  final confirme = await showAdaptiveDialog<bool>(
    context: context,
    builder: (ctx) => AlertDialog.adaptive(
      title: const Text('Supprimer la requête ?'),
      content: Text('La requête « ${requete.nom} » sera supprimée. Les '
          'documents ne sont pas concernés.'),
      actions: [
        TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Annuler')),
        FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Supprimer')),
      ],
    ),
  );
  if (confirme != true) return;
  try {
    await ref.read(requeteDocumentRepositoryProvider).supprimer(requete.uuid);
    ref.read(filtreDocumentsProvider.notifier).oublierRequete(requete.uuid);
    showAppSnackBar(messenger, 'Requête supprimée', type: TypeMessage.succes);
  } catch (_) {
    showAppSnackBar(messenger, 'Impossible de supprimer la requête.',
        type: TypeMessage.erreur);
  }
}

/// Modal « Gérer les requêtes » : renommer et supprimer.
Future<void> gererRequetes(BuildContext context) {
  return showAppFormModal<void>(
    context: context,
    title: 'Mes requêtes',
    body: (_) => const _GestionRequetes(),
  );
}

class _GestionRequetes extends ConsumerWidget {
  const _GestionRequetes();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final requetes =
        ref.watch(requetesDocumentsProvider).valueOrNull ?? const [];
    if (requetes.isEmpty) {
      return const Padding(
        padding: EdgeInsets.all(16),
        child: Text('Aucune requête enregistrée.',
            textAlign: TextAlign.center, style: TextStyle(color: Colors.grey)),
      );
    }
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (final r in requetes)
          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: const Icon(Icons.star_outline),
            title: Text(r.nom, maxLines: 2, overflow: TextOverflow.ellipsis),
            trailing: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                IconButton(
                  tooltip: 'Renommer',
                  icon: const Icon(Icons.edit_outlined),
                  onPressed: () => renommerRequete(context, ref, r),
                ),
                IconButton(
                  tooltip: 'Supprimer',
                  icon: const Icon(Icons.delete_outline),
                  onPressed: () => supprimerRequete(context, ref, r),
                ),
              ],
            ),
          ),
      ],
    );
  }
}
