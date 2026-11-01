import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/database/app_database.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/app_form_modal.dart';
import '../../../../core/widgets/app_snackbar.dart';
import '../../data/models/score_definition.dart';
import '../../data/repositories/score_repository.dart';
import '../widgets/nom_form.dart';
import '../widgets/score/interpretation_section.dart';
import '../widgets/score/question_card.dart';
import '../widgets/score/score_tester.dart';
import '../widgets/score/sous_champ_form.dart';

/// Éditeur WYSIWYG d'un score de la librairie (R4) — plein écran, hors shell
/// (rail masqué), comme le détail d'un traitement.
///
/// Page unique : **Formulaire** (questions, textes et résultats de score,
/// réordonnables par glisser-déposer), **Interprétation** (simple / avancé),
/// puis un bouton **Tester**. Toutes les modifications restent dans un
/// **brouillon** jusqu'au bouton **Sauvegarder** de la barre ; quitter avec des
/// modifications non sauvegardées demande confirmation.
class ScoreDetailScreen extends ConsumerStatefulWidget {
  const ScoreDetailScreen({super.key, required this.scoreUuid});

  final String scoreUuid;

  @override
  ConsumerState<ScoreDetailScreen> createState() => _ScoreDetailScreenState();
}

class _ScoreDetailScreenState extends ConsumerState<ScoreDetailScreen> {
  /// Dernière version enregistrée (relue depuis la base).
  Score? _source;

  /// Brouillon en cours d'édition.
  String _nom = '';
  ScoreDefinition _def = ScoreDefinition.empty;
  bool _initialise = false;
  bool _sauvegarde = false;

  /// Sortie autorisée sans confirmation (après suppression).
  bool _sortieForcee = false;

  /// Largeur max du contenu sur grand écran (lisibilité).
  static const double _largeurMax = 860;

  bool get _modifie {
    final s = _source;
    if (s == null) return false;
    return _nom != s.nom ||
        _def.encode() != ScoreDefinition.decode(s.definition).encode();
  }

  void _maj(ScoreDefinition d) => setState(() => _def = d);

  @override
  Widget build(BuildContext context) {
    final scoreAsync = ref.watch(scoreByUuidProvider(widget.scoreUuid));

    return scoreAsync.when(
      loading: () => const Scaffold(
          body: Center(child: CircularProgressIndicator.adaptive())),
      error: (e, _) =>
          const Scaffold(body: Center(child: Text('Une erreur est survenue.'))),
      data: (score) {
        if (score == null) {
          return Scaffold(
            appBar: AppBar(),
            body: const Center(child: Text('Score introuvable')),
          );
        }
        _source = score;
        if (!_initialise) {
          _nom = score.nom;
          _def = ScoreDefinition.decode(score.definition);
          _initialise = true;
        }

        return PopScope(
          canPop: !_modifie || _sortieForcee,
          onPopInvokedWithResult: (didPop, _) async {
            if (didPop) return;
            if (await _confirmerSortie()) _quitter();
          },
          child: Scaffold(
            appBar: _appBar(score),
            body: _corps(),
          ),
        );
      },
    );
  }

  // ── Mise en page ──────────────────────────────────────────────────────────

