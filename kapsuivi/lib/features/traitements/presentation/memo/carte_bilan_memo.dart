import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../bilan/data/models/resume_valeur.dart';
import '../../data/repositories/memo_repository.dart';
import 'carte_memo.dart';

/// Carte **Bilan mémo** (spec `memo-suivi`, R6) : pour chaque lignée de champ
/// marquée mémo, sa **dernière valeur** (bilan ou prise hors bilan), avec la
/// date et l'origine de cette valeur. Lecture seule, sans action au clic.
///
/// Dans [OngletMemo], cette carte occupe **deux colonnes** (deux fois plus
/// large que les autres) et chaque valeur est affichée **en entier**, sans
/// troncature.
///
/// Masquée par [OngletMemo] quand aucune lignée n'a de valeur.
class CarteBilanMemo extends StatelessWidget {
  const CarteBilanMemo({super.key, required this.lignes});

  final List<LigneBilanMemo> lignes;

  @override
  Widget build(BuildContext context) {
    final fmt = DateFormat('dd/MM/yyyy');
    final theme = Theme.of(context);
    return CarteMemo(
      titre: 'BILAN MÉMO',
      icone: Icons.assignment_outlined,
      couleur: AppColors.secondaryDark,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (var i = 0; i < lignes.length; i++)
            Padding(
              padding: EdgeInsets.only(top: i == 0 ? 0 : 10),
              child: Column(
                key: ValueKey('bilan-memo-${lignes[i].definition.ligneeUuid}'),
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    lignes[i].definition.libelle.isEmpty
                        ? lignes[i].definition.type.libelle
                        : lignes[i].definition.libelle,
                    style: theme.textTheme.titleSmall,
                  ),
                  Text(
                    resumeValeur(lignes[i].definition, lignes[i].valeur),
                    style: theme.textTheme.bodyMedium,
                  ),
                  const SizedBox(height: 2),
                  Row(
                    children: [
                      Icon(
                        lignes[i].depuisBilan
                            ? Icons.assignment_outlined
                            : Icons.timeline_outlined,
                        size: 14,
                        color: Colors.grey.shade500,
                      ),
                      const SizedBox(width: 4),
                      Flexible(
                        child: Text(
                          lignes[i].depuisBilan
                              ? 'Bilan du ${fmt.format(lignes[i].date)}'
                              : 'Suivi du ${fmt.format(lignes[i].date)}',
                          style: styleDiscret(context),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}
