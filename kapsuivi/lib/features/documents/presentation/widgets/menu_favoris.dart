import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/app_colors.dart';
import '../providers/filtre_documents_provider.dart';
import '../../data/repositories/requete_document_repository.dart';
import 'actions_requetes.dart';

/// Bouton **Favoris** (étoile) et son menu (spec `documents`, R5) : les requêtes
/// enregistrées (un clic applique), puis « Enregistrer le filtre actuel… »,
/// « Mettre à jour » quand la requête appliquée a été modifiée, et « Gérer les
/// requêtes… ». Ouvrir le menu puis choisir une requête = deux clics.
class MenuFavoris extends ConsumerWidget {
  const MenuFavoris({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final requetes =
        ref.watch(requetesDocumentsProvider).valueOrNull ?? const [];
    final etat = ref.watch(filtreDocumentsProvider);

    return MenuAnchor(
      builder: (context, controller, _) => OutlinedButton.icon(
        onPressed: () =>
            controller.isOpen ? controller.close() : controller.open(),
        icon: Icon(
          etat.requeteUuid != null ? Icons.star : Icons.star_outline,
          color: AppColors.accent,
        ),
        label: const Text('Favoris'),
      ),
      menuChildren: [
        for (final r in requetes)
          MenuItemButton(
            leadingIcon: Icon(
              r.uuid == etat.requeteUuid ? Icons.star : Icons.star_outline,
              size: 20,
              color: r.uuid == etat.requeteUuid ? AppColors.accent : null,
            ),
            onPressed: () => appliquerRequete(ref, r),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 260),
              child: Text(r.nom, overflow: TextOverflow.ellipsis),
            ),
          ),
        if (requetes.isNotEmpty) const Divider(height: 1),
        MenuItemButton(
          leadingIcon: const Icon(Icons.bookmark_add_outlined, size: 20),
          // Un filtre sans critère n'a rien à enregistrer.
          onPressed: etat.filtre.estVide
              ? null
              : () => enregistrerFiltreActuel(context, ref),
          child: const Text('Enregistrer le filtre actuel…'),
        ),
        if (etat.requeteModifiee)
          MenuItemButton(
            leadingIcon: const Icon(Icons.save_outlined, size: 20),
            onPressed: () => mettreAJourRequete(context, ref),
            child: const Text('Mettre à jour la requête appliquée'),
          ),
        if (requetes.isNotEmpty)
          MenuItemButton(
            leadingIcon: const Icon(Icons.edit_note, size: 20),
            onPressed: () => gererRequetes(context),
            child: const Text('Gérer les requêtes…'),
          ),
      ],
    );
  }
}
