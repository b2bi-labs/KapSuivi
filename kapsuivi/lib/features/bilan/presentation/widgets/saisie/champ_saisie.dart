import 'package:flutter/material.dart';
import '../../../data/models/definition_champ.dart';
import '../../../data/models/template_definition.dart';
import '../modele/element_card.dart' show iconeChamp;
import 'champ_body_chart_saisie.dart';
import 'champ_choix_saisie.dart';
import 'champ_echelle_saisie.dart';
import 'champ_photo_saisie.dart';
import 'champ_score_saisie.dart';
import 'champ_texte_saisie.dart';
import 'controleur_bilan.dart';

/// Saisie d'un champ selon son type (design §10.9) : aiguillage vers une
/// famille de widgets par fichier. Le **libellé** n'est pas dessiné ici (il est
/// dans [EnteteElement]), sauf pour un choix **compact**, dont le libellé fait
/// partie du bouton segmenté.
///
/// Photo, vidéo, score et body chart arrivent aux étapes 7.4 à 7.6 : une zone
/// d'attente les remplace d'ici là.
class ChampSaisie extends StatelessWidget {
  const ChampSaisie({
    super.key,
    required this.controleur,
    required this.definition,
    this.enCase = false,
    this.suffixeLibelle,
  });

  final ControleurBilan controleur;
  final DefinitionChamp definition;

  /// Champ en case de tableau : sans libellé (R2.37).
  final bool enCase;

  /// Fin du libellé d'un champ compact (attributs).
  final Widget? suffixeLibelle;

  /// Vrai si le libellé est porté par le champ lui-même (choix compact).
  static bool portesLibelle(DefinitionChamp d) => d.champ.compact;

  @override
  Widget build(BuildContext context) {
    final champ = definition.champ;
    return switch (champ.type) {
      TypeChamp.texteCourt || TypeChamp.texteLong =>
        TexteSaisie(controleur: controleur, champ: champ),
      TypeChamp.mesure => MesureSaisie(controleur: controleur, champ: champ),
      TypeChamp.choixUnique ||
      TypeChamp.choixMultiple ||
      TypeChamp.listeDeroulante =>
        ChoixSaisie(
          controleur: controleur,
          champ: champ,
          masquerLibelle: enCase,
          suffixeLibelle: suffixeLibelle,
        ),
      TypeChamp.echelle => EchelleSaisie(controleur: controleur, champ: champ),
      TypeChamp.photo => PhotoSaisie(controleur: controleur, champ: champ),
      TypeChamp.bodyChart =>
          BodyChartSaisie(controleur: controleur, champ: champ),
      TypeChamp.score =>
          ScoreSaisie(controleur: controleur, definition: definition),
      TypeChamp.video => _ZoneAttente(type: champ.type),
    };
  }
}

/// Zone d'attente des types dont la saisie n'est pas encore branchée.
class _ZoneAttente extends StatelessWidget {
  const _ZoneAttente({required this.type});

  final TypeChamp type;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 56,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey.shade400),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(iconeChamp(type), color: Colors.grey.shade600),
          const SizedBox(width: 8),
          Flexible(
            child: Text('Saisie « ${type.libelle} » bientôt disponible',
                style: TextStyle(color: Colors.grey.shade600)),
          ),
        ],
      ),
    );
  }
}
