import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/breakpoints.dart';
import '../../../../core/widgets/app_form_modal.dart';
import '../../../../core/widgets/app_snackbar.dart';
import '../../../patients/data/repositories/patient_repository.dart';
import '../../../traitements/data/repositories/traitement_repository.dart';
import '../../../../core/database/app_database.dart';
import '../../data/models/agencement_bilan.dart';
import '../../data/models/statut_bilan.dart';
import '../../data/repositories/bilan_repository.dart';
import '../../data/repositories/bilan_tag_repository.dart';
import '../widgets/export/export_pdf_form.dart';
import '../widgets/nom_form.dart';
import '../widgets/tags/tags_bilan.dart';
import '../widgets/saisie/controleur_bilan.dart';
import '../widgets/saisie/element_saisie.dart';
import '../widgets/saisie/indicateur_enregistrement.dart';
import '../widgets/sections/section_navigator.dart';
import '../widgets/sections/section_pager.dart';

/// Écran de **réalisation d'un bilan** (R7, design §10.12) — plein écran, hors
/// shell.
///
/// Charge le bilan par son `uuid`, puis confie tout l'état à un
/// [ControleurBilan] : l'**enregistrement est automatique** (R7.12), sans bouton
/// Sauvegarder ni confirmation de sortie. Les sections s'affichent une à la
/// fois via le même [SectionNavigator] que l'éditeur de modèle, encadrées par
/// les boutons précédente / suivante (R7.10).
///
/// Les identifiants entiers du patient et du traitement ne servent qu'à
/// l'en-tête (rappel du contexte) ; le bilan est chargé par `uuid`.
class BilanDetailScreen extends ConsumerStatefulWidget {
  const BilanDetailScreen({
    super.key,
    required this.patientId,
    required this.traitementId,
    required this.bilanUuid,
  });

  final String patientId;
  final String traitementId;
  final String bilanUuid;

  @override
  ConsumerState<BilanDetailScreen> createState() => _BilanDetailScreenState();
}

class _BilanDetailScreenState extends ConsumerState<BilanDetailScreen> {
  late final Future<ChargementBilan?> _chargement = ref
      .read(bilanRepositoryProvider)
      .charger(widget.bilanUuid);

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<ChargementBilan?>(
      future: _chargement,
      builder: (context, snap) {
        if (snap.connectionState != ConnectionState.done) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator.adaptive()),
          );
        }
        if (snap.hasError) {
          final illisible = snap.error is BilanIllisibleException;
          return _Message(
            illisible
                ? 'Ce bilan ne peut pas être ouvert.'
                : 'Une erreur est survenue.',
            icone: Icons.error_outline,
          );
        }
        final charge = snap.data;
        if (charge == null) {
          return const _Message(
            'Bilan introuvable',
            icone: Icons.assignment_outlined,
          );
        }
        final patient = ref
            .watch(patientByIdProvider(int.tryParse(widget.patientId) ?? -1))
            .valueOrNull;
        final traitement = ref
            .watch(
              traitementByIdProvider(int.tryParse(widget.traitementId) ?? -1),
            )
            .valueOrNull;
        final contexteTexte = [
          if (patient != null) patient.nomComplet,
          if (traitement != null) traitement.titre,
        ].join(' · ');
        return _BilanVue(charge: charge, contexte: contexteTexte);
      },
    );
  }
}

class _Message extends StatelessWidget {
  const _Message(this.texte, {required this.icone});

  final String texte;
  final IconData icone;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(),
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icone, size: 56, color: Colors.grey.shade300),
            const SizedBox(height: 12),
            Text(texte, style: TextStyle(color: Colors.grey.shade500)),
          ],
        ),
      ),
    );
  }
}

/// Contenu de l'écran une fois le bilan chargé : porte le [ControleurBilan]
/// (créé ici, détruit avec l'écran).
class _BilanVue extends ConsumerStatefulWidget {
  const _BilanVue({required this.charge, required this.contexte});

  final ChargementBilan charge;

  /// « Patient · Traitement », rappelé sous le titre.
  final String contexte;

  @override
  ConsumerState<_BilanVue> createState() => _BilanVueState();
}

