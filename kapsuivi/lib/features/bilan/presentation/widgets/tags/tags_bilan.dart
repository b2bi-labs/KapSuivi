import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../../core/database/app_database.dart';
import '../../../../../core/theme/app_colors.dart';
import '../../../../../core/widgets/app_form_modal.dart';
import '../../../../settings/presentation/widgets/ouvrir_gestion_tags.dart';
import '../../../data/repositories/bilan_tag_repository.dart';

/// Ouvre le sélecteur de tags d'un bilan (R7.8, R7.20, design §10.13). Chaque
/// bascule est **écrite immédiatement**, sans validation : le modal se ferme
/// simplement. Le lien « Gérer » ouvre la gestion des tags de bilan par-dessus
/// le modal, qui reste ouvert (on y revient une fois le tag créé).
Future<void> choisirTagsBilan(BuildContext context, String bilanUuid) {
  return showAppFormModal<void>(
    context: context,
    title: 'Tags du bilan',
    body: (_) => _SelecteurTags(bilanUuid: bilanUuid),
  );
}

class _SelecteurTags extends ConsumerWidget {
  const _SelecteurTags({required this.bilanUuid});

  final String bilanUuid;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tags = ref.watch(bilanTagsProvider).valueOrNull ?? const <BilanTag>[];
    final appliques = {
      for (final t in ref.watch(tagsDuBilanProvider(bilanUuid)).valueOrNull ??
          const <BilanTag>[])
        t.uuid,
    };
    final repo = ref.read(bilanTagRepositoryProvider);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            const Text('Tags', style: TextStyle(fontWeight: FontWeight.w600)),
            const Spacer(),
            TextButton.icon(
              onPressed: () => ouvrirGestionTagsBilan(context),
              icon: const Icon(Icons.settings, size: 18),
              label: const Text('Gérer'),
            ),
          ],
        ),
        if (tags.isEmpty)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 12),
            child: Text(
              'Aucun tag de bilan. Créez-en dans les paramètres.',
              style: TextStyle(color: Colors.grey.shade600),
            ),
          )
        else
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final tag in tags)
                _PuceSelection(
                  tag: tag,
                  selectionne: appliques.contains(tag.uuid),
                  onChanged: (v) =>
                      repo.definirLien(bilanUuid, tag.uuid, applique: v),
                ),
            ],
          ),
      ],
    );
  }
}

class _PuceSelection extends StatelessWidget {
  const _PuceSelection({
    required this.tag,
    required this.selectionne,
    required this.onChanged,
  });

  final BilanTag tag;
  final bool selectionne;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    final c = Color(tag.couleur);
    return FilterChip(
      label: Text(
        tag.nom,
        style: TextStyle(
          color: selectionne ? AppColors.textPrimaryLight : Colors.grey.shade600,
          fontWeight: selectionne ? FontWeight.w600 : FontWeight.normal,
        ),
      ),
      selected: selectionne,
      showCheckmark: false,
      backgroundColor: Colors.grey.shade100,
      avatar: CircleAvatar(
          backgroundColor: selectionne ? c : Colors.grey.shade400, radius: 8),
      selectedColor: c.withValues(alpha: 0.2),
      side: BorderSide(color: selectionne ? c : Colors.grey.shade300),
      onSelected: onChanged,
    );
  }
}

/// Étiquette d'un tag de bilan (pastille de couleur + nom), pour la liste des
/// bilans.
class TagBilanPuce extends StatelessWidget {
  const TagBilanPuce({super.key, required this.tag});

  final BilanTag tag;

  @override
  Widget build(BuildContext context) {
    final c = Color(tag.couleur);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        color: c.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: c.withValues(alpha: 0.6)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          CircleAvatar(backgroundColor: c, radius: 4.5),
          const SizedBox(width: 5),
          Text(tag.nom, style: const TextStyle(fontSize: 11)),
        ],
      ),
    );
  }
}
