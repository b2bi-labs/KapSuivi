import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/utils/date_input_formatter.dart';
import '../../../bilan/data/repositories/bilan_tag_repository.dart';
import '../../../traitements/data/repositories/tag_repository.dart';
import '../../data/models/filtre_documents.dart';
import '../providers/filtre_documents_provider.dart';

/// Résumé du filtre actif : une puce **retirable** par critère, pour lire le
/// filtre sans ouvrir le panneau (spec `documents`, R4.4).
class PucesFiltre extends ConsumerWidget {
  const PucesFiltre({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final f = ref.watch(filtreDocumentsProvider.select((e) => e.filtre));
    final notifier = ref.read(filtreDocumentsProvider.notifier);
    final nomsBilan = {
      for (final t in ref.watch(bilanTagsProvider).valueOrNull ?? const []) t.uuid: t.nom,
    };
    final nomsTraitement = {
      for (final t in ref.watch(tagsStreamProvider).valueOrNull ?? const []) t.uuid: t.nom,
    };

    final puces = <(String, VoidCallback)>[
      for (final t in f.types)
        ('Type : ${t.libelle}',
            () => notifier.modifier((f) => f.copyWith(types: {...f.types}..remove(t)))),
      for (final s in f.statuts)
        (s.libelle,
            () => notifier.modifier((f) => f.copyWith(statuts: {...f.statuts}..remove(s)))),
      if (f.sansTagDocument)
        ('Document sans tag',
            () => notifier.modifier((f) => f.copyWith(sansTagDocument: false)))
      else
        for (final u in f.tagsDocument)
          (
            '${f.modeTagsDocument == ModeTags.tous && f.tagsDocument.length > 1 ? 'Document (tous) : ' : 'Document : '}'
                '${nomsBilan[u] ?? 'tag supprimé'}',
            () => notifier.modifier(
                (f) => f.copyWith(tagsDocument: {...f.tagsDocument}..remove(u)))
          ),
      if (f.nom.trim().isNotEmpty)
        ('Titre : « ${f.nom.trim()} »',
            () => notifier.modifier((f) => f.copyWith(nom: ''))),
      if (f.periode != null && !f.periode!.estVide)
        (_libellePeriode(f.periode!),
            () => notifier.modifier((f) => f.copyWith(effacerPeriode: true))),
      if (f.etatTraitement != EtatTraitement.tous)
        ('Traitement ${f.etatTraitement == EtatTraitement.actif ? 'actif' : 'clôturé'}',
            () => notifier.modifier(
                (f) => f.copyWith(etatTraitement: EtatTraitement.tous))),
      if (f.sansTagTraitement)
        ('Traitement sans tag',
            () => notifier.modifier((f) => f.copyWith(sansTagTraitement: false)))
      else
        for (final u in f.tagsTraitement)
          (
            '${f.modeTagsTraitement == ModeTags.tous && f.tagsTraitement.length > 1 ? 'Traitement (tous) : ' : 'Traitement : '}'
                '${nomsTraitement[u] ?? 'tag supprimé'}',
            () => notifier.modifier((f) =>
                f.copyWith(tagsTraitement: {...f.tagsTraitement}..remove(u)))
          ),
    ];

    if (puces.isEmpty) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 4),
      child: Align(
        alignment: Alignment.centerLeft,
        child: Wrap(
          spacing: 8,
          runSpacing: 4,
          children: [
            for (final (libelle, retirer) in puces)
              InputChip(
                label: Text(libelle, style: const TextStyle(fontSize: 12)),
                visualDensity: VisualDensity.compact,
                onDeleted: retirer,
                deleteButtonTooltipMessage: 'Retirer ce critère',
              ),
          ],
        ),
      ),
    );
  }

  static String _libellePeriode(PeriodeDate p) {
    if (p.relatif != null) return p.relatif!.libelle;
    final debut = p.debut == null ? null : DateInputFormatter.format(p.debut!);
    final fin = p.fin == null ? null : DateInputFormatter.format(p.fin!);
    if (debut != null && fin != null) return 'Du $debut au $fin';
    if (debut != null) return 'Depuis le $debut';
    return 'Jusqu\'au $fin';
  }
}
