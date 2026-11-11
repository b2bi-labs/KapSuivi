// Conversions et calcul d'un score réalisé (tâche 7.5, design §10.10).
import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:kapsuivi/features/bilan/data/models/saisie_score.dart';
import 'package:kapsuivi/features/bilan/data/models/score_definition.dart';
import 'package:kapsuivi/features/bilan/data/models/valeur_champ.dart';

void main() {
  const def = ScoreDefinition(
    sousChamps: [
      SousChampScore(id: 'q1', libelle: 'Douleur', type: TypeSousChamp.mesure),
      SousChampScore(
        id: 'q2',
        libelle: 'Activités',
        type: TypeSousChamp.cases,
        options: [
          OptionValuee(libelle: 'A', valeur: 1),
          OptionValuee(libelle: 'B', valeur: 2),
        ],
      ),
      SousChampScore(
        id: 'q3',
        libelle: 'Sommeil',
        type: TypeSousChamp.radio,
        options: [
          OptionValuee(libelle: 'Bon', valeur: 0),
          OptionValuee(libelle: 'Mauvais', valeur: 3),
        ],
      ),
      SousChampScore(
        id: 'r1',
        libelle: 'Total',
        type: TypeSousChamp.resultat,
        formule: 'q1 + q2 + q3',
      ),
    ],
    interpretation: Interpretation(resultatId: 'r1', plages: [
      PlageInterpretation(min: 0, max: 5, texte: 'Léger', couleur: 0xFF4CAF50),
      PlageInterpretation(min: 5, max: 100, texte: 'Sévère'),
    ]),
  );

  test('aller-retour JSON : Set devient liste triée, puis Set', () {
    final saisie = <String, Object?>{
      'q1': 4.0,
      'q2': {1, 0},
      'q3': 1,
    };
    final json = saisieVersJson(def, saisie);
    expect(json['q2'], [0, 1]);
    // Doit être encodable en JSON (un Set ne l'est pas).
    final relu = saisieDepuisJson(
        def, jsonDecode(jsonEncode(json)) as Map<String, Object?>);
    expect(relu, {'q1': 4.0, 'q2': {0, 1}, 'q3': 1});
  });

  test('réponses vides ou invalides non écrites / ignorées', () {
    expect(
        saisieVersJson(def, {'q1': null, 'q2': <int>{}, 'q3': 'x', 'zz': 1}),
        isEmpty);
    expect(saisieDepuisJson(def, {'q1': 'abc', 'q2': 3, 'q3': [1], 'zz': 1}),
        isEmpty);
  });

  test('résultats et interprétation calculés puis stockés', () {
    final v = valeurScoreDepuisSaisie(def, {'q1': 2.0, 'q3': 1});
    expect(v.resultats['r1'], 5.0);
    expect(v.interpretation!.texte, 'Sévère');
    expect(v.interpretation!.modifiee, isFalse);

    final leger = valeurScoreDepuisSaisie(def, {'q1': 1.0}, precedent: v);
    expect(leger.resultats['r1'], 1.0);
    expect(leger.interpretation!.texte, 'Léger');
    expect(leger.interpretation!.couleur, 0xFF4CAF50);
  });

  test('interprétation modifiée conservée quand la saisie change', () {
    final base = valeurScoreDepuisSaisie(def, {'q1': 2.0});
    final modifiee = ValeurScore(
      saisie: base.saisie,
      resultats: base.resultats,
      interpretation: const InterpretationRealisee(
          texte: 'Mon avis', couleur: 0xFF4CAF50, modifiee: true),
      commentaire: 'à revoir',
    );
    final apres = valeurScoreDepuisSaisie(def, {'q1': 9.0}, precedent: modifiee);
    expect(apres.resultats['r1'], 9.0); // résultats recalculés
    expect(apres.interpretation!.texte, 'Mon avis'); // texte conservé
    expect(apres.commentaire, 'à revoir');

    // « Rétablir la proposition » repart de la saisie stockée.
    final proposition = propositionInterpretation(def, apres)!;
    expect(proposition.texte, 'Sévère');
    expect(proposition.modifiee, isFalse);
  });

  test('sans réponse : ni résultats ni proposition, commentaire conservé', () {
    final v = valeurScoreDepuisSaisie(def, {'q1': 2.0});
    final vide = valeurScoreDepuisSaisie(def, const {},
        precedent: ValeurScore(
            saisie: v.saisie,
            resultats: v.resultats,
            interpretation: v.interpretation,
            commentaire: 'note'));
    expect(vide.saisie, isEmpty);
    expect(vide.resultats, isEmpty);
    expect(vide.interpretation, isNull);
    expect(vide.commentaire, 'note');
    expect(vide.estVide, isFalse);
    expect(valeurScoreDepuisSaisie(def, const {}).estVide, isTrue);
  });
}
