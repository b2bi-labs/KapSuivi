import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../../core/theme/app_colors.dart';

/// Présentation du navigateur de sections (design §9.6.1 — décision ouverte,
/// à trancher à l'usage).
enum PresentationSections {
  /// Onglets en tête de page, défilement horizontal.
  onglets,

  /// Rail latéral large à gauche, titres complets.
  rail,
}

/// Présentation choisie via la bascule **temporaire** de l'éditeur ; **rail
/// par défaut** (préférence exprimée à l'essai). Préférence **locale à
/// l'appareil**, non synchronisée et non persistée (conservée le temps de la
/// session) : elle disparaîtra avec la bascule une fois le choix fait.
final presentationSectionsProvider =
    StateProvider<PresentationSections>((ref) => PresentationSections.rail);

/// Une section affichée dans le navigateur.
class SectionNavItem {
  const SectionNavItem({required this.id, required this.titre});
  final String id;
  final String titre;
}

/// Navigateur de sections partagé par l'éditeur de modèle (#6) et la
/// réalisation d'un bilan (#7) — R2.12–R2.14, R7.10, design §9.6.
///
/// Affiche **une section à la fois** ([child] = contenu de la section active),
/// avec la liste des sections en **onglets** (au-dessus) ou en **rail** (à
/// gauche). Même modèle quelle que soit la présentation :
///  - sélection de la section active ([onSelect]) ;
///  - **réordonnancement** ([onReorder], index dans la liste résultante) via
///    le mode **Réorganiser** : poignées de glisser (à la place des numéros
///    du rail, en tête des onglets), éditeur grisé et inactif tant que le
///    mode est actif ;
///  - **Ajouter** / **Importer** ([onAdd], [onImport]) : boutons icône en bas
///    du rail, entrées du menu « ⋮ » en onglets ;
///  - **Renommer** / **Supprimer** sur la section active ([onRename],
///    [onDelete] ; null = action indisponible).
///
/// Sous [largeurMinRail] (tablette portrait, smartphone), le rail n'est pas
/// tenable : repli en onglets.
class SectionNavigator extends StatefulWidget {
  const SectionNavigator({
    super.key,
    required this.sections,
    required this.activeId,
    required this.onSelect,
    required this.onReorder,
    required this.presentation,
    required this.child,
    this.onAdd,
    this.onImport,
    this.onRename,
    this.onDelete,
    this.peutDeposer,
    this.onDeposer,
  });

  /// Dépôt d'un élément glissé **sur une section** (R2.18) : [peutDeposer]
  /// valide la donnée pour la section, [onDeposer] l'applique (en fin de
  /// section). Null = pas de dépôt.
  final bool Function(String sectionId, Object donnee)? peutDeposer;
  final void Function(String sectionId, Object donnee)? onDeposer;

  final List<SectionNavItem> sections;
  final String activeId;
  final ValueChanged<String> onSelect;
  final void Function(String id, int nouvelIndex) onReorder;
  final PresentationSections presentation;
  final Widget child;
  final VoidCallback? onAdd;

  /// Import de sections (rail uniquement ; null = bouton masqué).
  final VoidCallback? onImport;
  final VoidCallback? onRename;
  final VoidCallback? onDelete;

  /// Largeur minimale pour afficher le rail (même seuil que la palette).
  static const double largeurMinRail = 1100;

  @override
  State<SectionNavigator> createState() => _SectionNavigatorState();

  void _reordonner(int from, int to) {
    if (from == to) return;
    onReorder(sections[from].id, to);
  }
}

class _SectionNavigatorState extends State<SectionNavigator> {
  /// Mode « réorganiser » (rail) : poignées à la place des numéros, éditeur
  /// grisé et inactif tant qu'il est actif.
  bool _reorganise = false;

  @override
  Widget build(BuildContext context) {
    final nav = widget;
    return LayoutBuilder(builder: (context, constraints) {
      final rail = nav.presentation == PresentationSections.rail &&
          constraints.maxWidth >= SectionNavigator.largeurMinRail;
      final actif = _reorganise && nav.sections.length > 1;
      void basculer() => setState(() => _reorganise = !_reorganise);
      // Structure constante (pas de remontage du contenu, qui conserverait
      // mal son défilement) ; grisé et inactif pendant la réorganisation.
      final contenu = Expanded(
        child: IgnorePointer(
          ignoring: actif,
          child: AnimatedOpacity(
            duration: const Duration(milliseconds: 150),
            opacity: actif ? 0.4 : 1,
            child: nav.child,
          ),
        ),
      );
      if (rail) {
        return Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _SectionRail(
                navigator: nav,
                reorganise: actif,
                onBasculerReorganise: basculer),
            contenu,
          ],
        );
      }
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _SectionTabs(
              navigator: nav,
              reorganise: actif,
              onBasculerReorganise: basculer),
          contenu,
        ],
      );
    });
  }
}

