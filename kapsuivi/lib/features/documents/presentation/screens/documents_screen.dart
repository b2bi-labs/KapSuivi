import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/breakpoints.dart';
import '../../../../core/widgets/app_form_modal.dart';
import '../../../../core/widgets/app_search_field.dart';
import '../../../../core/widgets/corps_sans_app_bar.dart';
import '../../../traitements/presentation/widgets/bilans_tab.dart'
    show routeBilan;
import '../../data/models/filtre_documents.dart';
import '../../data/repositories/documents_repository.dart';
import '../../data/repositories/requete_document_repository.dart';
import '../providers/filtre_documents_provider.dart';
import '../widgets/actions_requetes.dart';
import '../widgets/carte_document.dart';
import '../widgets/menu_favoris.dart';
import '../widgets/panneau_filtres.dart';
import '../widgets/puces_filtre.dart';

/// Largeur de contenu à partir de laquelle les critères restent affichés dans
/// un panneau latéral (sinon, un modal les ouvre).
const double _largeurPanneauPermanent = 960;
const double _largeurPanneau = 340;

/// Écran **Documents** (spec `documents`) : liste de tous les documents (les
/// bilans, aujourd'hui) de tous les patients, avec filtres, tri et requêtes
/// favorites. Toucher un document ouvre le bilan.
class DocumentsScreen extends ConsumerStatefulWidget {
  const DocumentsScreen({super.key});

  @override
  ConsumerState<DocumentsScreen> createState() => _DocumentsScreenState();
}

class _DocumentsScreenState extends ConsumerState<DocumentsScreen> {
  Timer? _antiRebond;

  /// Incrémentée pour reconstruire le champ de recherche quand le filtre change
  /// de l'extérieur (requête appliquée, critère retiré, réinitialisation).
  int _cleChamp = 0;
  late String _derniereSaisie;

  @override
  void initState() {
    super.initState();
    _derniereSaisie = ref.read(filtreDocumentsProvider).filtre.nom;
  }

  @override
  void dispose() {
    _antiRebond?.cancel();
    super.dispose();
  }

  void _surRecherche(String texte) {
    _derniereSaisie = texte;
    _antiRebond?.cancel();
    _antiRebond = Timer(const Duration(milliseconds: 200), () {
      ref
          .read(filtreDocumentsProvider.notifier)
          .modifier((f) => f.copyWith(nom: texte));
    });
  }

  @override
  Widget build(BuildContext context) {
    // Le filtre a changé hors du champ : le champ reprend sa valeur. Sans effet
    // pendant la frappe (le filtre arrive après l'anti-rebond).
    ref.listen(filtreDocumentsProvider.select((e) => e.filtre.nom), (_, nom) {
      if (_antiRebond?.isActive ?? false) return;
      if (nom != _derniereSaisie) {
        setState(() {
          _cleChamp++;
          _derniereSaisie = nom;
        });
      }
    });

    final large = estEcranLarge(context);
    final contenu = LayoutBuilder(
      builder: (context, contraintes) {
        final panneauPermanent =
            contraintes.maxWidth >= _largeurPanneauPermanent;
        final liste = _Liste(
          cleChamp: _cleChamp,
          nomInitial: _derniereSaisie,
          onRecherche: _surRecherche,
          panneauPermanent: panneauPermanent,
        );
        if (!panneauPermanent) return liste;
        return Row(
          children: [
            SizedBox(
              width: _largeurPanneau,
              child: const SingleChildScrollView(
                padding: EdgeInsets.all(16),
                child: PanneauFiltres(),
              ),
            ),
            const VerticalDivider(width: 1),
            Expanded(child: liste),
          ],
        );
      },
    );

    return Scaffold(
      appBar: large ? null : AppBar(title: const Text('Documents')),
      body: large ? CorpsSansAppBar(child: contenu) : contenu,
    );
  }
}

/// Colonne principale : recherche, boutons, puces du filtre, requête appliquée,
/// compteur et liste.
class _Liste extends ConsumerWidget {
  const _Liste({
    required this.cleChamp,
    required this.nomInitial,
    required this.onRecherche,
    required this.panneauPermanent,
  });

  final int cleChamp;
  final String nomInitial;
  final ValueChanged<String> onRecherche;
  final bool panneauPermanent;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final documents = ref.watch(documentsProvider);
    final filtreVide =
        ref.watch(filtreDocumentsProvider.select((e) => e.filtre.estVide));

    return Column(
      children: [
        AppSearchField(
          key: ValueKey(cleChamp),
          hint: 'Rechercher par titre de bilan...',
          initialValue: nomInitial,
          onChanged: onRecherche,
        ),
        _BarreActions(panneauPermanent: panneauPermanent),
        const PucesFiltre(),
        const _BandeRequete(),
        Expanded(
          child: documents.when(
            loading: () =>
                const Center(child: CircularProgressIndicator.adaptive()),
            error: (e, _) => const Center(child: Text('Une erreur est survenue.')),
            data: (lignes) {
              if (lignes.isEmpty) {
                return filtreVide ? const _EtatVide() : const _AucunDocument();
              }
              return Column(
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 4, 16, 0),
                    child: Align(
                      alignment: Alignment.centerLeft,
                      child: Text(
                        lignes.length == 1
                            ? '1 document'
                            : '${lignes.length} documents',
                        style: Theme.of(context)
                            .textTheme
                            .bodySmall
                            ?.copyWith(color: Colors.grey.shade600),
                      ),
                    ),
                  ),
                  Expanded(child: _ListeLignes(lignes: lignes)),
                ],
              );
            },
          ),
        ),
      ],
    );
  }
}

