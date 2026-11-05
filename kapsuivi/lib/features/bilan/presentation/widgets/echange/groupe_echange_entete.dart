import 'package:flutter/material.dart';
import '../../../../../core/theme/app_colors.dart';

/// En-tête d'un groupe (Modèles / Scores / Body Charts) des assistants
/// d'export et d'import (#6b) : chevron de **repli** + titre à gauche, bouton
/// **Tout sélectionner / désélectionner** à droite.
///
/// Le bouton est désactivé ([onToutCocher] null) quand aucun élément n'est
/// librement (dé)cochable — ce qui garantit qu'il ne force jamais l'import
/// d'un élément identique ni ne décoche une dépendance verrouillée (R1.19,
/// R1.21) : l'appelant ne lui passe que les uuids réellement modifiables.
class GroupeEchangeEnTete extends StatelessWidget {
  const GroupeEchangeEnTete({
    super.key,
    required this.titre,
    required this.icone,
    required this.replie,
    required this.onBasculerRepli,
    required this.tousCoches,
    required this.onToutCocher,
  });

  final String titre;
  final IconData icone;
  final bool replie;
  final VoidCallback onBasculerRepli;

  /// Vrai si tous les éléments (dé)cochables du groupe sont cochés.
  final bool tousCoches;

  /// Coche (true) / décoche (false) tous les éléments modifiables du groupe.
  /// Null = aucun élément modifiable → bouton désactivé.
  final ValueChanged<bool>? onToutCocher;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onBasculerRepli,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(8, 10, 4, 4),
        child: Row(
          children: [
            Icon(replie ? Icons.chevron_right : Icons.expand_more,
                size: 20, color: AppColors.primary),
            const SizedBox(width: 2),
            Icon(icone, size: 18, color: AppColors.primary),
            const SizedBox(width: 8),
            Expanded(
              child: Text(titre,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                      fontWeight: FontWeight.w700, color: AppColors.primary)),
            ),
            TextButton(
              // Ne déclenche pas le repli (bouton distinct du reste de la ligne).
              onPressed: onToutCocher == null
                  ? null
                  : () => onToutCocher!(!tousCoches),
              style: TextButton.styleFrom(
                visualDensity: VisualDensity.compact,
                padding: const EdgeInsets.symmetric(horizontal: 8),
                foregroundColor: AppColors.primary,
              ),
              child: Text(tousCoches ? 'Tout désélectionner' : 'Tout sélectionner'),
            ),
          ],
        ),
      ),
    );
  }
}
