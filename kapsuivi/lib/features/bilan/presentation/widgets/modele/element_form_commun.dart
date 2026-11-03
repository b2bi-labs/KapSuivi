import 'package:flutter/material.dart';
import '../../../data/models/template_definition.dart';

/// Résultat d'un formulaire d'élément de modèle : l'élément à enregistrer, ou
/// une demande de suppression.
class ElementFormResult {
  const ElementFormResult.enregistrer(ElementModele this.valeur)
      : supprimer = false;
  const ElementFormResult.supprimer()
      : valeur = null,
        supprimer = true;

  final ElementModele? valeur;
  final bool supprimer;
}

/// Ligne « libellé + description + interrupteur » compacte (switch réduit,
/// convention `design.md`).
class LigneInterrupteur extends StatelessWidget {
  const LigneInterrupteur({
    super.key,
    required this.titre,
    required this.valeur,
    required this.onChanged,
    this.description,
    this.icone,
  });

  final String titre;
  final String? description;
  final IconData? icone;
  final bool valeur;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    // Toute la ligne bascule l'interrupteur (pas seulement le switch).
    return InkWell(
      borderRadius: BorderRadius.circular(8),
      onTap: () => onChanged(!valeur),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 2),
        child: Row(
          children: [
            if (icone != null) ...[
              Icon(icone, size: 20, color: Colors.grey.shade700),
              const SizedBox(width: 12),
            ],
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(titre, style: theme.textTheme.titleSmall),
                  if (description != null)
                    Text(description!,
                        style: theme.textTheme.bodySmall
                            ?.copyWith(color: Colors.grey.shade600)),
                ],
              ),
            ),
            Transform.scale(
              scale: 0.8,
              child: Switch(
                value: valeur,
                materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                onChanged: onChanged,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Présentation des 4 attributs dans l'en-tête des éléments (boutons
/// bascule) : icône outline / pleine et infobulle explicative.
extension PresentationAttribut on Attribut {
  IconData get icone => switch (this) {
        Attribut.desactive => Icons.do_not_disturb_on_outlined,
        Attribut.invisiblePdf => Icons.print_disabled_outlined,
        Attribut.memo => Icons.push_pin_outlined,
        Attribut.suivi => Icons.insights_outlined,
      };

  IconData get iconeActive => switch (this) {
        Attribut.desactive => Icons.do_not_disturb_on,
        Attribut.invisiblePdf => Icons.print_disabled,
        Attribut.memo => Icons.push_pin,
        Attribut.suivi => Icons.insights,
      };

  /// Infobulle ; [bloc] : l'attribut s'applique aussi au contenu (R2.9).
  String aide({bool bloc = false}) {
    final contenu = bloc ? ', avec tout son contenu' : '';
    return switch (this) {
      Attribut.desactive =>
        'Désactivé par défaut : replié et grisé, absent du PDF$contenu',
      Attribut.invisiblePdf =>
        'Invisible dans le PDF : renseignable dans l\'app, exclu du PDF'
            '$contenu',
      Attribut.memo => 'Mémo : épinglé dans l\'onglet Mémo du traitement',
      Attribut.suivi => 'Suivi : valeur historisée d\'un bilan à l\'autre',
    };
  }
}

/// Largeur de la **gouttière d'attributs** à droite d'un élément de l'éditeur :
/// deux boutons/icônes en largeur (grille 2×2 pour les 4 attributs max).
const double kGouttiereAttributsLargeur = 76;

/// Rappel **discret et en lecture seule** des attributs **actifs** d'un
/// élément, affiché dans la **gouttière de droite** hors focus (au focus, les
/// boutons bascule prennent sa place). Petites icônes outline grisées en
/// **grille 2×2** + infobulle ; rien si aucun attribut n'est actif.
class AttributsActifsLigne extends StatelessWidget {
  const AttributsActifsLigne({
    super.key,
    required this.attributs,
    this.bloc = false,
  });

  /// Attributs **actifs** à rappeler (dans l'ordre de l'enum `Attribut`).
  final List<Attribut> attributs;

  /// L'élément est un conteneur (bloc / tableau) : adapte l'infobulle.
  final bool bloc;

  @override
  Widget build(BuildContext context) {
    if (attributs.isEmpty) return const SizedBox.shrink();
    return Wrap(
      spacing: 4,
      runSpacing: 4,
      alignment: WrapAlignment.center,
      children: [
        for (final a in attributs)
          Tooltip(
            message: a.aide(bloc: bloc),
            child: Padding(
              padding: const EdgeInsets.all(6),
              child: Icon(a.icone, size: 16, color: Colors.grey.shade500),
            ),
          ),
      ],
    );
  }
}

/// Boutons de bas de formulaire : Supprimer (avec confirmation) à gauche,
/// Enregistrer à droite.
class BoutonsFormulaire extends StatelessWidget {
  const BoutonsFormulaire({
    super.key,
    required this.onEnregistrer,
    required this.questionSuppression,
    this.detailSuppression,
    this.confirmer = true,
  });

  final VoidCallback onEnregistrer;

  /// Faux : suppression immédiate (ex. bloc vide).
  final bool confirmer;

  /// Titre de la confirmation de suppression (ex. « Supprimer ce champ ? »).
  final String questionSuppression;
  final String? detailSuppression;

  Future<void> _supprimer(BuildContext context) async {
    if (!confirmer) {
      Navigator.pop(context, const ElementFormResult.supprimer());
      return;
    }
    final ok = await showAdaptiveDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog.adaptive(
        title: Text(questionSuppression),
        content: detailSuppression == null ? null : Text(detailSuppression!),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: const Text('Annuler')),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            style: FilledButton.styleFrom(backgroundColor: Colors.red),
            child: const Text('Supprimer'),
          ),
        ],
      ),
    );
    if (ok == true && context.mounted) {
      Navigator.pop(context, const ElementFormResult.supprimer());
    }
  }

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        OutlinedButton.icon(
          onPressed: () => _supprimer(context),
          style: OutlinedButton.styleFrom(
            foregroundColor: Colors.red,
            side: const BorderSide(color: Colors.red),
          ),
          icon: const Icon(Icons.delete_outline),
          label: const Text('Supprimer'),
        ),
        const Spacer(),
        FilledButton.icon(
          onPressed: onEnregistrer,
          icon: const Icon(Icons.check),
          label: const Text('Enregistrer'),
        ),
      ],
    );
  }
}