// ── Présentation « onglets » ────────────────────────────────────────────────

class _SectionTabs extends StatefulWidget {
  const _SectionTabs({
    required this.navigator,
    required this.reorganise,
    required this.onBasculerReorganise,
  });
  final SectionNavigator navigator;

  /// Mode réorganiser actif : poignées de glisser dans les onglets.
  final bool reorganise;
  final VoidCallback onBasculerReorganise;

  @override
  State<_SectionTabs> createState() => _SectionTabsState();
}

class _SectionTabsState extends State<_SectionTabs> {
  final _activeKey = GlobalKey();

  @override
  void didUpdateWidget(covariant _SectionTabs oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.navigator.activeId != widget.navigator.activeId ||
        oldWidget.navigator.sections.length !=
            widget.navigator.sections.length) {
      // Garde l'onglet actif visible (sections suivantes / ajout).
      WidgetsBinding.instance.addPostFrameCallback((_) {
        final ctx = _activeKey.currentContext;
        if (ctx != null && ctx.mounted) {
          Scrollable.ensureVisible(ctx,
              alignment: 0.5, duration: const Duration(milliseconds: 200));
        }
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final nav = widget.navigator;
    final reorganise = widget.reorganise;
    final onBasculerReorganise = widget.onBasculerReorganise;
    return Material(
      color: AppColors.primaryDark,
      child: SizedBox(
        height: 52,
        child: Row(
          children: [
            Expanded(
              child: ReorderableListView.builder(
                scrollDirection: Axis.horizontal,
                buildDefaultDragHandles: false,
                padding: const EdgeInsets.symmetric(horizontal: 4),
                itemCount: nav.sections.length,
                onReorderItem: nav._reordonner,
                proxyDecorator: _proxy,
                itemBuilder: (ctx, i) {
                  final s = nav.sections[i];
                  final actif = s.id == nav.activeId;
                  return _CibleSection(
                    key: ValueKey(s.id),
                    navigator: nav,
                    sectionId: s.id,
                    builder: (cible) => _Onglet(
                      key: actif ? _activeKey : null,
                      titre: s.titre,
                      actif: actif,
                      cible: cible,
                      onTap: () => nav.onSelect(s.id),
                      menu: actif && !reorganise
                          ? _MenuSection(navigator: nav)
                          : null,
                      // Réorganiser : poignée en tête d'onglet, seule à
                      // démarrer le glisser (immédiat).
                      poignee: reorganise
                          ? ReorderableDragStartListener(
                              index: i,
                              child: MouseRegion(
                                cursor: SystemMouseCursors.grab,
                                child: Icon(Icons.drag_indicator,
                                    size: 20,
                                    color: actif
                                        ? AppColors.primaryDark
                                        : Colors.white),
                              ),
                            )
                          : null,
                    ),
                  );
                },
              ),
            ),
            // Menu des sections : Ajouter / Importer / Réorganiser.
            PopupMenuButton<String>(
              tooltip: 'Actions sur les sections',
              icon: const Icon(Icons.more_vert, color: Colors.white),
              onSelected: (v) => switch (v) {
                'ajouter' => nav.onAdd?.call(),
                'importer' => nav.onImport?.call(),
                'reorganiser' => onBasculerReorganise(),
                _ => null,
              },
              itemBuilder: (_) => [
                if (nav.onAdd != null)
                  PopupMenuItem(
                    value: 'ajouter',
                    enabled: !reorganise,
                    child: const ListTile(
                      leading: Icon(Icons.add),
                      title: Text('Ajouter une section'),
                    ),
                  ),
                if (nav.onImport != null)
                  PopupMenuItem(
                    value: 'importer',
                    enabled: !reorganise,
                    child: const ListTile(
                      leading: Icon(Icons.file_download_outlined),
                      title: Text('Importer des sections'),
                    ),
                  ),
                PopupMenuItem(
                  value: 'reorganiser',
                  enabled: nav.sections.length > 1,
                  child: ListTile(
                    leading: const Icon(Icons.swap_vert),
                    title: Text(reorganise
                        ? 'Terminer la réorganisation'
                        : 'Réorganiser les sections'),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _Onglet extends StatelessWidget {
  const _Onglet({
    super.key,
    required this.titre,
    required this.actif,
    required this.onTap,
    this.cible = false,
    this.menu,
    this.poignee,
  });

  final String titre;
  final bool actif;
  final VoidCallback onTap;

  /// Survolé par un élément glissé déposable ici.
  final bool cible;
  final Widget? menu;

  /// Poignée de glisser (mode réorganiser), en tête d'onglet.
  final Widget? poignee;

  @override
  Widget build(BuildContext context) {
    final fg = actif ? AppColors.primaryDark : Colors.white;
    return InkWell(
      onTap: onTap,
      child: Center(
        child: Container(
          margin: const EdgeInsets.symmetric(horizontal: 2),
          padding: EdgeInsets.fromLTRB(14, 6, menu != null ? 2 : 14, 6),
          decoration: BoxDecoration(
            color: actif ? AppColors.secondary : Colors.transparent,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
                color: cible ? AppColors.accent : Colors.transparent,
                width: 2),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (poignee != null) ...[
                poignee!,
                const SizedBox(width: 6),
              ],
              ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 220),
                child: Text(
                  titre.isEmpty ? 'Sans titre' : titre,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 13,
                    color: fg,
                    fontWeight: actif ? FontWeight.w700 : FontWeight.w500,
                  ),
                ),
              ),
              ?menu,
            ],
          ),
        ),
      ),
    );
  }
}

// ── Présentation « rail » ───────────────────────────────────────────────────

class _SectionRail extends StatelessWidget {
  const _SectionRail({
    required this.navigator,
    required this.reorganise,
    required this.onBasculerReorganise,
  });
  final SectionNavigator navigator;

  /// Mode réorganiser actif : poignées de glisser à la place des numéros.
  final bool reorganise;
  final VoidCallback onBasculerReorganise;

  static const double largeur = 220;

  /// Style des boutons icône du pied du rail.
  static final ButtonStyle _styleBouton = IconButton.styleFrom(
    foregroundColor: Colors.white,
    disabledForegroundColor: Colors.white38,
    visualDensity: VisualDensity.compact,
  );

  @override
  Widget build(BuildContext context) {
    final nav = navigator;
    return Material(
      color: AppColors.primaryDark,
      child: SizedBox(
        width: largeur,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(
              child: ReorderableListView.builder(
                buildDefaultDragHandles: false,
                padding: const EdgeInsets.symmetric(vertical: 8),
                itemCount: nav.sections.length,
                onReorderItem: nav._reordonner,
                proxyDecorator: _proxy,
                itemBuilder: (ctx, i) {
                  final s = nav.sections[i];
                  final actif = s.id == nav.activeId;
                  return _CibleSection(
                    key: ValueKey(s.id),
                    navigator: nav,
                    sectionId: s.id,
                    builder: (cible) => _EntreeRail(
                      numero: i + 1,
                      titre: s.titre,
                      actif: actif,
                      cible: cible,
                      onTap: () => nav.onSelect(s.id),
                      menu: actif && !reorganise
                          ? _MenuSection(navigator: nav)
                          : null,
                      // Réorganiser : la poignée remplace le numéro et seule
                      // elle démarre le glisser (immédiat).
                      poignee: reorganise
                          ? ReorderableDragStartListener(
                              index: i,
                              child: MouseRegion(
                                cursor: SystemMouseCursors.grab,
                                child: Icon(Icons.drag_indicator,
                                    size: 24,
                                    color: actif
                                        ? AppColors.primaryDark
                                        : Colors.white),
                              ),
                            )
                          : null,
                    ),
                  );
                },
              ),
            ),
            if (nav.onAdd != null || nav.onImport != null)
              Padding(
                padding: const EdgeInsets.all(8),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    if (nav.onAdd != null)
                      IconButton(
                        tooltip: 'Ajouter une section',
                        icon: const Icon(Icons.add),
                        style: _styleBouton,
                        onPressed: reorganise ? null : nav.onAdd,
                      ),
                    if (nav.onImport != null)
                      IconButton(
                        tooltip: 'Importer des sections',
                        icon: const Icon(Icons.file_download_outlined),
                        style: _styleBouton,
                        onPressed: reorganise ? null : nav.onImport,
                      ),
                    IconButton(
                      tooltip: 'Réorganiser les sections',
                      isSelected: reorganise,
                      visualDensity: VisualDensity.compact,
                      icon: const Icon(Icons.swap_vert),
                      selectedIcon: const Icon(Icons.swap_vert),
                      style: IconButton.styleFrom(
                        foregroundColor:
                            reorganise ? AppColors.primaryDark : Colors.white,
                        backgroundColor:
                            reorganise ? AppColors.secondary : null,
                      ),
                      onPressed: nav.sections.length > 1
                          ? onBasculerReorganise
                          : null,
                    ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _EntreeRail extends StatelessWidget {
  const _EntreeRail({
    required this.numero,
    required this.titre,
    required this.actif,
    required this.onTap,
    this.cible = false,
    this.menu,
    this.poignee,
  });

  /// Poignée de glisser (mode réorganiser) affichée à la place du numéro.
  final Widget? poignee;

  final int numero;
  final String titre;
  final bool actif;
  final VoidCallback onTap;

  /// Survolé par un élément glissé déposable ici.
  final bool cible;
  final Widget? menu;

  @override
  Widget build(BuildContext context) {
    final fg = actif ? AppColors.primaryDark : Colors.white;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      child: Material(
        color: actif ? AppColors.secondary : Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: BorderSide(
              color: cible ? AppColors.accent : Colors.transparent, width: 2),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: EdgeInsets.fromLTRB(10, 8, menu != null ? 0 : 10, 8),
            child: Row(
              children: [
                poignee ??
                    CircleAvatar(
                      radius: 12,
                      backgroundColor:
                          actif ? AppColors.primaryDark : Colors.white24,
                      foregroundColor: Colors.white,
                      child: Text('$numero',
                          style: const TextStyle(
                              fontSize: 12, fontWeight: FontWeight.w700)),
                    ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    titre.isEmpty ? 'Sans titre' : titre,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: fg,
                      fontWeight: actif ? FontWeight.w700 : FontWeight.w500,
                    ),
                  ),
                ),
                ?menu,
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// ── Commun ──────────────────────────────────────────────────────────────────

/// Cible de dépôt d'une section (onglet ou entrée du rail) : un élément
/// glissé dessus est déplacé / inséré en fin de section (R2.18).
class _CibleSection extends StatelessWidget {
  const _CibleSection({
    super.key,
    required this.navigator,
    required this.sectionId,
    required this.builder,
  });

  final SectionNavigator navigator;
  final String sectionId;
  final Widget Function(bool cible) builder;

  @override
  Widget build(BuildContext context) {
    final peut = navigator.peutDeposer;
    final deposer = navigator.onDeposer;
    if (peut == null || deposer == null) return builder(false);
    return DragTarget<Object>(
      onWillAcceptWithDetails: (d) => peut(sectionId, d.data),
      onAcceptWithDetails: (d) => deposer(sectionId, d.data),
      builder: (context, candidats, _) => builder(candidats.isNotEmpty),
    );
  }
}

/// Menu de la section active : Renommer / Supprimer.
class _MenuSection extends StatelessWidget {
  const _MenuSection({required this.navigator});
  final SectionNavigator navigator;

  @override
  Widget build(BuildContext context) {
    final nav = navigator;
    if (nav.onRename == null && nav.onDelete == null) {
      return const SizedBox.shrink();
    }
    return PopupMenuButton<String>(
      tooltip: 'Actions de la section',
      padding: EdgeInsets.zero,
      iconSize: 18,
      icon: const Icon(Icons.more_vert, color: AppColors.primaryDark),
      onSelected: (v) => switch (v) {
        'renommer' => nav.onRename?.call(),
        'supprimer' => nav.onDelete?.call(),
        _ => null,
      },
      itemBuilder: (_) => [
        PopupMenuItem(
          value: 'renommer',
          enabled: nav.onRename != null,
          child: const ListTile(
            leading: Icon(Icons.edit_outlined),
            title: Text('Renommer la section'),
          ),
        ),
        PopupMenuItem(
          value: 'supprimer',
          enabled: nav.onDelete != null,
          child: ListTile(
            enabled: nav.onDelete != null,
            leading: const Icon(Icons.delete_outline, color: Colors.red),
            title: const Text('Supprimer la section',
                style: TextStyle(color: Colors.red)),
            subtitle: nav.onDelete == null
                ? const Text('Un modèle garde au moins une section')
                : null,
          ),
        ),
      ],
    );
  }
}

Widget _proxy(Widget child, int index, Animation<double> animation) =>
    Material(
      elevation: 6,
      color: Colors.transparent,
      borderRadius: BorderRadius.circular(20),
      child: child,
    );
