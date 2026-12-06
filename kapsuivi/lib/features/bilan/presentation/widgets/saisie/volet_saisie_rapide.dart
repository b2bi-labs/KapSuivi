import 'package:flutter/material.dart';
import '../../../../../core/theme/app_colors.dart';

/// Volet repliable de l'**aide à la saisie rapide** : un bouton par texte
/// prévu dans le modèle, affiché sous un champ texte tant qu'il a le focus. Un
/// clic appelle [onInserer] avec le texte du bouton.
///
/// Rien ici ne prend le focus (`canRequestFocus: false`) et le volet est dans
/// une [TextFieldTapRegion] : cliquer ou toucher un bouton ne fait donc pas
/// perdre le focus (ni le curseur) au champ, y compris sous Windows où un clic
/// hors du champ le défocalise.
class VoletSaisieRapide extends StatefulWidget {
  const VoletSaisieRapide({
    super.key,
    required this.textes,
    required this.onInserer,
  });

  final List<String> textes;
  final ValueChanged<String> onInserer;

  @override
  State<VoletSaisieRapide> createState() => _VoletSaisieRapideState();
}

class _VoletSaisieRapideState extends State<VoletSaisieRapide> {
  /// Replié : seul l'en-tête reste. État local, non enregistré, conservé tant
  /// que le champ garde le focus.
  bool _replie = false;

  @override
  void initState() {
    super.initState();
    // Le volet apparaît sous le champ : le rendre visible s'il tombe hors de la
    // zone défilante.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      Scrollable.ensureVisible(
        context,
        duration: const Duration(milliseconds: 150),
        alignmentPolicy: ScrollPositionAlignmentPolicy.keepVisibleAtEnd,
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return TextFieldTapRegion(
      child: Container(
        margin: const EdgeInsets.only(top: 4),
        decoration: BoxDecoration(
          color: AppColors.secondaryLight.withValues(alpha: 0.25),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            InkWell(
              canRequestFocus: false,
              borderRadius: BorderRadius.circular(8),
              onTap: () => setState(() => _replie = !_replie),
              child: Padding(
                padding:
                    const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                child: Row(
                  children: [
                    const Icon(Icons.bolt_outlined,
                        size: 16, color: AppColors.primaryDark),
                    const SizedBox(width: 4),
                    Expanded(
                      child: Text('Saisie rapide',
                          style: theme.textTheme.labelMedium
                              ?.copyWith(color: AppColors.primaryDark)),
                    ),
                    Tooltip(
                      message: _replie ? 'Déplier' : 'Replier',
                      child: Icon(
                          _replie ? Icons.expand_more : Icons.expand_less,
                          size: 20,
                          color: AppColors.primaryDark),
                    ),
                  ],
                ),
              ),
            ),
            if (!_replie)
              Padding(
                padding: const EdgeInsets.fromLTRB(8, 0, 8, 8),
                child: Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: [
                    for (final t in widget.textes)
                      _BoutonTexte(
                          texte: t, onPressed: () => widget.onInserer(t)),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// Bouton d'un texte à insérer : sans focus, texte sur deux lignes au plus.
class _BoutonTexte extends StatelessWidget {
  const _BoutonTexte({required this.texte, required this.onPressed});

  final String texte;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 320),
      child: Material(
        color: theme.colorScheme.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(8),
          side: const BorderSide(color: AppColors.primary),
        ),
        child: InkWell(
          canRequestFocus: false,
          customBorder: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(8)),
          onTap: onPressed,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            child: Text(
              texte,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.bodyMedium,
            ),
          ),
        ),
      ),
    );
  }
}
