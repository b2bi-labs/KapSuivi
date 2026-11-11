import 'package:flutter/material.dart';
import '../../../data/models/template_definition.dart';
import '../../../data/models/valeur_champ.dart';
import '../modele/champ_echelle.dart';
import 'champ_texte_saisie.dart';
import 'controleur_bilan.dart';

/// Saisie d'une **échelle** : curseur interactif ([ChampEchelle]) dont la croix
/// efface la valeur, puis une précision facultative (R3.24b). Écriture
/// `discret` pour le curseur, `frappe` pour la précision.
class EchelleSaisie extends StatelessWidget {
  const EchelleSaisie({
    super.key,
    required this.controleur,
    required this.champ,
  });

  final ControleurBilan controleur;
  final ChampModele champ;

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<ValeurChamp?>(
      valueListenable: controleur.valeur(champ.uuid),
      builder: (context, valeur, _) {
        final nombre = valeur is ValeurNombre ? valeur : null;
        final precision = nombre?.precision ?? '';
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            ChampEchelle(
              min: champ.echelleMin,
              max: champ.echelleMax,
              pas: champ.echellePas,
              plages: champ.echellePlages,
              unite: champ.unite,
              valeur: nombre?.valeur,
              onChanged: (v) => controleur.ecrire(
                  champ.uuid, ValeurNombre(v, precision: precision)),
            ),
            if (champ.precision)
              Padding(
                padding: const EdgeInsets.only(top: 4),
                child: ZoneTexteLiee(
                  valeur: precision,
                  decoration: const InputDecoration(
                      labelText: 'Précision', isDense: true),
                  onChanged: (t) => controleur.ecrire(
                      champ.uuid, ValeurNombre(nombre?.valeur, precision: t),
                      urgence: UrgenceEcriture.frappe),
                ),
              ),
          ],
        );
      },
    );
  }
}
