import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors.dart';

/// Panneau des **courbes** de l'onglet Suivi (spec `suivi`, R6). Dans cette
/// passe, seule la **structure** existe : zone, titre, fermeture, et le champ
/// sur lequel il est positionné. Le contenu (tableau, courbe) est livré après
/// l'historique des indicateurs (`bilan` R9).
class PanneauCourbes extends StatelessWidget {
  const PanneauCourbes({
    super.key,
    required this.libelleChamp,
    required this.onFermer,
  });

  /// Libellé du champ sur lequel le panneau est positionné ; null si aucun.
  final String? libelleChamp;

  /// Ferme le panneau. En paysage, il reste affiché : sans effet visible.
  final VoidCallback? onFermer;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final sombre = theme.brightness == Brightness.dark;
    return Material(
      color: sombre ? AppColors.cardDark : AppColors.cardLight,
      elevation: 0,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            color: AppColors.primaryDark,
            padding: const EdgeInsets.fromLTRB(16, 4, 4, 4),
            child: Row(
              children: [
                const Icon(Icons.insights_outlined,
                    size: 20, color: Colors.white),
                const SizedBox(width: 8),
                const Expanded(
                  child: Text('Courbes',
                      style: TextStyle(
                          color: Colors.white, fontWeight: FontWeight.w600)),
                ),
                if (onFermer != null)
                  IconButton(
                    tooltip: 'Fermer les courbes',
                    icon: const Icon(Icons.close, color: Colors.white),
                    onPressed: onFermer,
                  ),
              ],
            ),
          ),
          Expanded(
            child: Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.show_chart,
                        size: 56, color: Colors.grey.shade300),
                    const SizedBox(height: 12),
                    if (libelleChamp != null && libelleChamp!.isNotEmpty) ...[
                      Text(libelleChamp!,
                          textAlign: TextAlign.center,
                          style: theme.textTheme.titleMedium
                              ?.copyWith(color: AppColors.primary)),
                      const SizedBox(height: 8),
                    ],
                    Text(
                      'Courbes disponibles après l\'historique des indicateurs',
                      textAlign: TextAlign.center,
                      style:
                          TextStyle(color: Colors.grey.shade500, fontSize: 14),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
