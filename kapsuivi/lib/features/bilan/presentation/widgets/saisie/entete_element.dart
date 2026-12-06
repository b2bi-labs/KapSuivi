import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import '../../../data/models/agencement_bilan.dart';
import '../../../data/models/definition_champ.dart';
import '../../../data/models/template_definition.dart' show Attribut;
import '../modele/element_card.dart' show BoutonBasculeAttribut;
import '../modele/element_form_commun.dart';
import 'controleur_bilan.dart';

/// Hauteur réservée à la ligne d'attributs (taille d'un bouton) : le passage
/// du repos au survol ne décale jamais le contenu (design §10.8).
const double hauteurEnteteElement = BoutonBasculeAttribut.taille;

/// Attributs qu'un élément de l'agencement peut porter (R6.1, R2.43). Un champ
/// en case n'en a aucun : seuls ceux du tableau comptent (R2.37).
List<Attribut> attributsApplicables(ElementBilan e, DefinitionChamp? d) =>
    switch (e) {
      ChampBilan() => [
          Attribut.desactive,
          Attribut.invisiblePdf,
          if (d != null) Attribut.memo,
          if (d != null && d.type.suiviApplicable) Attribut.suivi,
        ],
      // Lié à un champ : plus d'attribut à gérer sur le texte.
      TexteBilan t => t.lieA != null ? const [] : const [Attribut.invisiblePdf],
      BlocBilan() => const [Attribut.desactive, Attribut.invisiblePdf],
      TableauBilan() => const [
          Attribut.desactive,
          Attribut.invisiblePdf,
          Attribut.memo,
        ],
      // Mise en page : des attributs seulement si le bloc a un titre (R2.43).
      ColonnesBilan c => c.avecTitre
          ? const [Attribut.desactive, Attribut.invisiblePdf]
          : const [],
    };

/// Infobulle d'un attribut à la réalisation : `memo` et `suivi` s'appliquent à
/// toute la lignée, donc à tous les bilans du traitement (design §10.5).
String _infobulle(Attribut a, {required bool bloc}) => switch (a) {
      Attribut.memo => 'Mémo : épinglé dans l\'onglet Mémo du traitement '
          '(tous les bilans de ce traitement)',
      Attribut.suivi => 'Suivi : valeur historisée d\'un bilan à l\'autre '
          '(tous les bilans de ce traitement)',
      _ => a.aide(bloc: bloc),
    };

/// « Type - libellé » de la cible d'un texte lié, ou null si introuvable.
String? _descriptionCible(ControleurBilan c, String elementUuid) {
  return switch (c.agencement.element(elementUuid)) {
    ChampBilan e => switch (c.definition(e.ligneeUuid)) {
        final d? => descriptionCibleLien(d.type.libelle, d.libelle),
        null => null,
      },
    BlocBilan b => descriptionCibleLien('Bloc titré', b.titre),
    TableauBilan t => descriptionCibleLien('Tableau', t.titre),
    _ => null,
  };
}

/// Attributs d'un élément à la réalisation (R7.14–R7.18).
///
/// - **Repos** : petites icônes grises des attributs **actifs**.
/// - **Survol (souris) ou sélection (tactile, clavier)** : **boutons** bascule
///   de tous les attributs applicables.
/// - **Désactivé** : seul l'attribut « désactivé » reste proposé (icône au
///   repos, bouton au survol ou à la sélection) ; les autres sont masqués mais
///   conservés.
class BarreAttributs extends StatelessWidget {
  const BarreAttributs({
    super.key,
    required this.controleur,
    required this.element,
    required this.survol,
  });

  final ControleurBilan controleur;
  final ElementBilan element;

  /// Vrai quand la souris est sur l'élément.
  final ValueListenable<bool> survol;

  @override
  Widget build(BuildContext context) {
    final c = controleur;
    final e = element;
    final bloc = e is BlocBilan || e is TableauBilan || e is ColonnesBilan;
    final definition = e is ChampBilan ? c.definition(e.ligneeUuid) : null;
    // Texte lié à un champ : le symbole « lien » remplace les attributs.
    if (e is TexteBilan && e.lieA != null) {
      final cible = _descriptionCible(c, e.lieA!);
      return SizedBox(
        height: hauteurEnteteElement,
        child: Center(
          child: IndicateurLien(
            infobulle: cible == null
                ? aideTexteLie
                : 'Lié au champ $cible : $aideTexteLie',
          ),
        ),
      );
    }
    final attributs = e.desactive
        ? const [Attribut.desactive]
        : attributsApplicables(e, definition);
    if (attributs.isEmpty) return const SizedBox(height: hauteurEnteteElement);

    return ValueListenableBuilder<String?>(
      valueListenable: c.selection,
      builder: (context, selection, _) => ValueListenableBuilder<bool>(
        valueListenable: survol,
        builder: (context, survole, _) {
          final boutons = survole || selection == e.uuid;
          return SizedBox(
            height: hauteurEnteteElement,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: boutons
                  ? [
                      for (final a in attributs)
                        BoutonBasculeAttribut(
                          key: ValueKey('attribut-${a.name}-${e.uuid}'),
                          attribut: a,
                          actif: c.attribut(e, a),
                          bloc: bloc,
                          infobulle: _infobulle(a, bloc: bloc),
                          onChanged: (v) => c.basculerAttribut(e, a, v),
                        ),
                    ]
                  : [
                      ?IndicateursAttributs.depuis(
                        attributs.where((a) => c.attribut(e, a)),
                        bloc: bloc,
                      ),
                    ],
            ),
          );
        },
      ),
    );
  }
}

/// Ligne de libellé d'un champ **hors case** : libellé (`titleSmall`) puis
/// [BarreAttributs]. Hauteur réservée à 36 px (design §10.8).
class EnteteElement extends StatelessWidget {
  const EnteteElement({
    super.key,
    required this.controleur,
    required this.element,
    required this.survol,
    required this.libelle,
  });

  final ControleurBilan controleur;
  final ElementBilan element;
  final ValueListenable<bool> survol;
  final String libelle;

  @override
  Widget build(BuildContext context) {
    return ConstrainedBox(
      constraints: const BoxConstraints(minHeight: hauteurEnteteElement),
      child: Row(
        children: [
          Flexible(
            // Désactivé : libellé grisé, le bouton de réactivation reste net.
            child: Opacity(
              opacity: element.desactive ? 0.45 : 1,
              child: Text(libelle,
                  style: Theme.of(context).textTheme.titleSmall),
            ),
          ),
          const SizedBox(width: 6),
          BarreAttributs(
              controleur: controleur, element: element, survol: survol),
        ],
      ),
    );
  }
}