  Widget _corps() {
    final def = _def;
    return LayoutBuilder(builder: (context, constraints) {
      final h = math.max(12.0, (constraints.maxWidth - _largeurMax) / 2);
      return CustomScrollView(
        slivers: [
          _section(h, Icons.quiz_outlined, 'Formulaire'),
          if (def.sousChamps.isEmpty)
            _padded(
                h,
                const _Vide('Ajoutez des questions, des textes pour guider la '
                    'saisie, et au moins un résultat de score.')),
          SliverPadding(
            padding: EdgeInsets.symmetric(horizontal: h),
            sliver: SliverReorderableList(
              itemCount: def.sousChamps.length,
              onReorderItem: _reordonner,
              proxyDecorator: (child, index, animation) => Material(
                elevation: 6,
                color: Colors.transparent,
                borderRadius: BorderRadius.circular(16),
                child: child,
              ),
              itemBuilder: (ctx, i) => QuestionCard(
                // Clé liée à l'instance : stable pendant un déplacement.
                key: ObjectKey(def.sousChamps[i]),
                index: i,
                element: def.sousChamps[i],
                onModifier: () => _editer(index: i),
                onDupliquer: () => _dupliquer(i),
              ),
            ),
          ),
          _padded(
            h,
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  OutlinedButton.icon(
                    onPressed: () => _editer(),
                    icon: const Icon(Icons.add),
                    label: const Text('Question'),
                  ),
                  OutlinedButton.icon(
                    onPressed: () => _editer(type: TypeSousChamp.texte),
                    icon: const Icon(Icons.notes),
                    label: const Text('Texte'),
                  ),
                  OutlinedButton.icon(
                    onPressed: () => _editer(type: TypeSousChamp.resultat),
                    icon: const Icon(Icons.functions),
                    label: const Text('Résultat de score'),
                  ),
                ],
              ),
            ),
          ),
          _section(h, Icons.rule, 'Interprétation'),
          _padded(h, InterpretationSection(definition: def, onChanged: _maj)),
          _padded(
            h,
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 32),
              child: Center(
                child: FilledButton.icon(
                  style: FilledButton.styleFrom(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 28, vertical: 18),
                  ),
                  onPressed: def.resultats.isEmpty ? null : _tester,
                  icon: const Icon(Icons.play_arrow),
                  label: const Text('Tester le score'),
                ),
              ),
            ),
          ),
        ],
      );
    });
  }

  Widget _padded(double h, Widget child) => SliverPadding(
        padding: EdgeInsets.symmetric(horizontal: h),
        sliver: SliverToBoxAdapter(child: child),
      );

  Widget _section(double h, IconData icon, String titre) => _padded(
        h,
        Padding(
          padding: const EdgeInsets.fromLTRB(4, 24, 4, 8),
          child: Row(
            children: [
              Icon(icon, color: AppColors.primary),
              const SizedBox(width: 8),
              Text(titre,
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      color: AppColors.primary, fontWeight: FontWeight.w600)),
            ],
          ),
        ),
      );

  PreferredSizeWidget _appBar(Score score) {
    final modifie = _modifie;
    return AppBar(
      backgroundColor: AppColors.primary,
      foregroundColor: Colors.white,
      toolbarHeight: 64,
      title: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(modifie ? 'Score · modifications non sauvegardées' : 'Score',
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
          child: FilledButton.icon(
            style: FilledButton.styleFrom(
              backgroundColor: AppColors.accent,
              foregroundColor: Colors.white,
              disabledBackgroundColor: Colors.white24,
              disabledForegroundColor: Colors.white54,
            ),
            onPressed: modifie && !_sauvegarde ? _sauvegarder : null,
            icon: const Icon(Icons.save_outlined),
            label: const Text('Sauvegarder'),
          ),
        ),
        PopupMenuButton<String>(
          onSelected: (v) => _onMenuAction(v, score),
          itemBuilder: (_) => [
            const PopupMenuItem(
                value: 'renommer',
                child: ListTile(
                  leading: Icon(Icons.edit_outlined),
                  title: Text('Renommer'),
                )),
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

  // ── Édition du brouillon ──────────────────────────────────────────────────

  /// `to` est déjà ajusté par `onReorderItem` (index après retrait de `from`).
  void _reordonner(int from, int to) {
    if (to == from) return;
    final liste = [..._def.sousChamps];
    liste.insert(to, liste.removeAt(from));
    _maj(_def.copyWith(sousChamps: liste));
  }

  void _dupliquer(int index) {
    final s = _def.sousChamps[index];
    final id = s.type.estResultat
        ? _def.prochainIdentifiantResultat()
        : _def.prochainIdentifiantQuestion();
    final liste = [..._def.sousChamps]..insert(index + 1, s.dupliquer(id));
    _maj(_def.copyWith(sousChamps: liste));
  }

  /// Création (si [index] null) ou édition d'un élément.
  Future<void> _editer({int? index, TypeSousChamp? type}) async {
    final initial = index != null ? _def.sousChamps[index] : null;
    final t = initial?.type ?? type;
    final titre = switch ((t, initial == null)) {
      (TypeSousChamp.texte, true) => 'Nouveau texte',
      (TypeSousChamp.texte, false) => 'Modifier le texte',
      (TypeSousChamp.resultat, true) => 'Nouveau résultat de score',
      (TypeSousChamp.resultat, false) => 'Modifier le résultat de score',
      (_, true) => 'Nouvelle question',
      (_, false) => 'Modifier la question',
    };
    final result = await showAppFormModal<SousChampFormResult>(
      context: context,
      title: titre,
      maxWidth: 640,
      body: (_) => SousChampForm(
        definition: _def,
        index: index,
        typeInitial: type,
      ),
    );
    if (result == null) return;

    final liste = [..._def.sousChamps];
    if (result.supprimer) {
      liste.removeAt(index!);
    } else if (index != null) {
      liste[index] = result.valeur!;
    } else {
      liste.add(result.valeur!);
    }
    _maj(_def.copyWith(sousChamps: liste));
  }

  Future<void> _tester() {
    return showAppFormModal<void>(
      context: context,
      title: 'Tester « $_nom »',
      maxWidth: 720,
      body: (_) => ScoreTester(definition: _def),
    );
  }

  // ── Sauvegarde et sortie ─────────────────────────────────────────────────

  Future<void> _sauvegarder() async {
    final problemes = _def.problemes();
    if (problemes.isNotEmpty) {
      final continuer = await showAdaptiveDialog<bool>(
        context: context,
        builder: (dialogContext) => AlertDialog.adaptive(
          title: const Text('Score incomplet'),
          content: Text('Le score pourra être enregistré, mais il ne sera pas '
              'entièrement calculable :\n\n• ${problemes.join('\n• ')}'),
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
    setState(() => _sauvegarde = true);
    await ref
        .read(scoreRepositoryProvider)
        .enregistrer(widget.scoreUuid, nom: _nom, definition: _def);
    if (!mounted) return;
    setState(() => _sauvegarde = false);
    showAppSnackBar(ScaffoldMessenger.of(context), 'Score sauvegardé',
        type: TypeMessage.succes);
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
            'Les modifications non sauvegardées de ce score seront perdues.'),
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

  Future<void> _onMenuAction(String action, Score score) async {
    switch (action) {
      case 'renommer':
        final nom = await showAppFormModal<String>(
          context: context,
          title: 'Renommer le score',
          body: (_) => NomForm(initial: _nom),
        );
        // Le renommage fait partie du brouillon (sauvegardé avec le reste).
        if (nom != null && nom.isNotEmpty) setState(() => _nom = nom);
      case 'dupliquer':
        final uuid = await ref.read(scoreRepositoryProvider).dupliquer(score);
        if (mounted) context.pushReplacement('/base-bilan/scores/$uuid');
      case 'supprimer':
        await _supprimer(score);
    }
  }

  Future<void> _supprimer(Score score) async {
    final confirm = await showAdaptiveDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog.adaptive(
        title: const Text('Supprimer ce score ?'),
        content: Text('Le score « ${score.nom} » sera définitivement supprimé. '
            'Les bilans déjà réalisés ne sont pas affectés.'),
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

    try {
      await ref.read(scoreRepositoryProvider).supprimer(score.uuid);
      _quitter();
    } on ScoreUtiliseException catch (e) {
      if (!mounted) return;
      await showAdaptiveDialog<void>(
        context: context,
        builder: (dialogContext) => AlertDialog.adaptive(
          title: const Text('Suppression impossible'),
          content: Text('Ce score est utilisé par les modèles de bilan '
              'suivants :\n\n• ${e.modeles.join('\n• ')}\n\nRetirez-le de ces '
              'modèles avant de le supprimer.'),
          actions: [
            FilledButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text('Compris'),
            ),
          ],
        ),
      );
    }
  }
}

class _Vide extends StatelessWidget {
  const _Vide(this.texte);
  final String texte;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 4),
      child: Text(texte, style: TextStyle(color: Colors.grey.shade500)),
    );
  }
}
