import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/app_snackbar.dart';
import '../../domain/fil_suivi.dart';
import 'photo_suivi.dart';

/// Largeur maximale d'une bulle (px) : lisible sur grand écran.
const double largeurMaxBulle = 520;

/// Heure d'un message. La **date** n'est pas dans la bulle : elle est portée par
/// le séparateur de jour du fil ([SeparateurJour]).
final DateFormat _formatHeure = DateFormat('HH:mm');

/// Séparateur de jour du fil : un trait, le jour en clair puis sa date
/// (« Hier (05/12/2026) »), voir [libelleJour].
class SeparateurJour extends StatelessWidget {
  const SeparateurJour({super.key, required this.date, required this.maintenant});

  final DateTime date;

  /// Date du jour, pour les formules « Aujourd'hui », « Hier »…
  final DateTime maintenant;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          const Expanded(child: Divider(height: 1)),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: Text(
              libelleJour(date, maintenant),
              style: theme.textTheme.labelMedium
                  ?.copyWith(color: Colors.grey.shade600),
            ),
          ),
          const Expanded(child: Divider(height: 1)),
        ],
      ),
    );
  }
}

/// Message **envoyé** (spec `suivi`, R2.2) : note du kiné, alignée à droite.
/// Un **appui long** (tactile) ou un **clic droit** (souris) ouvre le menu
/// contextuel : Modifier, Copier le texte, Supprimer (R4.6).
class BulleNote extends StatelessWidget {
  const BulleNote({
    super.key,
    required this.note,
    required this.onModifier,
    required this.onSupprimer,
  });

  final NoteFil note;
  final VoidCallback onModifier;
  final VoidCallback onSupprimer;

  Future<void> _ouvrirMenu(BuildContext context, Offset position) async {
    final messenger = ScaffoldMessenger.of(context);
    final superposition =
        Overlay.of(context).context.findRenderObject()! as RenderBox;
    final choix = await showMenu<String>(
      context: context,
      position: RelativeRect.fromRect(
          position & Size.zero, Offset.zero & superposition.size),
      items: [
        const PopupMenuItem(
          value: 'modifier',
          child: ListTile(
            leading: Icon(Icons.edit_outlined),
            title: Text('Modifier'),
          ),
        ),
        if (note.texte != null)
          const PopupMenuItem(
            value: 'copier',
            child: ListTile(
              leading: Icon(Icons.copy_outlined),
              title: Text('Copier le texte'),
            ),
          ),
        const PopupMenuItem(
          value: 'supprimer',
          child: ListTile(
            leading: Icon(Icons.delete_outline, color: Colors.red),
            title: Text('Supprimer', style: TextStyle(color: Colors.red)),
          ),
        ),
      ],
    );
    switch (choix) {
      case 'modifier':
        onModifier();
      case 'copier':
        await Clipboard.setData(ClipboardData(text: note.texte!));
        showAppSnackBar(messenger, 'Texte copié',
            type: TypeMessage.info, duration: const Duration(seconds: 2));
      case 'supprimer':
        onSupprimer();
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final sombre = theme.brightness == Brightness.dark;
    return Align(
      alignment: Alignment.centerRight,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: largeurMaxBulle),
        child: GestureDetector(
          // Tactile : appui long. Souris : clic droit.
          onLongPressStart: (d) => _ouvrirMenu(context, d.globalPosition),
          onSecondaryTapDown: (d) => _ouvrirMenu(context, d.globalPosition),
          child: Container(
            padding: const EdgeInsets.fromLTRB(12, 8, 12, 6),
            decoration: BoxDecoration(
              color:
                  AppColors.secondary.withValues(alpha: sombre ? 0.25 : 0.5),
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(16),
                topRight: Radius.circular(16),
                bottomLeft: Radius.circular(16),
                bottomRight: Radius.circular(4),
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              mainAxisSize: MainAxisSize.min,
              children: [
                if (note.photoId != null)
                  Padding(
                    padding:
                        EdgeInsets.only(bottom: note.texte == null ? 0 : 6),
                    child: PhotoSuivi(photoId: note.photoId!),
                  ),
                // Texte non sélectionnable : l'appui long ouvre le menu (qui
                // propose « Copier le texte »).
                if (note.texte != null)
                  Align(
                    alignment: Alignment.centerLeft,
                    child: Text(note.texte!, style: theme.textTheme.bodyMedium),
                  ),
                const SizedBox(height: 2),
                Text(_formatHeure.format(note.date),
                    style: theme.textTheme.labelSmall
                        ?.copyWith(color: Colors.grey.shade600)),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Message **reçu** (spec `suivi`, R2.3) : événement généré par le système,
/// aligné à gauche, ni modifiable ni supprimable (R3.3), donc sans menu. Un
/// clic ouvre l'élément source (R3.4) : le bilan, ou les courbes du champ.
class BulleEvenement extends StatelessWidget {
  const BulleEvenement({super.key, required this.evenement, required this.onTap});

  final Evenement evenement;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final sombre = theme.brightness == Brightness.dark;
    final (IconData icone, String titre, String detail) = switch (evenement) {
      EvenementBilan(titre: final bilan) => (
          Icons.assignment_outlined,
          'Bilan créé',
          bilan,
        ),
      EvenementMesure(:final libelle, :final resume) => (
          Icons.insights_outlined,
          'Mesure suivie',
          libelle.isEmpty ? resume : '$libelle : $resume',
        ),
    };
    return Align(
      alignment: Alignment.centerLeft,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: largeurMaxBulle),
        child: Material(
          color: sombre
              ? Colors.white.withValues(alpha: 0.08)
              : Colors.grey.shade200,
          shape: const RoundedRectangleBorder(
            borderRadius: BorderRadius.only(
              topLeft: Radius.circular(16),
              topRight: Radius.circular(16),
              bottomRight: Radius.circular(16),
              bottomLeft: Radius.circular(4),
            ),
          ),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: onTap,
            mouseCursor: SystemMouseCursors.click,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(12, 8, 12, 6),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(icone, size: 16, color: AppColors.primary),
                      const SizedBox(width: 6),
                      Text(titre,
                          style: theme.textTheme.labelMedium
                              ?.copyWith(color: AppColors.primary)),
                    ],
                  ),
                  const SizedBox(height: 2),
                  Text(detail,
                      style: theme.textTheme.bodyMedium
                          ?.copyWith(fontWeight: FontWeight.w600)),
                  const SizedBox(height: 2),
                  Text(_formatHeure.format(evenement.date),
                      style: theme.textTheme.labelSmall
                          ?.copyWith(color: Colors.grey.shade600)),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
