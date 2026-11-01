import 'package:flutter/material.dart';
import '../../../../../core/theme/app_colors.dart';

/// Sélecteur de couleur optionnelle dans la palette partagée
/// ([AppColors.palette]). `null` = aucune couleur.
class CouleurPicker extends StatelessWidget {
  const CouleurPicker({
    super.key,
    required this.couleur,
    required this.onChanged,
  });

  final int? couleur;
  final ValueChanged<int?> onChanged;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('Couleur (optionnelle)',
            style: TextStyle(fontWeight: FontWeight.w600)),
        const SizedBox(height: 8),
        Wrap(
          spacing: 10,
          runSpacing: 10,
          children: [
            _Choix(
                couleur: null,
                selected: couleur == null,
                onTap: () => onChanged(null)),
            for (final c in AppColors.palette)
              _Choix(
                  couleur: c,
                  selected: couleur == c,
                  onTap: () => onChanged(c)),
          ],
        ),
      ],
    );
  }
}

/// Pastille de couleur sélectionnable ; [couleur] null = « aucune couleur ».
class _Choix extends StatelessWidget {
  const _Choix({
    required this.couleur,
    required this.selected,
    required this.onTap,
  });

  final int? couleur;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final onSurface = Theme.of(context).colorScheme.onSurface;
    final pastille = InkWell(
      customBorder: const CircleBorder(),
      onTap: onTap,
      child: Container(
        width: 36,
        height: 36,
        decoration: BoxDecoration(
          color: couleur != null ? Color(couleur!) : Colors.transparent,
          shape: BoxShape.circle,
          border: Border.all(
            color: selected ? onSurface : Colors.grey.shade400,
            width: selected ? 3 : 1,
          ),
        ),
        child: couleur == null
            ? Icon(Icons.block, size: 18, color: Colors.grey.shade500)
            : selected
                ? const Icon(Icons.check, color: Colors.white, size: 20)
                : null,
      ),
    );
    return couleur == null
        ? Tooltip(message: 'Aucune couleur', child: pastille)
        : pastille;
  }
}

/// Pastille de couleur d'affichage (liste de plages / règles).
class PastilleCouleur extends StatelessWidget {
  const PastilleCouleur({super.key, required this.couleur});
  final int? couleur;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 24,
      height: 24,
      decoration: BoxDecoration(
        color: couleur != null ? Color(couleur!) : Colors.transparent,
        shape: BoxShape.circle,
        border: Border.all(color: Colors.grey.shade400),
      ),
      child: couleur == null
          ? Icon(Icons.block, size: 14, color: Colors.grey.shade400)
          : null,
    );
  }
}
