import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../../../core/theme/app_colors.dart';
import '../../domain/fil_suivi.dart';
import '../suivi/photo_suivi.dart';
import 'carte_memo.dart';

/// Carte **Suivi** de l'onglet Mémo (spec `memo-suivi`, R7) : les notes et
/// photos du **dernier jour** où le fil contient au moins une note. Les
/// événements n'y figurent pas. Un clic ouvre l'onglet Suivi ([onOuvrir]).
///
/// Masquée par [OngletMemo] quand le fil n'a aucune note.
class CarteSuivi extends StatelessWidget {
  const CarteSuivi({super.key, required this.notes, required this.onOuvrir});

  /// Notes du dernier jour, dans l'ordre ([notesDuDernierJour]).
  final List<NoteFil> notes;
  final VoidCallback onOuvrir;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final jour = notes.isEmpty
        ? null
        : 'Notes du ${DateFormat('dd/MM/yyyy').format(notes.first.date)}';
    return CarteMemo(
      titre: 'SUIVI',
      icone: Icons.timeline_outlined,
      couleur: AppColors.primaryDark,
      onTap: onOuvrir,
      action: const Icon(Icons.chevron_right,
          size: 20, color: AppColors.primaryDark),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (jour != null)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Text(jour, style: styleDiscret(context)),
            ),
          for (var i = 0; i < notes.length; i++)
            Padding(
              padding: EdgeInsets.only(top: i == 0 ? 0 : 8),
              child: Column(
                key: ValueKey('suivi-${notes[i].uuid}'),
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (notes[i].texte != null)
                    Text(notes[i].texte!,
                        maxLines: 6,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.bodyMedium),
                  if (notes[i].photoId != null)
                    Padding(
                      padding: EdgeInsets.only(
                          top: notes[i].texte == null ? 0 : 6),
                      // Vignette seule : le clic ouvre l'onglet Suivi.
                      child: PhotoSuivi(
                        photoId: notes[i].photoId!,
                        largeur: 140,
                        hauteur: 100,
                        ouvrable: false,
                      ),
                    ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}
