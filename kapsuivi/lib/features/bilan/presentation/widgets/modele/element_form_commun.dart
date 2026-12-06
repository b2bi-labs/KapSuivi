import 'package:flutter/material.dart';
import '../../../data/models/template_definition.dart';

/// Résultat d'un formulaire d'élément de modèle : l'élément à enregistrer, une
/// demande de suppression, ou l'élément à enregistrer puis la **sélection de
/// la cible d'un lien** directement dans l'éditeur (texte fixe).
class ElementFormResult {
  const ElementFormResult.enregistrer(ElementModele this.valeur)
      : supprimer = false,
        choisirCible = false;
  const ElementFormResult.supprimer()
      : valeur = null,
        supprimer = true,
        choisirCible = false;
  const ElementFormResult.choisirCible(ElementModele this.valeur)
      : supprimer = false,
        choisirCible = true;

  final ElementModele? valeur;
  final bool supprimer;

  /// Après enregistrement de [valeur], l'éditeur passe en mode « cliquer sur
  /// l'élément à lier ».
  final bool choisirCible;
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

/// « Texte court - EVA » : type puis libellé de la cible d'un lien de texte
/// (« Lié au champ … »).
String descriptionCibleLien(String type, String libelle) =>
    '$type - ${libelle.trim().isEmpty ? 'sans libellé' : libelle.trim()}';

/// Infobulle du symbole « lien » d'un texte lié.
const String aideTexteLie =
    'Texte lié à un champ : il suit sa désactivation, sa non-impression ou '
    'son absence d\'export (vide)';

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

/// Rappel discret des attributs **activés** d'un élément : petites icônes
/// pleines grises, placées à la fin de son libellé. Simple indicateur, sans
/// bouton (la bascule se fait dans l'en-tête d'actions).
class IndicateursAttributs extends StatelessWidget {
  const IndicateursAttributs({
    super.key,
    required this.attributs,
    this.bloc = false,
  });

  final List<Attribut> attributs;
  final bool bloc;

  /// Indicateurs de [e], ou null si aucun attribut n'est activé. Un texte lié
  /// à un champ affiche le symbole « lien » à la place de ses attributs.
  static Widget? de(ElementModele e) {
    if (e is TexteModele && e.lieA != null) return const IndicateurLien();
    return depuis(e.attributsActifs,
        bloc: e is BlocModele || e is TableauModele || e is ColonnesModele);
  }

  /// Indicateurs des [attributs] donnés, ou null s'il n'y en a aucun
  /// (réalisation d'un bilan, où les attributs viennent de l'agencement et de
  /// la lignée).
  static Widget? depuis(Iterable<Attribut> attributs, {bool bloc = false}) {
    final liste = attributs.toList();
    if (liste.isEmpty) return null;
    return IndicateursAttributs(attributs: liste, bloc: bloc);
  }

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (final a in attributs)
          Padding(
            padding: const EdgeInsets.only(right: 4),
            child: Icon(a.iconeActive,
                size: 15,
                color: Colors.grey.shade500,
                semanticLabel: a.aide(bloc: bloc)),
          ),
      ],
    );
  }
}

/// Symbole « lien » d'un texte lié à un champ (rappel discret, sans bouton) :
/// même taille et même gris que [IndicateursAttributs].
class IndicateurLien extends StatelessWidget {
  const IndicateurLien({super.key, this.infobulle = aideTexteLie});

  final String infobulle;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(right: 4),
      child: Tooltip(
        message: infobulle,
        child: Icon(Icons.link,
            size: 15, color: Colors.grey.shade500, semanticLabel: infobulle),
      ),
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
