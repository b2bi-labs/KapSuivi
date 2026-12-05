import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../bilan/presentation/widgets/tags/tags_bilan.dart';
import '../../data/repositories/documents_repository.dart';

/// Une ligne de la liste des documents : titre, patient et traitement, date,
/// statut (couleur **et** texte) et tags du bilan. Toute la carte est
/// cliquable ([onTap] ouvre le bilan).
class CarteDocument extends StatelessWidget {
  const CarteDocument({super.key, required this.ligne, required this.onTap});

  final LigneDocument ligne;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final couleur = Color(ligne.statut.couleur);
    final date = DateFormat('dd/MM/yyyy').format(ligne.date);

    return Semantics(
      button: true,
      excludeSemantics: true,
      label: '${ligne.type.libelle} ${ligne.titre}, ${ligne.patientAffichage}, '
          '${ligne.statut.libelle}, $date',
      onTap: onTap,
      child: AppCard(
        onTap: onTap,
        child: ListTile(
          // Laisse l'InkWell d'AppCard imposer le curseur « main ».
          mouseCursor: MouseCursor.defer,
          leading: const CircleAvatar(
            backgroundColor: AppColors.secondary,
            foregroundColor: AppColors.primaryDark,
            child: Icon(Icons.assignment_outlined),
          ),
          title: Text(ligne.titre,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontWeight: FontWeight.w600)),
          subtitle: Padding(
            padding: const EdgeInsets.only(top: 4),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text.rich(
                  TextSpan(children: [
                    TextSpan(
                        text: ligne.patientAffichage,
                        style: const TextStyle(fontWeight: FontWeight.w600)),
                    TextSpan(text: ' · ${ligne.traitementTitre}'),
                    if (!ligne.traitementActif)
                      const TextSpan(text: ' (clôturé)'),
                  ]),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.bodySmall,
                ),
                const SizedBox(height: 4),
                Wrap(
                  spacing: 12,
                  runSpacing: 4,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    Text(date),
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        CircleAvatar(backgroundColor: couleur, radius: 5),
                        const SizedBox(width: 6),
                        Text(ligne.statut.libelle),
                      ],
                    ),
                    for (final tag in ligne.tags) TagBilanPuce(tag: tag),
                  ],
                ),
              ],
            ),
          ),
          trailing: const Icon(Icons.chevron_right),
        ),
      ),
    );
  }
}
