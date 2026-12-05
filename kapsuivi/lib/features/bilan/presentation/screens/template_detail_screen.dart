import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show LogicalKeyboardKey;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:uuid/uuid.dart';
import '../../../../core/database/app_database.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/app_form_modal.dart';
import '../../../../core/widgets/app_snackbar.dart';
import '../../data/models/template_definition.dart';
import '../../data/repositories/template_repository.dart';
import '../widgets/modele/bloc_form.dart';
import '../widgets/modele/body_chart_apercu.dart';
import '../widgets/modele/champ_form.dart';
import '../widgets/modele/colonnes_form.dart';
import '../widgets/modele/element_card.dart';
import '../widgets/modele/score_selecteur.dart';
import '../widgets/modele/tableau_form.dart';
import '../widgets/modele/element_form_commun.dart';
import '../widgets/modele/glisser_deposer.dart';
import '../widgets/modele/palette_modele.dart';
import '../widgets/modele/texte_form.dart';
import '../widgets/echange/assistant_export_bilan.dart';
import '../widgets/nom_form.dart';
import '../widgets/rappel_sauvegarde.dart';
import '../widgets/sections/assistant_import_sections.dart';
import '../widgets/sections/section_navigator.dart';
import '../widgets/sections/section_pager.dart';

/// Éditeur WYSIWYG d'un **modèle de bilan** (R2.10–R2.22, design §9.6) —
/// plein écran, hors shell, comme l'éditeur de score.
///
/// Les sections s'affichent **une à la fois** via le [SectionNavigator]
/// (onglets ou rail, bascule temporaire dans le menu « ⋮ »), encadrées par les
/// boutons précédente / suivante. Toutes les modifications restent dans un
/// **brouillon** jusqu'au bouton **Sauvegarder** ; quitter avec des
/// modifications non sauvegardées demande confirmation.
///
/// Les éléments s'insèrent depuis la **palette** (à droite en panneau
/// permanent sur grand écran, sinon en tiroir ouvert depuis l'AppBar) et
/// s'affichent en **cartes** (rendu réel, Modifier / Dupliquer). Le
/// glisser-déposer arrive à l'étape 6.5.
class TemplateDetailScreen extends ConsumerStatefulWidget {
  const TemplateDetailScreen({
    super.key,
    required this.templateUuid,
    this.horloge,
  });

  final String templateUuid;

  /// Horloge (injectable pour les tests) ; `DateTime.now` par défaut.
  final DateTime Function()? horloge;

  @override
  ConsumerState<TemplateDetailScreen> createState() =>
      _TemplateDetailScreenState();
}

class _TemplateDetailScreenState extends ConsumerState<TemplateDetailScreen> {
  /// Dernière version enregistrée (relue depuis la base).
  Template? _source;

  /// Brouillon en cours d'édition.
  String _nom = '';
  TemplateDefinition _def = const TemplateDefinition();
  bool _initialise = false;
  bool _sauvegarde = false;

  /// Section affichée.
  String? _sectionActive;

  /// Sortie autorisée sans confirmation (après suppression / duplication).
  bool _sortieForcee = false;

  final _scroll = ScrollController();
  final _scaffoldKey = GlobalKey<ScaffoldState>();

  /// Focus clavier du mode « choisir la cible » (touche Échap).
  final _focusCiblage = FocusNode(debugLabel: 'ciblage');

  /// Blocs titrés repliés dans l'éditeur (état d'affichage, non enregistré).
  final Set<String> _replies = {};

  /// Élément qui a le **focus** (en-tête d'actions affiché), ou null.
  String? _selection;

  /// Emplacement sélectionné (case de tableau ou colonne) pour l'insertion par
  /// clic depuis la palette (R2.39, R2.48), ou null.
  EmplacementSelectionne? _emplacement;

  /// Texte fixe dont on choisit la cible du lien en cliquant dans l'éditeur
  /// (mode « choisir la cible »), ou null.
  String? _ciblageTexte;

  /// Élément existant en cours de déplacement (estompé), ou null.
  String? _enGlissement;

  /// Défilement automatique pendant un glisser, près des bords de la zone.
  final _zoneScroll = GlobalKey();
  Timer? _autoScroll;
  double _vitesseScroll = 0;

  /// Largeur max du contenu sur grand écran (lisibilité).
  static const double _largeurMax = 860;

  /// En dessous, la palette passe en tiroir (R2.20).
  static const double _largeurMinPalette = 1100;

  bool get _palettePermanente =>
      MediaQuery.sizeOf(context).width >= _largeurMinPalette;

  /// Instant de la **première modification non enregistrée** (null si le
  /// brouillon est à jour) : base du rappel de sauvegarde.
  DateTime? _modifieDepuis;

