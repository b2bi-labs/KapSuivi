import 'dart:convert';

import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../../core/theme/app_colors.dart';
import '../../../../../core/widgets/app_form_modal.dart';
import '../../../data/models/annotation_body_chart.dart';
import '../../../data/repositories/fond_body_chart_repository.dart';
import '../modele/body_chart_apercu.dart';
import 'calque_painter.dart';

/// Résultat du dialogue : fond retenu (null = aucun) et calque validé.
class ResultatAnnotation {
  const ResultatAnnotation({required this.fondUuid, required this.annotation});

  final String? fondUuid;
  final AnnotationBodyChart annotation;
}

/// Ouvre le dialogue d'annotation (quasi plein écran, R3.47). Retourne null si
/// le kiné annule.
Future<ResultatAnnotation?> annoterBodyChart(
  BuildContext context, {
  required String? fondUuid,
  required AnnotationBodyChart annotation,
}) {
  return showAppFormModal<ResultatAnnotation>(
    context: context,
    title: 'Annoter',
    pleinEcran: true,
    body: (_) => AnnotationDialog(fondUuid: fondUuid, annotation: annotation),
  );
}

enum _Outil { crayon, tampon, gomme }

/// Dialogue d'annotation d'un body chart (design §10.11, R3.47–R3.53).
///
/// - **Gestes** : montage hybride. Un `Listener` (événements bruts) lit le
///   tracé, le tampon et la gomme à **un** pointeur ; à partir de **deux**
///   pointeurs (ou d'un clic non principal à la souris) le tracé en cours est
///   annulé et `panEnabled` passe à vrai : l'`InteractiveViewer` pince, zoome et
///   déplace. Zoom purement visuel : les objets restent en coordonnées 0–1.
/// - **Annuler / rétablir** : deux piles d'états du calque ; toute nouvelle
///   action vide la pile rétablir.
/// - Rien n'est écrit avant **Valider**.
class AnnotationDialog extends ConsumerStatefulWidget {
  const AnnotationDialog({
    super.key,
    required this.fondUuid,
    required this.annotation,
  });

  final String? fondUuid;
  final AnnotationBodyChart annotation;

  /// Tolérance de la gomme, en pixels écran (indépendante du zoom).
  static const double toleranceGommePx = 14;

  @override
  ConsumerState<AnnotationDialog> createState() => _AnnotationDialogState();
}

class _AnnotationDialogState extends ConsumerState<AnnotationDialog> {
  late String? _fondUuid = widget.fondUuid;
  late AnnotationBodyChart _annotation = widget.annotation;
  final List<AnnotationBodyChart> _annuler = [];
  final List<AnnotationBodyChart> _retablir = [];

  _Outil _outil = _Outil.crayon;
  FormeTampon _forme = FormeTampon.croix;
  int _couleur = CouleursAnnotation.rouge;
  int _taille = TaillesAnnotation.defaut;

  final ValueNotifier<List<double>> _enCours = ValueNotifier(const []);
  final TransformationController _transfo = TransformationController();
  final Map<int, Offset> _pointeurs = {};
  bool _deplacement = false;
  bool _traceActif = false;
  int? _surligne;
  Size _tailleFond = Size.zero;

  bool get _modifie =>
      _fondUuid != widget.fondUuid ||
      jsonEncode(_annotation.toJson()) !=
          jsonEncode(widget.annotation.toJson());

  @override
  void dispose() {
    _enCours.dispose();
    _transfo.dispose();
    super.dispose();
  }

  // ── Actions sur le calque ─────────────────────────────────────────────────

  void _pousser(AnnotationBodyChart nouveau) {
    setState(() {
      _annuler.add(_annotation);
      _retablir.clear();
      _annotation = nouveau;
      _surligne = null;
    });
  }

  void _annulerAction() {
    if (_annuler.isEmpty) return;
    setState(() {
      _retablir.add(_annotation);
      _annotation = _annuler.removeLast();
      _surligne = null;
    });
  }