class _ListeLignes extends StatelessWidget {
  const _ListeLignes({required this.lignes});

  final List<LigneDocument> lignes;

  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(12, 4, 12, 16),
      itemCount: lignes.length,
      itemBuilder: (context, i) {
        final l = lignes[i];
        return CarteDocument(
          key: ValueKey(l.bilanUuid),
          ligne: l,
          onTap: () =>
              context.push(routeBilan(l.patientId, l.traitementId, l.bilanUuid)),
        );
      },
    );
  }
}

/// Boutons Filtres (hors panneau permanent), Favoris, critère de tri et
/// inversion de l'ordre.
class _BarreActions extends ConsumerWidget {
  const _BarreActions({required this.panneauPermanent});

  final bool panneauPermanent;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final f = ref.watch(filtreDocumentsProvider.select((e) => e.filtre));
    final notifier = ref.read(filtreDocumentsProvider.notifier);
    final n = f.nombreCriteresActifs;

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 4),
      child: Wrap(
        spacing: 8,
        runSpacing: 4,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          if (!panneauPermanent)
            Badge(
              isLabelVisible: n > 0,
              label: Text('$n'),
              backgroundColor: AppColors.accent,
              child: OutlinedButton.icon(
                onPressed: () => showAppFormModal<void>(
                  context: context,
                  title: 'Filtres',
                  body: (_) => const PanneauFiltres(),
                ),
                icon: const Icon(Icons.filter_list),
                label: const Text('Filtres'),
              ),
            ),
          const MenuFavoris(),
          PopupMenuButton<TriDocuments>(
            tooltip: 'Trier par',
            initialValue: f.tri,
            onSelected: (t) => notifier.modifier((f) => f.copyWith(tri: t)),
            itemBuilder: (_) => [
              for (final t in TriDocuments.values)
                PopupMenuItem(value: t, child: Text(t.libelle)),
            ],
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 10),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.sort, size: 20),
                  const SizedBox(width: 6),
                  Text('Tri : ${f.tri.libelle}'),
                  const Icon(Icons.arrow_drop_down),
                ],
              ),
            ),
          ),
          IconButton(
            tooltip: 'Inverser l\'ordre',
            onPressed: () =>
                notifier.modifier((f) => f.copyWith(ordreInverse: !f.ordreInverse)),
            icon: Icon(f.decroissant ? Icons.arrow_downward : Icons.arrow_upward),
          ),
        ],
      ),
    );
  }
}

/// Rappel de la requête favorite appliquée, avec la mention « modifiée » et la
/// mise à jour en un geste.
class _BandeRequete extends ConsumerWidget {
  const _BandeRequete();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final etat = ref.watch(filtreDocumentsProvider);
    final uuid = etat.requeteUuid;
    if (uuid == null) return const SizedBox.shrink();
    final nom = ref
            .watch(requetesDocumentsProvider)
            .valueOrNull
            ?.where((r) => r.uuid == uuid)
            .map((r) => r.nom)
            .firstOrNull ??
        '';
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 4),
      child: Row(
        children: [
          const Icon(Icons.star, size: 16, color: AppColors.accent),
          const SizedBox(width: 6),
          Flexible(
            child: Text(
              'Requête : $nom${etat.requeteModifiee ? ' (modifiée)' : ''}',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ),
          if (etat.requeteModifiee)
            TextButton(
              onPressed: () => mettreAJourRequete(context, ref),
              child: const Text('Mettre à jour la requête'),
            ),
        ],
      ),
    );
  }
}

class _EtatVide extends StatelessWidget {
  const _EtatVide();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.description_outlined,
              size: 56, color: Colors.grey.shade300),
          const SizedBox(height: 12),
          Text('Aucun document',
              style: TextStyle(color: Colors.grey.shade500, fontSize: 15)),
          const SizedBox(height: 4),
          Text('Les bilans réalisés apparaîtront ici',
              style: TextStyle(color: Colors.grey.shade400, fontSize: 13)),
        ],
      ),
    );
  }
}

class _AucunDocument extends ConsumerWidget {
  const _AucunDocument();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Text('Aucun document ne correspond aux filtres.',
              style: TextStyle(color: Colors.grey)),
          const SizedBox(height: 12),
          FilledButton.tonalIcon(
            onPressed: ref.read(filtreDocumentsProvider.notifier).reinitialiser,
            icon: const Icon(Icons.filter_alt_off_outlined),
            label: const Text('Réinitialiser les filtres'),
          ),
        ],
      ),
    );
  }
}