  /// Rafraîchit le temps écoulé tant que des modifications sont en attente.
  Timer? _rappel;

  DateTime _maintenant() => (widget.horloge ?? DateTime.now)();

  /// Suit l'apparition / la disparition de modifications non enregistrées.
  void _suivreModifications(bool modifie) {
    if (modifie) {
      _modifieDepuis ??= _maintenant();
      _rappel ??= Timer.periodic(const Duration(seconds: 15), (_) {
        if (mounted) setState(() {});
      });
    } else {
      _modifieDepuis = null;
      _rappel?.cancel();
      _rappel = null;
    }
  }

  @override
  void dispose() {
    _rappel?.cancel();
    _autoScroll?.cancel();
    _scroll.dispose();
    _focusCiblage.dispose();
    super.dispose();
  }

  bool get _modifie {
    final s = _source;
    if (s == null) return false;
    return _nom != s.nom ||
        _def.encode() != TemplateDefinition.decode(s.structure).encode();
  }

  /// Section active, ramenée sur une section existante si besoin.
  SectionModele get _section {
    final s = _sectionActive == null ? null : _def.section(_sectionActive!);
    return s ?? _def.sections.first;
  }

  void _maj(TemplateDefinition d) => setState(() => _def = d);

  @override
  Widget build(BuildContext context) {
    final templateAsync = ref.watch(templateByUuidProvider(widget.templateUuid));

    return templateAsync.when(
      loading: () => const Scaffold(
          body: Center(child: CircularProgressIndicator.adaptive())),
      error: (e, _) =>
          const Scaffold(body: Center(child: Text('Une erreur est survenue.'))),
      data: (template) {
        if (template == null) {
          return Scaffold(
            appBar: AppBar(),
            body: const Center(child: Text('Modèle introuvable')),
          );
        }
        _source = template;
        if (!_initialise) {
          _nom = template.nom;
          _def = TemplateDefinition.decode(template.structure);
          // Un modèle garde toujours au moins une section (R2.14).
          if (_def.sections.isEmpty) _def = TemplateDefinition.nouveau();
          _initialise = true;
        }
        _suivreModifications(_modifie);

        return PopScope(
          canPop: !_modifie || _sortieForcee,
          onPopInvokedWithResult: (didPop, _) async {
            if (didPop) return;
            if (await _confirmerSortie()) _quitter();
          },
          // Fin de glisser garantie (relâché hors cible, source démontée
          // — ex. tiroir de palette refermé pendant le glisser).
          child: Listener(
            onPointerUp: (_) => _finGlisser(),
            onPointerCancel: (_) => _finGlisser(),
            child: Scaffold(
            key: _scaffoldKey,
            appBar: _appBar(template),
            // Écran étroit : la palette s'ouvre par un « + » flottant.
            floatingActionButton: _palettePermanente
                ? null
                : FloatingActionButton(
                    tooltip: 'Insérer un élément',
                    backgroundColor: AppColors.accent,
                    foregroundColor: Colors.white,
                    onPressed: () =>
                        _scaffoldKey.currentState?.openEndDrawer(),
                    child: const Icon(Icons.add),
                  ),
            endDrawer: _palettePermanente
                ? null
                : Drawer(
                    width: PaletteModele.largeur + 20,
                    child: SafeArea(
                      child: PaletteModele(
                        glisser: _glisser,
                        enTiroir: true,
                        // Le voile du tiroir masquerait les cibles de dépôt.
                        onDebutGlisser: () =>
                            _scaffoldKey.currentState?.closeEndDrawer(),
                        onInserer: (e) {
                          _inserer(e);
                          // Refermé après une insertion par clic (R2.20).
                          _scaffoldKey.currentState?.closeEndDrawer();
                        },
                      ),
                    ),
                  ),
            body: SectionNavigator(
              sections: [
                for (final s in _def.sections)
                  SectionNavItem(id: s.uuid, titre: s.titre),
              ],
              activeId: _section.uuid,
              presentation: ref.watch(presentationSectionsProvider),
              onSelect: _allerA,
              onReorder: (id, i) => _maj(_def.deplacerSection(id, i)),
              onAdd: _ajouterSection,
              onImport: _importerSections,
              onRename: _renommerSection,
              onDelete: _def.sections.length > 1 ? _supprimerSection : null,
              // Déposer sur une section : en fin de section (R2.18).
              peutDeposer: (id, d) =>
                  d is DonneeGlisser &&
                  _verifierDepot(d, DansConteneur(id)) == null,
              onDeposer: (id, d) => _deposerSurSection(id, d as DonneeGlisser),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Expanded(child: _corps()),
                  if (_palettePermanente) ...[
                    const VerticalDivider(width: 1),
                    SizedBox(
                      width: PaletteModele.largeur,
                      child: PaletteModele(
                          glisser: _glisser, onInserer: _inserer),
                    ),
                  ],
                ],
              ),
            ),
          ),
          ),
        );
      },
    );
  }

  // ── Mise en page ──────────────────────────────────────────────────────────

  Widget _corps() {
    final section = _section;
    final i = _def.indexSection(section.uuid);
    final precedente = i > 0 ? _def.sections[i - 1] : null;
    final suivante = i < _def.sections.length - 1 ? _def.sections[i + 1] : null;
    final pager = SectionPager(
      precedente: precedente?.titre,
      suivante: suivante?.titre,
      onPrecedente: precedente == null ? null : () => _allerA(precedente.uuid),
      onSuivante: suivante == null ? null : () => _allerA(suivante.uuid),
    );

    final enCiblage = _texteEnCiblage;
    // Arbre **stable** : bandeau, raccourci et focus sont toujours présents (le
    // bandeau est seulement vide hors mode). Ajouter / retirer ces niveaux au
    // passage en mode « choisir la cible » démonterait et remonterait tout le
    // contenu de la section, ce qui perturbe l'arbre d'accessibilité de
    // Windows (« Failed to update ui::AXTree »).
    return CallbackShortcuts(
      bindings: {
        if (enCiblage != null)
          const SingleActivator(LogicalKeyboardKey.escape): _annulerCiblage,
      },
      child: Focus(
        focusNode: _focusCiblage,
        canRequestFocus: enCiblage != null,
        skipTraversal: true,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            enCiblage != null
                ? _bandeauCiblage(enCiblage)
                : const SizedBox.shrink(),
            Expanded(child: _contenuSection(section, pager)),
          ],
        ),
      ),
    );
  }

  Widget _contenuSection(SectionModele section, Widget pager) {
    return LayoutBuilder(builder: (context, constraints) {
      final h = math.max(12.0, (constraints.maxWidth - _largeurMax) / 2);
      // Un clic hors des éléments retire le focus (les éléments, plus
      // profonds, gagnent l'arène des gestes).
      return GestureDetector(
        key: _zoneScroll,
        behavior: HitTestBehavior.translucent,
        onTap: () {
          if (_selection != null) setState(() => _selection = null);
        },
        child: CustomScrollView(
        controller: _scroll,
        slivers: [
          _padded(h, Padding(padding: const EdgeInsets.only(top: 8), child: pager)),
          _padded(h, _titreSection(section)),
          if (section.elements.isEmpty)
            _padded(
                h,
                // Section vide : zone de dépôt (R2.17).
                ZoneDepot(
                  destination: DansConteneur(section.uuid, index: 0),
                  controleur: _glisser,
                  builder: (context, survol) => _Vide(
                    _palettePermanente
                        ? 'Cette section est vide. Ajoutez des éléments '
                            'depuis la palette (clic ou glisser).'
                        : 'Cette section est vide. Ouvrez la palette pour '
                            'ajouter des éléments.',
                    survol: survol,
                  ),
                ))
          else
            SliverPadding(
              padding: EdgeInsets.symmetric(horizontal: h),
              sliver: SliverList.builder(
                itemCount: section.elements.length,
                itemBuilder: (ctx, i) => ElementCard(
                  key: ValueKey(section.elements[i].uuid),
                  element: section.elements[i],
                  conteneurUuid: section.uuid,
                  index: i,
                  actions: _actions,
                ),
              ),
            ),
          // Pager du bas : en bas de l'écran si la section est courte, à la
          // suite du contenu sinon. L'espace libre au-dessus reçoit un dépôt
          // **en fin de section**.
          SliverPadding(
            padding: EdgeInsets.symmetric(horizontal: h),
            sliver: SliverFillRemaining(
              hasScrollBody: false,
              child: ZoneDepot(
                destination: DansConteneur(section.uuid),
                controleur: _glisser,
                builder: (context, survol) => Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    if (survol != null && section.elements.isNotEmpty)
                      Padding(
                        padding: const EdgeInsets.only(top: 2),
                        child: IndicateurInsertion(valide: survol),
                      ),
                    const Spacer(),
                    Padding(
                        // Écran étroit : place pour le « + » flottant, qui ne
                        // doit pas masquer « Section suivante ».
                        padding: EdgeInsets.only(
                            top: 16, bottom: _palettePermanente ? 16 : 88),
                        child: pager),
                  ],
                ),
              ),
            ),
          ),
        ],
        ),
      );
    });
  }

  Widget _padded(double h, Widget child) => SliverPadding(
        padding: EdgeInsets.symmetric(horizontal: h),
        sliver: SliverToBoxAdapter(child: child),
      );

  Widget _titreSection(SectionModele s) => Padding(
        padding: const EdgeInsets.fromLTRB(4, 8, 4, 8),
        child: Row(
          children: [
            const Icon(Icons.view_agenda_outlined, color: AppColors.primary),
            const SizedBox(width: 8),
            Expanded(
              child: Text(s.titre.isEmpty ? 'Sans titre' : s.titre,
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      color: AppColors.primary, fontWeight: FontWeight.w600)),
            ),
          ],
        ),
      );

  PreferredSizeWidget _appBar(Template template) {
    final modifie = _modifie;
    final presentation = ref.watch(presentationSectionsProvider);
    // Temps écoulé depuis la première modification non enregistrée.
    final depuis = _modifieDepuis;
    final ecoule = modifie && depuis != null
        ? _maintenant().difference(depuis)
        : Duration.zero;
    final rappel = modifie && ecoule >= delaiRappelSauvegarde;
    return AppBar(
      backgroundColor: AppColors.primary,
      foregroundColor: Colors.white,
      toolbarHeight: 64,
      title: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
              modifie
                  ? 'Modèle de bilan · Dernier enregistrement il y a '
                      '${formaterDureeEcoulee(ecoule)}'
                  : 'Modèle de bilan',
              style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.normal,
                  color: Colors.white70)),
          Text(_nom,
              style: const TextStyle(fontSize: 18),
              overflow: TextOverflow.ellipsis),
        ],
      ),
      actions: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4),
          child: BoutonSauvegarde(
            rappel: rappel,
            onPressed: modifie && !_sauvegarde ? _sauvegarder : null,
          ),
        ),
        PopupMenuButton<String>(
          onSelected: (v) => _onMenuAction(v, template),
          itemBuilder: (_) => [
            const PopupMenuItem(
                value: 'renommer',
                child: ListTile(
                  leading: Icon(Icons.edit_outlined),
                  title: Text('Renommer le modèle'),
                )),
            const PopupMenuDivider(),
            // Bascule temporaire (design §9.6.1) : à retirer une fois le
            // choix onglets / rail tranché.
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
            PopupMenuItem(
                value: 'dupliquer',
                // La copie part de la version enregistrée.
                enabled: !modifie,
                child: ListTile(
                  enabled: !modifie,
                  leading: const Icon(Icons.copy_outlined),
                  title: const Text('Dupliquer'),
                  subtitle: modifie ? const Text('Sauvegardez d\'abord') : null,
                )),
            PopupMenuItem(
                value: 'exporter',
                // L'export part de la version enregistrée du modèle.
                enabled: !modifie,
                child: ListTile(
                  enabled: !modifie,
                  leading: const Icon(Icons.file_upload_outlined),
                  title: const Text('Exporter'),
                  subtitle: modifie ? const Text('Sauvegardez d\'abord') : null,
                )),
            const PopupMenuItem(
                value: 'supprimer',
                child: ListTile(
                  leading: Icon(Icons.delete_outline, color: Colors.red),
                  title: Text('Supprimer', style: TextStyle(color: Colors.red)),
                )),
          ],
        ),
      ],
    );
  }

  // ── Éléments ─────────────────────────────────────────────────────────────

  ActionsElement get _actions => ActionsElement(
        selection: _selection,
        onSelectionner: (uuid) => setState(() {
          _selection = uuid;
          _emplacement = null;
        }),
        onModifier: _modifier,
        onDupliquer: _dupliquer,
        onAttribut: (e, a, v) => _maj(_def.remplacer(e.avecAttribut(a, v))),
        glisser: _glisser,
        estReplie: _replies.contains,
        onBasculerRepli: (uuid) => setState(
            () => _replies.contains(uuid) ? _replies.remove(uuid) : _replies.add(uuid)),
        emplacement: _emplacement,
        // Pendant le choix d'une cible, les cases et colonnes vides sont inertes.
        onSelectionnerEmplacement: _texteEnCiblage == null
            ? (e) => setState(() {
                  _emplacement = e;
                  if (e != null) _selection = null;
                })
            : (_) {},
        ciblage: _ciblage,
      );

  // ── Lien d'un texte fixe : choix de la cible dans l'éditeur ──────────────

  /// Texte en cours de liaison, s'il existe encore dans le brouillon.
  TexteModele? get _texteEnCiblage {
    final uuid = _ciblageTexte;
    if (uuid == null) return null;
    final e = _def.trouver(uuid);
    return e is TexteModele ? e : null;
  }

  CiblageLien? get _ciblage {
    final t = _texteEnCiblage;
    if (t == null) return null;
    return CiblageLien(
      eligibles: {for (final n in _def.ciblesDeLien(t.uuid)) n.element.uuid},
      onChoisir: _lierA,
    );
  }

  /// Un clic sur l'élément [cibleUuid] lie le texte en cours et sort du mode.
  void _lierA(String cibleUuid) {
    final texte = _texteEnCiblage;
    if (texte == null) return;
    final cible = CibleLien.pour(_def, texte.uuid)
        .where((c) => c.uuid == cibleUuid)
        .firstOrNull;
    if (cible == null) return;
    setState(() {
      _def = _def.remplacer(texte.copyWith(lieA: cibleUuid));
      _ciblageTexte = null;
      _selection = texte.uuid;
    });
    showAppSnackBar(ScaffoldMessenger.of(context),
        'Texte lié au champ ${cible.description}',
        type: TypeMessage.succes);
  }

  void _annulerCiblage() {
    if (_ciblageTexte != null) setState(() => _ciblageTexte = null);
  }

  /// Bandeau du mode « choisir la cible » : consigne et bouton Annuler.
  Widget _bandeauCiblage(TexteModele texte) {
    final apercu = texte.contenu.replaceAll('\n', ' ').trim();
    final court = apercu.length > 40 ? '${apercu.substring(0, 40)}…' : apercu;
    return Material(
      color: AppColors.accent.withValues(alpha: 0.18),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 6, 8, 6),
        child: Row(
          children: [
            const Icon(Icons.ads_click, color: AppColors.primaryDark),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                'Cliquez sur le champ, le bloc ou le tableau à lier au texte '
                '« $court » (cette section).',
                style: const TextStyle(fontWeight: FontWeight.w600),
              ),
            ),
            TextButton(
              onPressed: _annulerCiblage,
              child: const Text('Annuler'),
            ),
          ],
        ),
      ),
    );
  }

  // ── Glisser-déposer (R2.17, R2.18) ───────────────────────────────────────

  ControleurGlisser get _glisser => ControleurGlisser(
        verifier: _verifierDepot,
        deposer: _deposer,
        enGlissement: _enGlissement,
        onDebut: (d) {
          if (d is ElementExistant) setState(() => _enGlissement = d.uuid);
        },
        onFin: _finGlisser,
        onDeplacement: _majAutoScroll,
      );

  /// Raison du refus du dépôt (profondeur, bloc dans une case, bloc dans son
  /// propre contenu…), ou null s'il est valide.
  RefusInsertion? _verifierDepot(DonneeGlisser d, DestinationModele dest) {
    final element = switch (d) {
      NouvelElement(:final element) => element,
      ElementExistant(:final uuid) => _def.trouver(uuid),
    };
    if (element == null) return RefusInsertion.destinationIntrouvable;
    return _def.verifierInsertion(element, dest);
  }

  /// Applique un dépôt : insertion d'une copie neuve (palette) ou
  /// déplacement ; l'élément déposé prend le focus.
  void _deposer(DonneeGlisser d, DestinationModele dest) {
    _finGlisser();
    try {
      switch (d) {
        case NouvelElement(:final element):
          var e = element.copierAvecNouveauxIds(const Uuid().v4);
          // Score / body chart déposé : sélecteur obligatoire (R2.19).
          if (e is ChampModele && e.type.exigeReference) {
            _choisirReference(e).then((avecRef) {
              if (avecRef == null || !mounted) return;
              try {
                setState(() {
                  _def = _def.inserer(avecRef, dest);
                  _selection = avecRef.uuid;
                });
              } on InsertionInvalideException catch (ex) {
                showAppSnackBar(ScaffoldMessenger.of(context), ex.raison.message,
                    type: TypeMessage.erreur);
              }
            });
            return;
          }
          setState(() {
            _def = _def.inserer(e, dest);
            _selection = e.uuid;
          });
        case ElementExistant(:final uuid):
          // Dépôt sur une case occupée d'un tableau : échange (R2.41).
          if (dest case DansCase(:final tableauUuid, :final ligne, :final colonne)) {
            final t = _def.trouver(tableauUuid);
            final n = _def.noeud(uuid);
            if (t is TableauModele &&
                t.cases[ligne][colonne] != null &&
                n?.caseTableau != null) {
              final src = n!.caseTableau!;
              setState(() {
                _def = _def.echanger(
                  DansCase(tableauUuid, ligne: src.ligne, colonne: src.colonne),
                  DansCase(tableauUuid, ligne: ligne, colonne: colonne),
                );
                _selection = uuid;
              });
              return;
            }
          }
          setState(() {
            _def = _def.deplacer(uuid, dest);
            _selection = uuid;
          });
      }
    } on InsertionInvalideException catch (e) {
      showAppSnackBar(ScaffoldMessenger.of(context), e.raison.message,
          type: TypeMessage.erreur);
    }
  }

  /// Dépôt sur une section du navigateur : en fin de section. Vers une autre
  /// section que l'active, l'élément quitte la vue : on le signale.
  void _deposerSurSection(String sectionId, DonneeGlisser d) {
    _deposer(d, DansConteneur(sectionId));
    if (sectionId != _section.uuid && mounted) {
      setState(() => _selection = null);
      final titre = _def.section(sectionId)?.titre ?? '';
      showAppSnackBar(ScaffoldMessenger.of(context),
          'Ajouté à la fin de la section « $titre »');
    }
  }

  /// Défile quand le pointeur approche du haut / bas de la zone de contenu.
  void _majAutoScroll(Offset global) {
    final box = _zoneScroll.currentContext?.findRenderObject();
    if (box is! RenderBox || !_scroll.hasClients) return;
    final p = box.globalToLocal(global);
    const marge = 60.0, max = 18.0;
    var v = 0.0;
    if (p.dx >= 0 && p.dx <= box.size.width) {
      if (p.dy < marge) {
        v = -((marge - p.dy) / marge).clamp(0.0, 1.0) * max;
      } else if (p.dy > box.size.height - marge) {
        v = ((p.dy - (box.size.height - marge)) / marge).clamp(0.0, 1.0) *
            max;
      }
    }
    _vitesseScroll = v;
    if (v == 0) {
      _autoScroll?.cancel();
      _autoScroll = null;
    } else {
      _autoScroll ??=
          Timer.periodic(const Duration(milliseconds: 16), (_) {
        if (!_scroll.hasClients) return;
        final pos = _scroll.position;
        final cible = (pos.pixels + _vitesseScroll)
            .clamp(pos.minScrollExtent, pos.maxScrollExtent);
        if (cible != pos.pixels) _scroll.jumpTo(cible);
      });
    }
  }

  void _finGlisser() {
    _autoScroll?.cancel();
    _autoScroll = null;
    if (_enGlissement != null && mounted) {
      setState(() => _enGlissement = null);
    }
  }

  /// Insertion par clic dans la palette : en dernier dans la section active,
  /// au premier niveau (R2.16), avec la configuration par défaut (R2.19).
  Future<void> _inserer(ElementPalette p) async {
    var element = p.creer();
    // Score / body chart : sélecteur obligatoire ; annuler = pas d'insertion
    // (R2.19).
    if (element is ChampModele && element.type.exigeReference) {
      final avecRef = await _choisirReference(element);
      if (avecRef == null) return;
      element = avecRef;
    }
    // Emplacement sélectionné (case / colonne) : insertion ciblée (R2.39/R2.48).
    final empl = _emplacement;
    if (empl != null) {
      _insererDansEmplacement(element, empl);
      return;
    }
    setState(() {
      _def = _def.insererEnDernier(element, _section.uuid);
      _selection = element.uuid; // l'élément inséré prend le focus
    });
    // Montre l'élément inséré.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scroll.hasClients) {
        _scroll.animateTo(_scroll.position.maxScrollExtent,
            duration: const Duration(milliseconds: 250), curve: Curves.easeOut);
      }
    });
  }

  /// Ouvre le sélecteur de score / fond pour un champ qui l'exige (R2.19).
  /// Retourne le champ complété (libellé = nom de la référence), ou null si
  /// la sélection est annulée.
  Future<ChampModele?> _choisirReference(ChampModele champ) async {
    if (champ.type == TypeChamp.score) {
      final score = await choisirScore(context);
      if (score == null || !mounted) return null;
      return champ.copyWith(
        libelle: score.nom,
        params: {'scoreUuid': score.uuid},
      );
    }
    final fond = await choisirFond(context);
    if (fond == null || !mounted) return null;
    return champ.copyWith(
      libelle: fond.nom,
      params: {'fondUuid': fond.uuid},
    );
  }

  /// Insertion d'un élément dans l'emplacement sélectionné (case ou colonne).
  void _insererDansEmplacement(
      ElementModele element, EmplacementSelectionne empl) {
    final DestinationModele dest = switch (empl) {
      CaseSelectionnee(:final tableauUuid, :final ligne, :final colonne) =>
        DansCase(tableauUuid, ligne: ligne, colonne: colonne),
      ColonneSelectionnee(:final colonnesUuid, :final colonne) =>
        DansColonne(colonnesUuid, colonne: colonne),
    };
    final refus = _def.verifierInsertion(element, dest);
    if (refus != null) {
      showAppSnackBar(ScaffoldMessenger.of(context), refus.message,
          type: TypeMessage.erreur);
      return;
    }
    setState(() {
      _def = _def.inserer(element, dest);
      _selection = element.uuid;
      _emplacement = null;
    });
  }

  /// « Modifier » : formulaire du type d'élément, qui porte aussi Supprimer.
  Future<void> _modifier(ElementModele e) async {
    final (String titre, double largeur, Widget Function() form) = switch (e) {
      ChampModele c => (
          'Modifier le champ',
          640.0,
          () => ChampForm(champ: c),
        ),
      TexteModele t => (
          'Modifier le texte',
          640.0,
          () => TexteForm(texte: t, cibles: CibleLien.pour(_def, t.uuid)),
        ),
      BlocModele() => ('Modifier le bloc', 520.0, () => BlocForm(bloc: e)),
      TableauModele t =>
        ('Modifier le tableau', 520.0, () => TableauForm(tableau: t)),
      ColonnesModele c =>
        ('Modifier les colonnes', 420.0, () => ColonnesForm(colonnes: c)),
    };
    final result = await showAppFormModal<ElementFormResult>(
      context: context,
      title: titre,
      maxWidth: largeur,
      body: (_) => form(),
    );
    if (result == null) return;
    setState(() {
      if (result.supprimer) {
        _def = _def.supprimer(e.uuid);
        if (_selection == e.uuid) _selection = null;
      } else {
        _def = _def.remplacer(result.valeur!);
        if (result.choisirCible) {
          // Le texte est enregistré au brouillon ; on attend le clic sur sa
          // cible (Annuler ou Échap pour renoncer).
          _ciblageTexte = e.uuid;
          _selection = null;
          _emplacement = null;
        }
      }
    });
    if (result.choisirCible) {
      // Le focus passe au conteneur du mode pour que Échap l'annule.
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted && _ciblageTexte != null) _focusCiblage.requestFocus();
      });
    }
  }

  /// Duplique l'élément juste en dessous ; la copie prend le focus.
  void _dupliquer(ElementModele e) {
    final avant = {for (final n in _def.noeuds) n.element.uuid};
    final def = _def.dupliquer(e.uuid);
    // La copie est le seul uuid apparu (nouveaux uuids profonds compris).
    final copie = [
      for (final n in def.noeuds)
        if (!avant.contains(n.element.uuid)) n.element.uuid,
    ];
    setState(() {
      _def = def;
      if (copie.isNotEmpty) _selection = copie.first;
    });
  }

  // ── Sections ─────────────────────────────────────────────────────────────

  /// Change de section et ramène la vue en haut (R2.22).
  void _allerA(String uuid) {
    setState(() {
      if (uuid != _sectionActive) {
        _selection = null;
        // Les cibles d'un lien sont celles de la section du texte.
        _ciblageTexte = null;
      }
      _sectionActive = uuid;
    });
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scroll.hasClients) _scroll.jumpTo(0);
    });
  }

  /// Ajoute une section en dernier et l'active (R2.14).
  void _ajouterSection() {
    final titres = {for (final s in _def.sections) s.titre};
    var n = _def.sections.length + 1;
    while (titres.contains('Section $n')) {
      n++;
    }
    final def = _def.ajouterSection('Section $n');
    _maj(def);
    _allerA(def.sections.last.uuid);
  }

  /// Import de sections d'un autre modèle (R2.14, R2.31, R2.52–R2.59) : les
  /// sections retenues (copies à uuids neufs) sont ajoutées **à la fin**, la
  /// première importée devient active et le brouillon est marqué modifié.
  /// Annuler ou valider sans section ne change rien (R2.55).
  Future<void> _importerSections() async {
    final importees = await importerSectionsDeModele(
      context,
      exclureTemplateUuid: widget.templateUuid,
    );
    if (importees == null || importees.isEmpty || !mounted) return;
    _maj(_def.ajouterSections(importees));
    _allerA(importees.first.uuid);
  }

  Future<void> _renommerSection() async {
    final s = _section;
    final titre = await showAppFormModal<String>(
      context: context,
      title: 'Renommer la section',
      body: (_) => NomForm(initial: s.titre, hint: 'Ex. Examen clinique'),
    );
    if (titre != null && titre.isNotEmpty) {
      _maj(_def.renommerSection(s.uuid, titre));
    }
  }

  Future<void> _supprimerSection() async {
    final s = _section;
    if (s.elements.isNotEmpty) {
      final ok = await showAdaptiveDialog<bool>(
        context: context,
        builder: (dialogContext) => AlertDialog.adaptive(
          title: const Text('Supprimer cette section ?'),
          content: Text('La section « ${s.titre} » et tout son contenu seront '
              'retirés du modèle.'),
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
      if (ok != true || !mounted) return;
    }
    final i = _def.indexSection(s.uuid);
    final def = _def.supprimerSection(s.uuid);
    _maj(def);
    // Active la section voisine (la précédente, sinon la nouvelle première).
    _allerA(def.sections[math.max(0, i - 1)].uuid);
  }

  // ── Sauvegarde et sortie ─────────────────────────────────────────────────

  Future<void> _sauvegarder() async {
    final problemes = _def.problemes();
    if (problemes.isNotEmpty) {
      final continuer = await showAdaptiveDialog<bool>(
        context: context,
        builder: (dialogContext) => AlertDialog.adaptive(
          title: const Text('Modèle incomplet'),
          content: Text('Le modèle pourra être enregistré, mais il reste des '
              'points à compléter :\n\n• ${problemes.join('\n• ')}'),
          actions: [
            TextButton(
                onPressed: () => Navigator.pop(dialogContext, false),
                child: const Text('Continuer l\'édition')),
            FilledButton(
              onPressed: () => Navigator.pop(dialogContext, true),
              child: const Text('Sauvegarder quand même'),
            ),
          ],
        ),
      );
      if (continuer != true) return;
    }
    if (!mounted) return;
    final messenger = ScaffoldMessenger.of(context);
    setState(() => _sauvegarde = true);
    await ref
        .read(templateRepositoryProvider)
        .enregistrer(widget.templateUuid, nom: _nom, definition: _def);
    if (!mounted) return;
    setState(() => _sauvegarde = false);
    showAppSnackBar(messenger, 'Modèle sauvegardé', type: TypeMessage.succes);
  }

  /// Quitte l'écran sans confirmation. Le retour est différé d'une frame pour
  /// que `PopScope` soit reconstruit avec `canPop: true` avant le pop.
  void _quitter() {
    if (!mounted) return;
    setState(() => _sortieForcee = true);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) context.pop();
    });
  }

  Future<bool> _confirmerSortie() async {
    final ok = await showAdaptiveDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog.adaptive(
        title: const Text('Quitter sans sauvegarder ?'),
        content: const Text(
            'Les modifications non sauvegardées de ce modèle seront perdues.'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: const Text('Rester')),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            style: FilledButton.styleFrom(backgroundColor: Colors.red),
            child: const Text('Quitter'),
          ),
        ],
      ),
    );
    return ok == true;
  }

  // ── Menu ─────────────────────────────────────────────────────────────────

  Future<void> _onMenuAction(String action, Template template) async {
    switch (action) {
      case 'renommer':
        final nom = await showAppFormModal<String>(
          context: context,
          title: 'Renommer le modèle',
          body: (_) => NomForm(initial: _nom),
        );
        // Le renommage fait partie du brouillon (sauvegardé avec le reste).
        if (nom != null && nom.isNotEmpty) setState(() => _nom = nom);
      case 'onglets':
        ref.read(presentationSectionsProvider.notifier).state =
            PresentationSections.onglets;
      case 'rail':
        ref.read(presentationSectionsProvider.notifier).state =
            PresentationSections.rail;
        if (MediaQuery.sizeOf(context).width < SectionNavigator.largeurMinRail &&
            mounted) {
          showAppSnackBar(
              ScaffoldMessenger.of(context),
              'Écran trop étroit pour le rail : les sections restent en '
              'onglets.');
        }
      case 'dupliquer':
        final uuid =
            await ref.read(templateRepositoryProvider).dupliquer(template);
        if (mounted) context.pushReplacement('/base-bilan/modeles/$uuid');
      case 'exporter':
        // Export du modèle courant (version enregistrée) + ses dépendances.
        await ouvrirExportBilan(context, modelePreCoche: template.uuid);
      case 'supprimer':
        await _supprimer(template);
    }
  }

  Future<void> _supprimer(Template template) async {
    final confirm = await showAdaptiveDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog.adaptive(
        title: const Text('Supprimer ce modèle ?'),
        content: Text('Le modèle « ${template.nom} » sera définitivement '
            'supprimé. Les bilans déjà réalisés ne sont pas affectés.'),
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
    if (confirm != true || !mounted) return;
    await ref.read(templateRepositoryProvider).supprimer(template.uuid);
    _quitter();
  }
}

/// Message de section vide ; [survol] : dépôt valide (accent) / refusé (rouge).
class _Vide extends StatelessWidget {
  const _Vide(this.texte, {this.survol});
  final String texte;
  final bool? survol;

  @override
  Widget build(BuildContext context) {
    final couleur = switch (survol) {
      true => AppColors.accent,
      false => AppColors.error,
      null => Colors.transparent,
    };
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 12),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: couleur, width: 1.5),
      ),
      child: Text(texte, style: TextStyle(color: Colors.grey.shade500)),
    );
  }
}
