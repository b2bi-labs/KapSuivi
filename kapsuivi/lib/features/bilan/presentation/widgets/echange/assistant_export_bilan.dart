import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../../core/constants/app_constants.dart';
import '../../../../../core/database/app_database.dart';
import '../../../../../core/theme/app_colors.dart';
import '../../../../../core/utils/text_utils.dart';
import '../../../../../core/widgets/app_search_field.dart';
import '../../../../../core/widgets/app_snackbar.dart';
import '../../../data/repositories/echange_bilan_repository.dart';
import '../../../data/repositories/fond_body_chart_repository.dart';
import '../../../data/repositories/score_repository.dart';
import '../../../data/repositories/template_repository.dart';
import 'groupe_echange_entete.dart';

/// Assistant d'**export** de la Base Bilan (`.ksmodele`, R1.6, R1.15–R1.20,
/// design §9.6.8).
///
/// Cases à cocher libres sur les trois librairies ; quand un **modèle** coché
/// référence un score ou un fond, celui-ci est **coché et verrouillé** (R1.19) ;
/// champ **description** ; bouton Exporter → `file_picker`.
///
/// Ouvert via [ouvrirExportBilan] (par la Base Bilan, [modelePreCoche] permet
/// de pré-cocher le modèle courant depuis l'éditeur).
class AssistantExportBilan extends ConsumerStatefulWidget {
  const AssistantExportBilan({super.key, this.modelePreCoche});

  final String? modelePreCoche;

  @override
  ConsumerState<AssistantExportBilan> createState() =>
      _AssistantExportBilanState();
}

Future<void> ouvrirExportBilan(BuildContext context, {String? modelePreCoche}) {
  return showDialog<void>(
    context: context,
    builder: (_) => Dialog(
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxWidth: 560,
          maxHeight: MediaQuery.of(context).size.height * 0.9,
        ),
        child: AssistantExportBilan(modelePreCoche: modelePreCoche),
      ),
    ),
  );
}

class _AssistantExportBilanState extends ConsumerState<AssistantExportBilan> {
  final _modelesCoches = <String>{};
  final _scoresCoches = <String>{};
  final _fondsCoches = <String>{};
  final _descriptionCtrl = TextEditingController();
  String _requete = '';
  bool _busy = false;

  /// Groupes repliés (clés 'modeles' / 'scores' / 'fonds').
  final _replies = <String>{};

  @override
  void initState() {
    super.initState();
    if (widget.modelePreCoche != null) _modelesCoches.add(widget.modelePreCoche!);
  }

  @override
  void dispose() {
    _descriptionCtrl.dispose();
    super.dispose();
  }

  EchangeBilanRepository get _repo =>
      ref.read(echangeBilanRepositoryProvider);

  /// Dépendances (scores / fonds) des modèles cochés : cochées + verrouillées.
  ({Set<String> scores, Set<String> fonds}) _dependances(
      List<Template> modeles) {
    final coches = modeles.where((m) => _modelesCoches.contains(m.uuid));
    return _repo.dependancesDeModeles(coches);
  }

