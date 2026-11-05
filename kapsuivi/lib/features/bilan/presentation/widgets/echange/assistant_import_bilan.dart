import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../../../core/constants/app_constants.dart';
import '../../../../../core/theme/app_colors.dart';
import '../../../../../core/widgets/app_snackbar.dart';
import '../../../data/models/fichier_echange_bilan.dart';
import '../../../data/repositories/echange_bilan_repository.dart';
import 'groupe_echange_entete.dart';

/// Assistant d'**import** de la Base Bilan (`.ksmodele`, R1.9, R1.21–R1.26,
/// design §9.6.8).
///
/// Sélection du fichier → **récapitulatif** (description, date, version, liste
/// par type avec statut nouveau / identique / conflit), cases cochables avec
/// **dépendances verrouillées** (R1.21), **résolution par conflit** (écraser /
/// ignorer / copier), puis import en **une transaction** (R1.26).
///
/// Point d'entrée : [ouvrirImportBilan] (choisit le fichier, gère les erreurs
/// de lecture / version, puis ouvre le dialogue de récapitulatif).
Future<void> ouvrirImportBilan(BuildContext context, WidgetRef ref) async {
  final messenger = ScaffoldMessenger.of(context);
  final picked = await FilePicker.platform.pickFiles(
    dialogTitle: 'Choisir un fichier d\'échange',
    type: FileType.any,
    withData: false,
  );
  final chemin = picked?.files.single.path;
  if (chemin == null) return;

  if (!chemin.toLowerCase().endsWith(AppConstants.bilanExchangeExtension)) {
    showAppSnackBar(
        messenger,
        'Fichier non reconnu (attendu : '
        '${AppConstants.bilanExchangeExtension}).',
        type: TypeMessage.erreur);
    return;
  }

  FichierEchangeBilan fichier;
  try {
    final contenu = await File(chemin).readAsString();
    fichier = FichierEchangeBilan.decode(contenu);
  } on VersionEchangeException catch (e) {
    showAppSnackBar(messenger, e.toString(), type: TypeMessage.erreur);
    return;
  } catch (_) {
    showAppSnackBar(messenger, 'Fichier d\'échange illisible ou corrompu.',
        type: TypeMessage.erreur);
    return;
  }

  if (fichier.estVide) {
    showAppSnackBar(messenger, 'Ce fichier ne contient aucun élément.',
        type: TypeMessage.info);
    return;
  }

  final analyse = await ref.read(echangeBilanRepositoryProvider).analyser(fichier);
  if (!context.mounted) return;

  await showDialog<void>(
    context: context,
    builder: (_) => Dialog(
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxWidth: 600,
          maxHeight: MediaQuery.of(context).size.height * 0.9,
        ),
        child: RecapImportBilan(analyse: analyse),
      ),
    ),
  );
}

/// Récapitulatif d'import : liste des éléments par type avec statut, cases
/// cochables (dépendances verrouillées), résolution de conflit par élément.
/// Public pour être testable isolément.
class RecapImportBilan extends ConsumerStatefulWidget {
  const RecapImportBilan({super.key, required this.analyse});

  final AnalyseImport analyse;

  @override
  ConsumerState<RecapImportBilan> createState() => _RecapImportState();
}

class _RecapImportState extends ConsumerState<RecapImportBilan> {
  /// Éléments retenus (cochés). Par défaut : nouveaux + conflits (pas les
  /// identiques, réutilisés silencieusement — R1.21).
  final _selection = <String>{};

  /// Choix de résolution par conflit (uuid → résolution).
  final _choix = <String, ResolutionConflit>{};
  bool _busy = false;

  /// Groupes repliés (clés 'modeles' / 'scores' / 'fonds').
  final _replies = <String>{};

  AnalyseImport get _a => widget.analyse;

  @override
  void initState() {
    super.initState();
    for (final e in [..._a.modeles, ..._a.scores, ..._a.fonds]) {
      if (e.statut != StatutImport.identique) _selection.add(e.uuid);
      if (e.statut == StatutImport.conflit) {
        _choix[e.uuid] = ResolutionConflit.ecraser;
      }
    }
  }