  void _retablirAction() {
    if (_retablir.isEmpty) return;
    setState(() {
      _annuler.add(_annotation);
      _annotation = _retablir.removeLast();
      _surligne = null;
    });
  }

  Future<bool> _confirmer(String titre, String detail, String action) async {
    final ok = await showAdaptiveDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog.adaptive(
        title: Text(titre),
        content: Text(detail),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('Annuler')),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: FilledButton.styleFrom(backgroundColor: Colors.red),
            child: Text(action),
          ),
        ],
      ),
    );
    return ok == true && mounted;
  }

  Future<void> _toutEffacer() async {
    if (_annotation.estVide) return;
    if (!await _confirmer('Tout effacer ?',
        'Toutes les annotations seront supprimées (annulable).', 'Effacer')) {
      return;
    }
    _pousser(_annotation.vider());
  }

  Future<void> _changerFond() async {
    final fond = await choisirFond(context);
    if (fond == null || !mounted || fond.uuid == _fondUuid) return;
    if (!_annotation.estVide &&
        !await _confirmer('Changer de fond ?',
            'Les annotations seront supprimées.', 'Changer')) {
      return;
    }
    setState(() {
      _fondUuid = fond.uuid;
      _annotation = _annotation.vider();
      _annuler.clear();
      _retablir.clear();
      _surligne = null;
      _transfo.value = Matrix4.identity();
    });
  }

  Future<void> _quitter() async {
    if (_modifie &&
        !await _confirmer('Quitter sans valider ?',
            'Les modifications seront perdues.', 'Quitter')) {
      return;
    }
    if (mounted) Navigator.pop(context);
  }

  void _valider() => Navigator.pop(
      context, ResultatAnnotation(fondUuid: _fondUuid, annotation: _annotation));

  // ── Gestes ────────────────────────────────────────────────────────────────

  /// Point normalisé 0–1 (null si hors du fond).
  Offset? _vers01(Offset local, {bool borner = false}) {
    if (_tailleFond.isEmpty) return null;
    final x = local.dx / _tailleFond.width;
    final y = local.dy / _tailleFond.height;
    if (borner) return Offset(x.clamp(0.0, 1.0), y.clamp(0.0, 1.0));
    if (x < 0 || x > 1 || y < 0 || y > 1) return null;
    return Offset(x, y);
  }

  void _definirDeplacement(bool v) {
    if (_deplacement != v) setState(() => _deplacement = v);
  }

  void _annulerGeste() {
    _enCours.value = const [];
    _traceActif = false;
    if (_surligne != null) setState(() => _surligne = null);
  }

  void _surPointeurBas(PointerDownEvent e) {
    _pointeurs[e.pointer] = e.localPosition;
    final secondaire = e.kind == PointerDeviceKind.mouse &&
        e.buttons != kPrimaryButton;
    if (_pointeurs.length >= 2 || secondaire) {
      _annulerGeste();
      _definirDeplacement(true);
      return;
    }
    switch (_outil) {
      case _Outil.crayon:
        final p = _vers01(e.localPosition, borner: true);
        if (p == null) return;
        _traceActif = true;
        _enCours.value = AnnotationBodyChart.ajouterPoint(const [], p.dx, p.dy);
      case _Outil.gomme:
        _majSurligne(e.localPosition);
      case _Outil.tampon:
        break;
    }
  }

  void _surPointeurDeplace(PointerMoveEvent e) {
    _pointeurs[e.pointer] = e.localPosition;
    if (_pointeurs.length != 1 || _deplacement) return;
    switch (_outil) {
      case _Outil.crayon:
        if (!_traceActif) return;
        final p = _vers01(e.localPosition, borner: true);
        if (p == null) return;
        _enCours.value =
            AnnotationBodyChart.ajouterPoint(_enCours.value, p.dx, p.dy);
      case _Outil.gomme:
        _majSurligne(e.localPosition);
      case _Outil.tampon:
        break;
    }
  }

  void _surPointeurHaut(PointerUpEvent e) {
    final seul = _pointeurs.length == 1 && !_deplacement;
    _pointeurs.remove(e.pointer);
    if (seul) _terminerGeste(e.localPosition);
    if (_pointeurs.isEmpty) {
      _traceActif = false;
      _definirDeplacement(false);
    }
  }

  void _surPointeurAnnule(PointerCancelEvent e) {
    _pointeurs.remove(e.pointer);
    _annulerGeste();
    if (_pointeurs.isEmpty) _definirDeplacement(false);
  }

  void _terminerGeste(Offset local) {
    switch (_outil) {
      case _Outil.crayon:
        if (!_traceActif) return;
        final p = _vers01(local, borner: true);
        var points = _enCours.value;
        if (p != null) {
          points = AnnotationBodyChart.ajouterPoint(points, p.dx, p.dy);
        }
        _enCours.value = const [];
        _traceActif = false;
        if (points.length < 2) return;
        _pousser(_annotation.ajouter(TraitAnnotation(
          couleur: _couleur,
          taille: _taille,
          points: AnnotationBodyChart.simplifier(points),
        )));
      case _Outil.tampon:
        final p = _vers01(local);
        if (p == null) return;
        _pousser(_annotation.ajouter(TamponAnnotation(
          couleur: _couleur,
          taille: _taille,
          forme: _forme,
          x: p.dx,
          y: p.dy,
        )));
      case _Outil.gomme:
        final index = _surligne;
        if (index == null) return;
        _pousser(_annotation.retirer(index));
    }
  }

  /// Surligne l'objet visé par la gomme (au contact, ou au survol à la souris).
  void _majSurligne(Offset local) {
    final p = _vers01(local);
    int? index;
    if (p != null) {
      final zoom = _transfo.value.getMaxScaleOnAxis();
      index = _annotation.objetLePlusProche(
        p.dx,
        p.dy,
        largeur: _tailleFond.width,
        hauteur: _tailleFond.height,
        tolerancePx: AnnotationDialog.toleranceGommePx / zoom,
      );
    }
    if (index != _surligne) setState(() => _surligne = index);
  }

  void _surSurvol(PointerHoverEvent e) {
    if (_outil == _Outil.gomme) _majSurligne(e.localPosition);
  }

  // ── Interface ─────────────────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _quitter();
      },
      child: Material(
        color: Theme.of(context).colorScheme.surface,
        child: Column(
          children: [
            _barreSuperieure(context),
            const Divider(height: 1),
            Expanded(
              child: Row(
                children: [
                  Expanded(child: _zoneDessin()),
                  const VerticalDivider(width: 1),
                  _barreLaterale(),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// Largeur de la barre à partir de laquelle « Changer de fond » et « Tout
  /// effacer » portent leur libellé ; en dessous, icônes seules ; sous 600 px,
  /// menu « ⋮ » (R3.47).
  static const double _largeurLibelles = 1100;

  Widget _barreSuperieure(BuildContext context) {
    return LayoutBuilder(
      builder: (context, c) => _contenuBarre(context,
          etroit: c.maxWidth < 600, libelles: c.maxWidth >= _largeurLibelles),
    );
  }

  Widget _contenuBarre(BuildContext context,
      {required bool etroit, required bool libelles}) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      child: Row(
        children: [
          if (!etroit)
            Padding(
              padding: const EdgeInsets.only(right: 16),
              child: Text('Annoter',
                  style: Theme.of(context).textTheme.titleLarge),
            ),
          Expanded(
            child: Align(
              alignment: Alignment.centerLeft,
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: [
                    SegmentedButton<int>(
                      key: const Key('annotation-taille'),
                      showSelectedIcon: false,
                      segments: [
                        for (var i = 0; i < TaillesAnnotation.nbCrans; i++)
                          ButtonSegment(
                            value: i,
                            tooltip: ['Petit', 'Moyen', 'Grand'][i],
                            icon: Icon(Icons.circle, size: 8.0 + 4 * i),
                            label: libelles
                                ? Text(['Petit', 'Moyen', 'Grand'][i])
                                : null,
                          ),
                      ],
                      selected: {_taille},
                      onSelectionChanged: (s) =>
                          setState(() => _taille = s.first),
                    ),
                    if (!etroit) ...[
                      const SizedBox(width: 12),
                      if (libelles) ...[
                        TextButton.icon(
                          onPressed: _changerFond,
                          icon: const Icon(Icons.wallpaper_outlined),
                          label: const Text('Changer de fond'),
                        ),
                        TextButton.icon(
                          onPressed: _annotation.estVide ? null : _toutEffacer,
                          icon: const Icon(Icons.delete_sweep_outlined),
                          label: const Text('Tout effacer'),
                        ),
                      ] else ...[
                        IconButton(
                          tooltip: 'Changer de fond',
                          onPressed: _changerFond,
                          icon: const Icon(Icons.wallpaper_outlined),
                        ),
                        IconButton(
                          tooltip: 'Tout effacer',
                          onPressed: _annotation.estVide ? null : _toutEffacer,
                          icon: const Icon(Icons.delete_sweep_outlined),
                        ),
                      ],
                    ],
                  ],
                ),
              ),
            ),
          ),
          if (etroit)
            PopupMenuButton<String>(
              tooltip: 'Plus d\'actions',
              onSelected: (a) =>
                  a == 'fond' ? _changerFond() : _toutEffacer(),
              itemBuilder: (_) => [
                const PopupMenuItem(
                    value: 'fond', child: Text('Changer de fond')),
                PopupMenuItem(
                    value: 'effacer',
                    enabled: !_annotation.estVide,
                    child: const Text('Tout effacer')),
              ],
            ),
          const SizedBox(width: 4),
          OutlinedButton(onPressed: _quitter, child: const Text('Annuler')),
          const SizedBox(width: 8),
          FilledButton(
            onPressed: _valider,
            style: FilledButton.styleFrom(
                backgroundColor: AppColors.accent,
                foregroundColor: Colors.black87),
            child: const Text('Valider'),
          ),
        ],
      ),
    );
  }

  Widget _barreLaterale() {
    Widget outil(_Outil o, IconData icone, IconData active, String aide) =>
        IconButton(
          tooltip: aide,
          isSelected: _outil == o,
          icon: Icon(icone),
          selectedIcon: Icon(active, color: AppColors.primaryDark),
          style: IconButton.styleFrom(
              backgroundColor:
                  _outil == o ? AppColors.secondary : Colors.transparent),
          onPressed: () => setState(() {
            _outil = o;
            _surligne = null;
          }),
        );

    const formes = <FormeTampon, (IconData, String)>{
      FormeTampon.croix: (Icons.close, 'Croix'),
      FormeTampon.plus: (Icons.add, 'Plus'),
      FormeTampon.rond: (Icons.radio_button_unchecked, 'Rond'),
      FormeTampon.triangle: (Icons.change_history, 'Triangle'),
      FormeTampon.flecheBas: (Icons.south_east, 'Flèche vers le bas'),
      FormeTampon.flecheBasMiroir: (
        Icons.south_west,
        'Flèche vers le bas (miroir)'
      ),
    };

    return SizedBox(
      width: 76,
      child: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: Column(
          children: [
            outil(_Outil.crayon, Icons.edit_outlined, Icons.edit, 'Crayon'),
            outil(_Outil.tampon, Icons.approval_outlined, Icons.approval,
                'Tampon'),
            outil(_Outil.gomme, Icons.auto_fix_normal_outlined,
                Icons.auto_fix_normal, 'Gomme'),
            if (_outil == _Outil.tampon) ...[
              const Divider(height: 16),
              Wrap(
                alignment: WrapAlignment.center,
                children: [
                  for (final e in formes.entries)
                    IconButton(
                      tooltip: e.value.$2,
                      iconSize: 20,
                      isSelected: _forme == e.key,
                      icon: Icon(e.value.$1),
                      selectedIcon:
                          Icon(e.value.$1, color: AppColors.primaryDark),
                      style: IconButton.styleFrom(
                          minimumSize: const Size.square(34),
                          padding: EdgeInsets.zero,
                          backgroundColor: _forme == e.key
                              ? AppColors.secondary
                              : Colors.transparent),
                      onPressed: () => setState(() => _forme = e.key),
                    ),
                ],
              ),
            ],
            const Divider(height: 16),
            IconButton(
              tooltip: 'Annuler la dernière action',
              icon: const Icon(Icons.undo),
              onPressed: _annuler.isEmpty ? null : _annulerAction,
            ),
            IconButton(
              tooltip: 'Rétablir',
              icon: const Icon(Icons.redo),
              onPressed: _retablir.isEmpty ? null : _retablirAction,
            ),
            const Divider(height: 16),
            for (final c in CouleursAnnotation.palette)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 4),
                child: InkResponse(
                  key: Key('couleur-${c.toRadixString(16)}'),
                  onTap: () => setState(() => _couleur = c),
                  child: Container(
                    width: 32,
                    height: 32,
                    decoration: BoxDecoration(
                      color: Color(c),
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: _couleur == c
                            ? Theme.of(context).colorScheme.onSurface
                            : Colors.transparent,
                        width: 3,
                      ),
                    ),
                    child: _couleur == c
                        ? const Icon(Icons.check, size: 16, color: Colors.white)
                        : null,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _zoneDessin() {
    final uuid = _fondUuid;
    if (uuid == null) return const _Message('Aucun fond sélectionné.');
    final fondAsync = ref.watch(fondBodyChartByUuidProvider(uuid));
    return fondAsync.when(
      loading: () => const Center(child: CircularProgressIndicator.adaptive()),
      error: (_, _) => const _Message('Fond introuvable.'),
      data: (fond) {
        if (fond == null) return const _Message('Fond introuvable.');
        final ratio = ref
            .watch(fondRatioProvider(
                (origine: fond.origine, chemin: fond.imagePath)))
            .valueOrNull;
        if (ratio == null) {
          return const _Message('Image du fond illisible.');
        }
        return LayoutBuilder(builder: (context, c) {
          // Rectangle du fond : ratio intrinsèque, maximisé dans la zone.
          final maxW = c.maxWidth - 16;
          final maxH = c.maxHeight - 16;
          var w = maxW;
          var h = w / ratio;
          if (h > maxH) {
            h = maxH;
            w = h * ratio;
          }
          _tailleFond = Size(w, h);
          return InteractiveViewer(
            transformationController: _transfo,
            minScale: 1,
            maxScale: 6,
            panEnabled: _deplacement,
            child: SizedBox(
              width: c.maxWidth,
              height: c.maxHeight,
              child: Center(
                child: Listener(
                  onPointerDown: _surPointeurBas,
                  onPointerMove: _surPointeurDeplace,
                  onPointerUp: _surPointeurHaut,
                  onPointerCancel: _surPointeurAnnule,
                  onPointerHover: _surSurvol,
                  child: SizedBox(
                    key: const Key('annotation-fond'),
                    width: w,
                    height: h,
                    child: Stack(
                      fit: StackFit.expand,
                      children: [
                        ImageFondBodyChart(fond: fond, fit: BoxFit.fill),
                        RepaintBoundary(
                          child: CustomPaint(
                            painter: CalquePainter(
                                annotation: _annotation, surligne: _surligne),
                          ),
                        ),
                        CustomPaint(
                          painter: TraitEnCoursPainter(
                              points: _enCours,
                              couleur: _couleur,
                              taille: _taille),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          );
        });
      },
    );
  }
}

class _Message extends StatelessWidget {
  const _Message(this.texte);

  final String texte;

  @override
  Widget build(BuildContext context) => Center(
        child: Text(texte, style: TextStyle(color: Colors.grey.shade600)),
      );
}