  @override
  Widget build(BuildContext context) {
    final modeles = ref.watch(templatesProvider).valueOrNull ?? const [];
    final scores = ref.watch(scoresProvider).valueOrNull ?? const [];
    final fonds =
        ref.watch(fondsBodyChartActifsProvider).valueOrNull ?? const [];

    final dep = _dependances(modeles);

    final nbModeles = _modelesCoches.length;
    final nbScores = ({..._scoresCoches, ...dep.scores}).length;
    final nbFonds = ({..._fondsCoches, ...dep.fonds}).length;
    final total = nbModeles + nbScores + nbFonds;

    bool filtre(String nom) => TextUtils.correspond(nom, _requete);

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        _header(context),
        const Divider(height: 1),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
          child: AppSearchField(
            hint: 'Filtrer par nom...',
            onChanged: (v) => setState(() => _requete = v),
          ),
        ),
        Flexible(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(8, 4, 8, 8),
            children: [
              // Modèles : aucun n'est verrouillé.
              () {
                final visibles = [for (final m in modeles) if (filtre(m.nom)) m];
                final cochables = [for (final m in visibles) m.uuid];
                return _groupe(
                  cle: 'modeles',
                  titre: 'Modèles',
                  icone: Icons.assignment_outlined,
                  cochables: cochables,
                  tousCoches: cochables.isNotEmpty &&
                      cochables.every(_modelesCoches.contains),
                  onToutCocher: (v) => setState(() => v
                      ? _modelesCoches.addAll(cochables)
                      : _modelesCoches.removeAll(cochables)),
                  enfants: [
                    for (final m in visibles)
                      _ligne(
                        nom: m.nom,
                        coche: _modelesCoches.contains(m.uuid),
                        verrouille: false,
                        onChanged: (v) => setState(() => v
                            ? _modelesCoches.add(m.uuid)
                            : _modelesCoches.remove(m.uuid)),
                      ),
                  ],
                );
              }(),
              // Scores : les dépendances d'un modèle coché sont verrouillées.
              () {
                final visibles = [for (final s in scores) if (filtre(s.nom)) s];
                final cochables = [
                  for (final s in visibles)
                    if (!dep.scores.contains(s.uuid)) s.uuid,
                ];
                return _groupe(
                  cle: 'scores',
                  titre: 'Scores',
                  icone: Icons.calculate_outlined,
                  cochables: cochables,
                  tousCoches: cochables.isNotEmpty &&
                      cochables.every(_scoresCoches.contains),
                  onToutCocher: (v) => setState(() => v
                      ? _scoresCoches.addAll(cochables)
                      : _scoresCoches.removeAll(cochables)),
                  enfants: [
                    for (final s in visibles)
                      _ligne(
                        nom: s.nom,
                        coche: _scoresCoches.contains(s.uuid) ||
                            dep.scores.contains(s.uuid),
                        // Dépendance d'un modèle coché : verrouillée (R1.19).
                        verrouille: dep.scores.contains(s.uuid),
                        onChanged: (v) => setState(() => v
                            ? _scoresCoches.add(s.uuid)
                            : _scoresCoches.remove(s.uuid)),
                      ),
                  ],
                );
              }(),
              () {
                final visibles = [for (final f in fonds) if (filtre(f.nom)) f];
                final cochables = [
                  for (final f in visibles)
                    if (!dep.fonds.contains(f.uuid)) f.uuid,
                ];
                return _groupe(
                  cle: 'fonds',
                  titre: 'Fonds de body chart',
                  icone: Icons.accessibility_new_outlined,
                  cochables: cochables,
                  tousCoches: cochables.isNotEmpty &&
                      cochables.every(_fondsCoches.contains),
                  onToutCocher: (v) => setState(() => v
                      ? _fondsCoches.addAll(cochables)
                      : _fondsCoches.removeAll(cochables)),
                  enfants: [
                    for (final f in visibles)
                      _ligne(
                        nom: f.nom,
                        coche: _fondsCoches.contains(f.uuid) ||
                            dep.fonds.contains(f.uuid),
                        verrouille: dep.fonds.contains(f.uuid),
                        onChanged: (v) => setState(() => v
                            ? _fondsCoches.add(f.uuid)
                            : _fondsCoches.remove(f.uuid)),
                      ),
                  ],
                );
              }(),
            ],
          ),
        ),
        const Divider(height: 1),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
          child: TextField(
            controller: _descriptionCtrl,
            maxLines: 2,
            minLines: 1,
            keyboardType: TextInputType.multiline,
            textInputAction: TextInputAction.newline,
            decoration: const InputDecoration(
              labelText: 'Description (facultatif)',
              hintText: 'Ex. Trames épaule — partage confrères',
              border: OutlineInputBorder(),
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
          child: Row(
            children: [
              Text('$total élément${total > 1 ? 's' : ''}',
                  style: TextStyle(color: Colors.grey.shade600)),
              const Spacer(),
              FilledButton.icon(
                onPressed: total == 0 || _busy
                    ? null
                    : () => _exporter(modeles, scores, fonds, dep),
                style: FilledButton.styleFrom(
                    backgroundColor: AppColors.accent,
                    foregroundColor: Colors.white),
                icon: _busy
                    ? const SizedBox(
                        width: 16,
                        height: 16,
                        child: CircularProgressIndicator(strokeWidth: 2))
                    : const Icon(Icons.file_upload_outlined),
                label: const Text('Exporter'),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _header(BuildContext context) => Padding(
        padding: const EdgeInsets.fromLTRB(24, 16, 12, 0),
        child: Row(
          children: [
            Expanded(
              child: Text('Exporter des éléments',
                  style: Theme.of(context).textTheme.titleLarge),
            ),
            IconButton(
              icon: const Icon(Icons.close),
              tooltip: 'Fermer',
              onPressed: () => Navigator.pop(context),
            ),
          ],
        ),
      );

  Widget _groupe({
    required String cle,
    required String titre,
    required IconData icone,
    required List<Widget> enfants,
    required List<String> cochables,
    required bool tousCoches,
    required ValueChanged<bool> onToutCocher,
  }) {
    if (enfants.isEmpty) return const SizedBox.shrink();
    final replie = _replies.contains(cle);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        GroupeEchangeEnTete(
          titre: titre,
          icone: icone,
          replie: replie,
          onBasculerRepli: () => setState(
              () => replie ? _replies.remove(cle) : _replies.add(cle)),
          // « Tout sélectionner » désactivé si rien n'est cochable (tout
          // verrouillé) ; respecte donc R1.19.
          tousCoches: tousCoches,
          onToutCocher: cochables.isEmpty ? null : onToutCocher,
        ),
        if (!replie) ...enfants,
      ],
    );
  }

  Widget _ligne({
    required String nom,
    required bool coche,
    required bool verrouille,
    required ValueChanged<bool> onChanged,
  }) {
    return CheckboxListTile(
      dense: true,
      value: coche,
      // Verrouillé : affiché coché, non décochable (R1.19).
      onChanged: verrouille ? null : (v) => onChanged(v ?? false),
      title: Text(nom, overflow: TextOverflow.ellipsis),
      subtitle: verrouille
          ? Text('Requis par un modèle coché',
              style: TextStyle(color: Colors.grey.shade500, fontSize: 11))
          : null,
      controlAffinity: ListTileControlAffinity.leading,
    );
  }

  Future<void> _exporter(
    List<Template> modeles,
    List<Score> scores,
    List<FondBodyChart> fonds,
    ({Set<String> scores, Set<String> fonds}) dep,
  ) async {
    final messenger = ScaffoldMessenger.of(context);
    setState(() => _busy = true);
    try {
      final scoresCibles = {..._scoresCoches, ...dep.scores};
      final fondsCibles = {..._fondsCoches, ...dep.fonds};
      final fichier = await _repo.construireExport(
        modeles: [for (final m in modeles) if (_modelesCoches.contains(m.uuid)) m],
        scores: [for (final s in scores) if (scoresCibles.contains(s.uuid)) s],
        fonds: [for (final f in fonds) if (fondsCibles.contains(f.uuid)) f],
        description: _descriptionCtrl.text,
      );

      final nomDefaut =
          'base-bilan-${DateTime.now().toIso8601String().substring(0, 10)}'
          '${AppConstants.bilanExchangeExtension}';
      final chemin = await FilePicker.platform.saveFile(
        dialogTitle: 'Enregistrer le fichier d\'échange',
        fileName: nomDefaut,
        type: FileType.any,
      );
      if (chemin == null) {
        if (mounted) setState(() => _busy = false);
        return; // annulé
      }
      final cheminFinal =
          chemin.endsWith(AppConstants.bilanExchangeExtension)
              ? chemin
              : '$chemin${AppConstants.bilanExchangeExtension}';
      await File(cheminFinal).writeAsString(fichier.encode());

      if (!mounted) return;
      Navigator.pop(context);
      showAppSnackBar(messenger, 'Fichier d\'échange exporté',
          type: TypeMessage.succes);
    } catch (e) {
      if (mounted) setState(() => _busy = false);
      showAppSnackBar(messenger, 'Échec de l\'export : $e',
          type: TypeMessage.erreur);
    }
  }
}