  /// uuids des dépendances (scores / fonds) des modèles retenus : verrouillées.
  Set<String> get _verrouilles =>
      _a.dependancesDeModelesSelectionnes(_selection);

  @override
  Widget build(BuildContext context) {
    final f = _a.fichier;
    final verrouilles = _verrouilles;
    // Une dépendance verrouillée est **de fait sélectionnée** : on l'ajoute à
    // la sélection pour que sa case soit cochée, que son menu de résolution de
    // conflit s'affiche et qu'elle soit bien importée. (Décocher le modèle la
    // relâche : elle sort de `verrouilles` mais reste cochée — décochable.)
    _selection.addAll(verrouilles);
    final date = f.dateExport == null
        ? '—'
        : DateFormat('dd/MM/yyyy').format(f.dateExport!);

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(24, 16, 12, 0),
          child: Row(
            children: [
              Expanded(
                child: Text('Importer des éléments',
                    style: Theme.of(context).textTheme.titleLarge),
              ),
              IconButton(
                icon: const Icon(Icons.close),
                tooltip: 'Fermer',
                onPressed: () => Navigator.pop(context),
              ),
            ],
          ),
        ),
        if (f.description.trim().isNotEmpty || f.versionApp.isNotEmpty)
          Padding(
            padding: const EdgeInsets.fromLTRB(24, 4, 24, 0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (f.description.trim().isNotEmpty)
                  Text(f.description.trim(),
                      style: const TextStyle(fontStyle: FontStyle.italic)),
                const SizedBox(height: 2),
                Text('Exporté le $date · KapSuivi ${f.versionApp}',
                    style:
                        TextStyle(color: Colors.grey.shade600, fontSize: 12)),
              ],
            ),
          ),
        const Divider(height: 16),
        Flexible(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(8, 0, 8, 8),
            children: [
              _groupe('modeles', 'Modèles', Icons.assignment_outlined,
                  _a.modeles, verrouilles),
              _groupe('scores', 'Scores', Icons.calculate_outlined,
                  _a.scores, verrouilles),
              _groupe('fonds', 'Fonds de body chart',
                  Icons.accessibility_new_outlined, _a.fonds, verrouilles),
            ],
          ),
        ),
        const Divider(height: 1),
        Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Text('${_aImporter()} à importer',
                  style: TextStyle(color: Colors.grey.shade600)),
              const Spacer(),
              FilledButton.icon(
                onPressed: _aImporter() == 0 || _busy ? null : _importer,
                style: FilledButton.styleFrom(
                    backgroundColor: AppColors.accent,
                    foregroundColor: Colors.white),
                icon: _busy
                    ? const SizedBox(
                        width: 16,
                        height: 16,
                        child: CircularProgressIndicator(strokeWidth: 2))
                    : const Icon(Icons.file_download_outlined),
                label: const Text('Importer'),
              ),
            ],
          ),
        ),
      ],
    );
  }

  int _aImporter() {
    var n = 0;
    for (final e in [..._a.modeles, ..._a.scores, ..._a.fonds]) {
      if (!_selection.contains(e.uuid)) continue;
      if (e.statut == StatutImport.identique) continue;
      if (e.statut == StatutImport.conflit &&
          (_choix[e.uuid] ?? ResolutionConflit.ignorer) ==
              ResolutionConflit.ignorer) {
        continue;
      }
      n++;
    }
    return n;
  }

  Widget _groupe(String cle, String titre, IconData icone,
      List<ElementImport> elements, Set<String> verrouilles) {
    if (elements.isEmpty) return const SizedBox.shrink();
    final replie = _replies.contains(cle);

    // Éléments **librement** (dé)cochables : ni identiques (jamais cochés,
    // R1.21) ni verrouillés (dépendances d'un modèle retenu). « Tout
    // sélectionner » ne touche qu'à eux — il ne force donc jamais un identique
    // ni ne relâche un verrouillé.
    final cochables = [
      for (final e in elements)
        if (e.statut != StatutImport.identique && !verrouilles.contains(e.uuid))
          e.uuid,
    ];
    final tousCoches =
        cochables.isNotEmpty && cochables.every(_selection.contains);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        GroupeEchangeEnTete(
          titre: titre,
          icone: icone,
          replie: replie,
          onBasculerRepli: () => setState(
              () => replie ? _replies.remove(cle) : _replies.add(cle)),
          tousCoches: tousCoches,
          onToutCocher: cochables.isEmpty
              ? null
              : (v) => setState(() => v
                  ? _selection.addAll(cochables)
                  : _selection.removeAll(cochables)),
        ),
        if (!replie)
          for (final e in elements) _ligne(e, verrouilles.contains(e.uuid)),
      ],
    );
  }

  Widget _ligne(ElementImport e, bool verrouille) {
    final identique = e.statut == StatutImport.identique;
    final coche = _selection.contains(e.uuid);
    final conflit = e.statut == StatutImport.conflit;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        CheckboxListTile(
          dense: true,
          value: coche,
          // Identique : réutilisé, aucun choix (R1.21). Verrouillé : dépendance
          // d'un modèle retenu, cochée et non décochable (R1.21/R1.19).
          onChanged: identique || verrouille
              ? null
              : (v) => setState(
                  () => v == true ? _selection.add(e.uuid) : _selection.remove(e.uuid)),
          title: Text(e.nom, overflow: TextOverflow.ellipsis),
          subtitle: Row(
            children: [
              _puceStatut(e.statut),
              if (verrouille) ...[
                const SizedBox(width: 6),
                Text('requis par un modèle',
                    style:
                        TextStyle(color: Colors.grey.shade500, fontSize: 11)),
              ],
            ],
          ),
          controlAffinity: ListTileControlAffinity.leading,
        ),
        // Résolution d'un conflit, si l'élément est retenu.
        if (conflit && coche)
          Padding(
            padding: const EdgeInsets.fromLTRB(56, 0, 16, 8),
            child: SegmentedButton<ResolutionConflit>(
              showSelectedIcon: false,
              style: const ButtonStyle(
                  visualDensity: VisualDensity.compact,
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap),
              segments: const [
                ButtonSegment(
                    value: ResolutionConflit.ecraser, label: Text('Écraser')),
                ButtonSegment(
                    value: ResolutionConflit.ignorer, label: Text('Ignorer')),
                ButtonSegment(
                    value: ResolutionConflit.copier, label: Text('Copier')),
              ],
              selected: {_choix[e.uuid] ?? ResolutionConflit.ecraser},
              onSelectionChanged: (s) =>
                  setState(() => _choix[e.uuid] = s.first),
            ),
          ),
      ],
    );
  }

  Widget _puceStatut(StatutImport statut) {
    final (Color c, String t) = switch (statut) {
      StatutImport.nouveau => (AppColors.success, 'Nouveau'),
      StatutImport.identique => (Colors.grey, 'Identique'),
      StatutImport.conflit => (AppColors.accent, 'En conflit'),
    };
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        color: c.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Text(t, style: TextStyle(color: c, fontSize: 11, fontWeight: FontWeight.w600)),
    );
  }

  Future<void> _importer() async {
    final messenger = ScaffoldMessenger.of(context);
    setState(() => _busy = true);
    try {
      await ref.read(echangeBilanRepositoryProvider).appliquerImport(
            _a,
            selection: _selection,
            choix: _choix,
          );
      if (!mounted) return;
      Navigator.pop(context);
      showAppSnackBar(messenger, 'Import terminé', type: TypeMessage.succes);
    } catch (e) {
      if (mounted) setState(() => _busy = false);
      showAppSnackBar(messenger, 'Échec de l\'import : $e',
          type: TypeMessage.erreur);
    }
  }
}