class _BilanVueState extends ConsumerState<_BilanVue>
    with WidgetsBindingObserver {
  late final ControleurBilan _c;
  final _scroll = ScrollController();

  /// Largeur max du contenu sur grand écran (lisibilité).
  static const double _largeurMax = 860;

  @override
  void initState() {
    super.initState();
    _c = ControleurBilan(
      repository: ref.read(bilanRepositoryProvider),
      charge: widget.charge,
    );
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _c.dispose();
    _scroll.dispose();
    super.dispose();
  }

  /// Écrit ce qui attend quand l'application quitte le premier plan : le
  /// système peut tuer le processus sans prévenir (design §10.6).
  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.paused ||
        state == AppLifecycleState.inactive ||
        state == AppLifecycleState.hidden) {
      unawaited(_c.flush());
    }
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) async {
        if (didPop) return;
        await _quitter();
      },
      child: ListenableBuilder(
        listenable: _c,
        builder: (context, _) =>
            Scaffold(appBar: _appBar(), body: _navigateur()),
      ),
    );
  }

  // ── Sortie ────────────────────────────────────────────────────────────────

  /// Attend l'écriture avant de quitter (design §10.6). Si elle échoue, laisse
  /// le choix : sinon des saisies seraient perdues sans avertissement.
  Future<void> _quitter() async {
    await _c.flush();
    if (!mounted) return;
    if (_c.etat == EtatEnregistrement.echec) {
      final quitter = await showAdaptiveDialog<bool>(
        context: context,
        builder: (dialogContext) => AlertDialog.adaptive(
          title: const Text('Enregistrement impossible'),
          content: const Text(
            'Les dernières modifications n\'ont pas pu être enregistrées. '
            'Quitter les fera perdre.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: const Text('Rester'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(dialogContext, true),
              style: FilledButton.styleFrom(backgroundColor: Colors.red),
              child: const Text('Quitter quand même'),
            ),
          ],
        ),
      );
      if (quitter != true || !mounted) return;
    }
    Navigator.of(context).pop();
  }

  // ── AppBar ────────────────────────────────────────────────────────────────

  PreferredSizeWidget _appBar() {
    final presentation = ref.watch(presentationSectionsProvider);
    final enLigne = MediaQuery.sizeOf(context).width >= _largeurMinEnLigne;
    return AppBar(
      backgroundColor: AppColors.primary,
      foregroundColor: Colors.white,
      toolbarHeight: 64,
      title: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              if (widget.contexte.isNotEmpty)
                Flexible(
                  child: Text(
                    widget.contexte,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.normal,
                      color: Colors.white70,
                    ),
                  ),
                ),
              if (widget.contexte.isNotEmpty) const SizedBox(width: 12),
              IndicateurEnregistrement(controleur: _c),
            ],
          ),
          Text(
            _c.titre,
            style: const TextStyle(fontSize: 18),
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
      actions: [
        // Statut et date alignés à droite, à gauche du bouton Renommer.
        if (enLigne) ...[
          _BarreEtat(controleur: _c, enLigne: true),
          const SizedBox(width: 8),
        ],
        // Renommer : bouton dédié (R7.2).
        IconButton(
          tooltip: 'Renommer le bilan',
          icon: const Icon(Icons.edit_outlined),
          onPressed: _renommer,
        ),
        PopupMenuButton<String>(
          onSelected: _onMenuAction,
          itemBuilder: (_) => [
            // Bascule temporaire (design §9.6.1), partagée avec l'éditeur de
            // modèle : à retirer une fois le choix onglets / rail tranché.
            CheckedPopupMenuItem(
              value: 'onglets',
              checked: presentation == PresentationSections.onglets,
              child: const Text('Sections en onglets'),
            ),
            CheckedPopupMenuItem(
              value: 'rail',
              checked: presentation == PresentationSections.rail,
              child: const Text('Sections en rail latéral'),
            ),
            const PopupMenuDivider(),
            const PopupMenuItem(
              value: 'pdf',
              child: ListTile(
                leading: Icon(Icons.picture_as_pdf_outlined),
                title: Text('Exporter en PDF'),
              ),
            ),
            const PopupMenuItem(
              value: 'supprimer',
              child: ListTile(
                leading: Icon(Icons.delete_outline, color: Colors.red),
                title: Text(
                  'Supprimer le bilan',
                  style: TextStyle(color: Colors.red),
                ),
              ),
            ),
          ],
        ),
      ],
      // Statut et date dans l'AppBar (R7.5, R7.3).
      // Sur la ligne du titre si la place le permet, sinon en dessous.
      bottom: enLigne
          ? null
          : PreferredSize(
              preferredSize: const Size.fromHeight(48),
              child: _BarreEtat(controleur: _c),
            ),
    );
  }

  /// Largeur à partir de laquelle statut et date tiennent après le titre.
  static const double _largeurMinEnLigne = 900;

  Future<void> _onMenuAction(String action) async {
    switch (action) {
      case 'supprimer':
        await _supprimer();
      case 'pdf':
        await _exporterPdf();
      case 'onglets':
        ref.read(presentationSectionsProvider.notifier).state =
            PresentationSections.onglets;
      case 'rail':
        ref.read(presentationSectionsProvider.notifier).state =
            PresentationSections.rail;
        if (MediaQuery.sizeOf(context).width <
                SectionNavigator.largeurMinRail &&
            mounted) {
          showAppSnackBar(
            ScaffoldMessenger.of(context),
            'Écran trop étroit pour le rail : les sections restent en '
            'onglets.',
          );
        }
    }
  }

  /// Exporte le bilan en PDF (R10) : écrit d'abord ce qui attend, demande le
  /// texte libre, génère puis fait choisir l'emplacement d'enregistrement par
  /// le sélecteur de fichier (sans partage, R10.6).
  Future<void> _exporterPdf() async {
    await _c.flush();
    if (!mounted) return;
    final messenger = ScaffoldMessenger.of(context);
    final chemin = await demanderExportPdf(
      context,
      bilanUuid: _c.bilanUuid,
      traitementUuid: _c.traitementUuid,
    );
    if (chemin == null) return;
    showAppSnackBar(messenger, 'PDF enregistré : $chemin',
        type: TypeMessage.succes);
  }

  /// Supprime le bilan (R7.19), après confirmation : utile pour corriger une
  /// erreur de choix de modèle. Irréversible.
  Future<void> _supprimer() async {
    final repo = ref.read(bilanRepositoryProvider);
    final suivies = await repo.aDesValeursSuivies(_c.bilanUuid);
    if (!mounted) return;
    final confirme = await showAdaptiveDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog.adaptive(
        title: const Text('Supprimer ce bilan ?'),
        content: Text(
          'Le bilan « ${_c.titre} » sera supprimé définitivement, avec ses '
          'valeurs, photos, vidéos et annotations.'
          '${suivies ? '\n\nLes courbes de suivi perdront les valeurs de ce '
                    'bilan.' : ''}',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Annuler'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            style: FilledButton.styleFrom(backgroundColor: Colors.red),
            child: const Text('Supprimer'),
          ),
        ],
      ),
    );
    if (confirme != true || !mounted) return;
    final messenger = ScaffoldMessenger.of(context);
    final navigator = Navigator.of(context);
    try {
      // Rien ne doit être écrit dans un bilan qui n'existe plus.
      await _c.abandonnerEcritures();
      await repo.supprimer(_c.bilanUuid);
    } catch (_) {
      showAppSnackBar(
        messenger,
        'Impossible de supprimer le bilan.',
        type: TypeMessage.erreur,
      );
      return;
    }
    showAppSnackBar(messenger, 'Bilan supprimé', type: TypeMessage.succes);
    navigator.pop();
  }

  Future<void> _renommer() async {
    final nom = await showAppFormModal<String>(
      context: context,
      title: 'Renommer le bilan',
      body: (_) => NomForm(initial: _c.titre),
    );
    if (nom != null && nom.isNotEmpty) {
      _c.definirTitre(nom, urgence: UrgenceEcriture.discret);
    }
  }

  // ── Sections ──────────────────────────────────────────────────────────────

  Widget _navigateur() {
    final ag = _c.agencement;
    final actif = _c.sectionActive;
    if (actif == null) {
      return const Center(child: Text('Ce bilan ne contient aucune section.'));
    }
    return SectionNavigator(
      sections: [
        for (final s in ag.sections) SectionNavItem(id: s.uuid, titre: s.titre),
      ],
      activeId: actif,
      presentation: ref.watch(presentationSectionsProvider),
      onSelect: _allerA,
      onReorder: _c.deplacerSection,
      // Ajouter, importer (#8), renommer et supprimer une section ne sont pas
      // proposés à la réalisation : boutons masqués.
      child: _corps(ag.section(actif)!),
    );
  }

  void _allerA(String uuid) {
    _c.allerA(uuid);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scroll.hasClients) _scroll.jumpTo(0);
    });
  }

  Widget _corps(SectionBilan section) {
    final ag = _c.agencement;
    final i = ag.indexSection(section.uuid);
    final precedente = i > 0 ? ag.sections[i - 1] : null;
    final suivante = i < ag.sections.length - 1 ? ag.sections[i + 1] : null;
    final pager = SectionPager(
      precedente: precedente?.titre,
      suivante: suivante?.titre,
      onPrecedente: precedente == null ? null : () => _allerA(precedente.uuid),
      onSuivante: suivante == null ? null : () => _allerA(suivante.uuid),
    );

    return LayoutBuilder(
      builder: (context, constraints) {
        final h = math.max(12.0, (constraints.maxWidth - _largeurMax) / 2);
        // Un appui dans le vide retire la sélection : les éléments, plus
        // profonds, ont déjà traité le même événement (voir `selectionner`).
        return Listener(
          behavior: HitTestBehavior.translucent,
          onPointerDown: (ev) => _c.selectionner(null, pointeur: ev.pointer),
          child: CustomScrollView(
            controller: _scroll,
            slivers: [
              _padded(
                h,
                Padding(padding: const EdgeInsets.only(top: 8), child: pager),
              ),
              _padded(h, _titreSection(section)),
              if (section.elements.isEmpty)
                _padded(
                  h,
                  Padding(
                    padding: const EdgeInsets.all(24),
                    child: Text(
                      'Cette section est vide.',
                      style: TextStyle(color: Colors.grey.shade500),
                    ),
                  ),
                )
              else
                _padded(
                  h,
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      for (final e in section.elements)
                        ElementSaisie(
                          key: ValueKey(e.uuid),
                          controleur: _c,
                          element: e,
                        ),
                    ],
                  ),
                ),
              SliverPadding(
                padding: EdgeInsets.symmetric(horizontal: h),
                sliver: SliverFillRemaining(
                  hasScrollBody: false,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const Spacer(),
                      Padding(
                        padding: const EdgeInsets.only(top: 16, bottom: 16),
                        child: pager,
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _padded(double h, Widget child) => SliverPadding(
    padding: EdgeInsets.symmetric(horizontal: h),
    sliver: SliverToBoxAdapter(child: child),
  );

  Widget _titreSection(SectionBilan s) => Padding(
    padding: const EdgeInsets.fromLTRB(4, 8, 4, 8),
    child: Row(
      children: [
        const Icon(Icons.view_agenda_outlined, color: AppColors.primary),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            s.titre.isEmpty ? 'Sans titre' : s.titre,
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
              color: AppColors.primary,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
        _boutonToutReplier(s),
      ],
    ),
  );

  /// « Tout replier » / « Tout développer » sur la ligne du titre : agit sur
  /// tous les blocs titrés de la section. Absent si la section n'en a aucun.
  /// Libellé réduit à l'icône sur écran étroit (smartphone).
  Widget _boutonToutReplier(SectionBilan s) {
    final blocs = ControleurBilan.blocsRepliables(s.elements);
    if (blocs.isEmpty) return const SizedBox.shrink();
    return ValueListenableBuilder<Set<String>>(
      valueListenable: _c.repliees,
      builder: (context, repliees, _) {
        final tousReplies = blocs.every(repliees.contains);
        final libelle = tousReplies ? 'Tout développer' : 'Tout replier';
        final icone = tousReplies ? Icons.unfold_more : Icons.unfold_less;
        void action() => _c.toutReplierOuDeplier(s);
        return estEcranLarge(context)
            ? TextButton.icon(
                onPressed: action,
                icon: Icon(icone, size: 20),
                label: Text(libelle),
              )
            : IconButton(
                tooltip: libelle,
                onPressed: action,
                icon: Icon(icone),
              );
      },
    );
  }
}

// ── Barre d'état : statut et date ───────────────────────────────────────────

/// Ligne sous le titre, dans l'AppBar : **statut** (menu à 4 valeurs, R7.5) et
/// **date** (sélecteur plafonné au jour courant, R7.21). Défilement horizontal
/// si l'écran est étroit. Les tags de bilan s'y ajoutent à l'étape 7.7.
class _BarreEtat extends ConsumerWidget {
  const _BarreEtat({required this.controleur, this.enLigne = false});

  final ControleurBilan controleur;

  /// Puces seules (sur la ligne du titre), sans défilement ni marges. Les tags
  /// y sont limités à [_maxTagsEnLigne] puis résumés (« +n »).
  final bool enLigne;

  static const int _maxTagsEnLigne = 2;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = controleur;
    final statut = c.statut;
    final tags = ref.watch(tagsDuBilanProvider(c.bilanUuid)).valueOrNull ??
        const <BilanTag>[];
    final visibles = enLigne ? tags.take(_maxTagsEnLigne).toList() : tags;
    final masques = tags.length - visibles.length;
    final puces = Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        PopupMenuButton<StatutBilan>(
          tooltip: 'Statut du bilan',
          initialValue: statut,
          onSelected: c.definirStatut,
          itemBuilder: (_) => [
            for (final s in StatutBilan.values)
              CheckedPopupMenuItem(
                value: s,
                checked: s == statut,
                child: Row(
                  children: [
                    CircleAvatar(backgroundColor: Color(s.couleur), radius: 6),
                    const SizedBox(width: 8),
                    Text(s.libelle),
                  ],
                ),
              ),
          ],
          child: _Puce(
            leading: CircleAvatar(
              backgroundColor: Color(statut.couleur),
              radius: 6,
            ),
            label: statut.libelle,
            menu: true,
          ),
        ),
        const SizedBox(width: 8),
        InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: () => _choisirDate(context),
          child: _Puce(
            leading: const Icon(
              Icons.event_outlined,
              size: 16,
              color: Colors.white,
            ),
            label: DateFormat('dd/MM/yyyy').format(c.date),
          ),
        ),
        // Tags de bilan (R7.8) : écriture immédiate depuis le sélecteur.
        for (final tag in visibles) ...[
          const SizedBox(width: 8),
          _Puce(
            leading: CircleAvatar(
              backgroundColor: Color(tag.couleur),
              radius: 6,
            ),
            label: tag.nom,
          ),
        ],
        if (masques > 0) ...[
          const SizedBox(width: 8),
          _Puce(leading: const SizedBox.shrink(), label: '+$masques'),
        ],
        const SizedBox(width: 8),
        Tooltip(
          message: 'Tags du bilan',
          child: InkWell(
            borderRadius: BorderRadius.circular(16),
            onTap: () => choisirTagsBilan(context, c.bilanUuid),
            child: _Puce(
              leading: const Icon(
                Icons.sell_outlined,
                size: 16,
                color: Colors.white,
              ),
              label: tags.isEmpty ? 'Tags' : '',
            ),
          ),
        ),
      ],
    );
    if (enLigne) return puces;
    return Align(
      alignment: Alignment.centerLeft,
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 10),
        child: puces,
      ),
    );
  }

  Future<void> _choisirDate(BuildContext context) async {
    final c = controleur;
    final maintenant = DateTime.now();
    final aujourdhui = DateTime(
      maintenant.year,
      maintenant.month,
      maintenant.day,
    );
    final choisie = await showDatePicker(
      context: context,
      initialDate: c.date.isAfter(aujourdhui) ? aujourdhui : c.date,
      firstDate: DateTime(2000),
      // Antidatage possible, jamais au-delà du jour courant (R7.3, R7.21).
      lastDate: aujourdhui,
    );
    if (choisie != null) c.definirDate(choisie);
  }
}

/// Puce de l'AppBar (même style que les tags de la fiche traitement).
class _Puce extends StatelessWidget {
  const _Puce({required this.leading, required this.label, this.menu = false});

  final Widget leading;
  final String label;

  /// Affiche une flèche : la puce ouvre un menu.
  final bool menu;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white24),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          leading,
          const SizedBox(width: 6),
          Text(
            label,
            style: const TextStyle(color: Colors.white, fontSize: 13),
          ),
          if (menu) ...[
            const SizedBox(width: 2),
            const Icon(Icons.arrow_drop_down, size: 18, color: Colors.white),
          ],
        ],
      ),
    );
  }
}
