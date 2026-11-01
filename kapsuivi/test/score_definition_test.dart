import 'package:flutter_test/flutter_test.dart';
import 'package:kapsuivi/core/common/formula/formula.dart';
import 'package:kapsuivi/features/bilan/data/models/score_definition.dart';

void main() {
  const mesure = SousChampScore(
      id: 'q1', libelle: 'Douleur', type: TypeSousChamp.mesure, unite: 'mm');
  const cases = SousChampScore(
    id: 'q2',
    libelle: 'Activités',
    type: TypeSousChamp.cases,
    options: [
      OptionValuee(libelle: 'A', valeur: 2),
      OptionValuee(libelle: 'B', valeur: 3),
      OptionValuee(libelle: 'C', valeur: 5),
    ],
  );
  const radio = SousChampScore(
    id: 'q3',
    libelle: 'Sommeil',
    type: TypeSousChamp.radio,
    options: [
      OptionValuee(libelle: 'Bon', valeur: 0),
      OptionValuee(libelle: 'Mauvais', valeur: 2.5),
    ],
  );
  const texte =
      SousChampScore(id: '', libelle: 'Consigne', type: TypeSousChamp.texte);
  const r1 = SousChampScore(
    id: 'r1',
    libelle: 'Sous-total',
    type: TypeSousChamp.resultat,
    formule: 'q1 / 10 + q2',
    decimales: 1,
    unite: 'pts',
  );
  // r2 dépend de r1 et est placé avant lui : l'ordre n'importe pas.
  const r2 = SousChampScore(
    id: 'r2',
    libelle: 'Total',
    type: TypeSousChamp.resultat,
    formule: 'r1 + q3',
  );

  const plages = [
    PlageInterpretation(min: 5, max: 10, texte: 'Sévère'),
    PlageInterpretation(min: 0, max: 5, texte: 'Léger', couleur: 0xFF4CAF50),
  ];

  const def = ScoreDefinition(
    sousChamps: [texte, mesure, cases, r2, radio, r1],
    interpretation: Interpretation(resultatId: 'r1', plages: plages),
  );

  final saisie = <String, Object?>{'q1': 40.0, 'q2': {0, 2}, 'q3': 1};

  group('éléments et identifiants', () {
    test('questions, résultats et identifiants (texte exclu)', () {
      expect(def.questions.map((q) => q.id), ['q1', 'q2', 'q3']);
      expect(def.resultats.map((r) => r.id), ['r2', 'r1']);
      expect(def.identifiants, {'q1', 'q2', 'q3', 'r1', 'r2'});
    });

    test('prochains identifiants q et r', () {
      expect(def.prochainIdentifiantQuestion(), 'q4');
      expect(def.prochainIdentifiantResultat(), 'r3');
      expect(ScoreDefinition.empty.prochainIdentifiantQuestion(), 'q1');
      expect(ScoreDefinition.empty.prochainIdentifiantResultat(), 'r1');
    });

    test('validation d\'un identifiant', () {
      expect(SousChampScore.validerIdentifiant('q1', {}), isNull);
      expect(SousChampScore.validerIdentifiant('_x2', {}), isNull);
      expect(SousChampScore.validerIdentifiant('', {}), isNotNull);
      expect(SousChampScore.validerIdentifiant('1q', {}), isNotNull);
      expect(SousChampScore.validerIdentifiant('a-b', {}), isNotNull);
      expect(SousChampScore.validerIdentifiant('if', {}), 'Mot réservé');
      expect(SousChampScore.validerIdentifiant('r1', {'r1'}),
          'Identifiant déjà utilisé');
    });

    test('duplication', () {
      expect(cases.dupliquer('q9').id, 'q9');
      expect(cases.dupliquer('q9').options.length, 3);
      expect(r1.dupliquer('r9').formule, r1.formule);
      expect(texte.dupliquer('q9').id, '');
    });
  });

  group('calcul des résultats', () {
    test('questions : cases = somme, radio = option, non renseigné = 0', () {
      expect(def.valeursQuestions(saisie), {'q1': 40, 'q2': 7, 'q3': 2.5});
      expect(def.valeursQuestions({}), {'q1': 0, 'q2': 0, 'q3': 0});
    });

    test('plusieurs résultats, dont un dépendant d\'un autre', () {
      final res = def.evaluerResultats(saisie);
      expect(res['r1']!.value, closeTo(11, 1e-9));
      expect(res['r2']!.value, closeTo(13.5, 1e-9));
      expect(r1.formater(res['r1']!.value!), '11.0 pts');
    });

    test('référence circulaire signalée sans planter', () {
      const a = SousChampScore(
          id: 'r1', libelle: 'A', type: TypeSousChamp.resultat, formule: 'r2');
      const b = SousChampScore(
          id: 'r2', libelle: 'B', type: TypeSousChamp.resultat, formule: 'r1');
      const cyclique = ScoreDefinition(sousChamps: [a, b]);
      expect(cyclique.aUneReferenceCirculaire('r1'), isTrue);
      expect(cyclique.verifierResultat('r1').isValid, isFalse);
      final res = cyclique.evaluerResultats({});
      expect(res['r1']!.isSuccess, isFalse);
      expect(res['r2']!.isSuccess, isFalse);
    });

    test('résultat dépendant d\'un résultat en erreur', () {
      const err = SousChampScore(
          id: 'r1', libelle: 'E', type: TypeSousChamp.resultat, formule: '1/0');
      const dep = SousChampScore(
          id: 'r2', libelle: 'D', type: TypeSousChamp.resultat, formule: 'r1+1');
      final res =
          const ScoreDefinition(sousChamps: [err, dep]).evaluerResultats({});
      expect(res['r1']!.error!.kind, FormulaErrorKind.evaluation);
      expect(res['r2']!.isSuccess, isFalse);
    });

    test('formule vide ou référence inconnue signalée', () {
      const vide = SousChampScore(
          id: 'r1', libelle: 'V', type: TypeSousChamp.resultat, formule: '');
      expect(const ScoreDefinition(sousChamps: [vide]).verifierResultat('r1').isValid,
          isFalse);
      const inconnu = SousChampScore(
          id: 'r1', libelle: 'I', type: TypeSousChamp.resultat, formule: 'q9');
      expect(
          const ScoreDefinition(sousChamps: [inconnu])
              .verifierResultat('r1')
              .error!
              .kind,
          FormulaErrorKind.unknownReference);
    });
  });

  group('interprétation simple', () {
    test('plages triées et bornes [min ; max[', () {
      final i = def.interpretation;
      expect(i.plages.first.texte, 'Léger');
      expect(i.plagePour(0)?.texte, 'Léger');
      expect(i.plagePour(4.99)?.texte, 'Léger');
      expect(i.plagePour(5)?.texte, 'Sévère');
      expect(i.plagePour(10)?.texte, 'Sévère'); // max inclus pour la dernière
      expect(i.plagePour(10.01), isNull);
    });

    test('appliquée au résultat choisi', () {
      // r1 = 4/10 + 2 = 2.4 → Léger
      final e = def.evaluer({'q1': 4.0, 'q2': {0}});
      expect(e.texte, 'Léger');
      expect(e.couleur, 0xFF4CAF50);
      expect(e.valeurInterpretee, closeTo(2.4, 1e-9));
      // r1 = 11 → hors plages
      expect(def.evaluer(saisie).estInterprete, isFalse);
    });

    test('sans choix : premier résultat du score', () {
      final d = def.copyWith(
          interpretation: def.interpretation.copyWith(resultatId: null));
      expect(d.resultatInterprete, 'r2');
    });

    test('trous, chevauchements et bornes inversées détectés', () {
      expect(def.interpretation.verifierPlages(), isEmpty);
      expect(
          Interpretation.validerPlages(const [
            PlageInterpretation(min: 0, max: 4, texte: 'A'),
            PlageInterpretation(min: 5, max: 10, texte: 'B'),
          ]).single,
          contains('Trou'));
      expect(
          Interpretation.validerPlages(const [
            PlageInterpretation(min: 0, max: 6, texte: 'A'),
            PlageInterpretation(min: 5, max: 10, texte: 'B'),
          ]).single,
          contains('Chevauchement'));
      expect(
          Interpretation.validerPlages(const [
            PlageInterpretation(min: 2.5, max: 1.5, texte: 'A'),
          ]),
          isNotEmpty);
    });
  });

  group('interprétation avancée', () {
    final avance = def.copyWith(
      interpretation: def.interpretation.copyWith(
        mode: ModeInterpretation.avance,
        regles: const [
          RegleInterpretation(condition: '1/0', texte: 'Erreur'),
          RegleInterpretation(condition: 'r2 >= 13', texte: 'Grave', couleur: 1),
          RegleInterpretation(condition: 'r1 > 0', texte: 'Présent'),
        ],
      ),
    );

    test('première règle vraie, dans l\'ordre ; erreurs signalées', () {
      final e = avance.evaluer(saisie); // r2 = 13.5
      expect(e.texte, 'Grave');
      expect(e.couleur, 1);
      expect(e.erreurs.single, startsWith('Règle 1'));
    });

    test('règle suivante si la précédente est fausse', () {
      // r1 = 0.4, r2 = 0.4 → « Présent »
      expect(avance.evaluer({'q1': 4.0}).texte, 'Présent');
    });

    test('aucune règle vraie : pas d\'interprétation', () {
      expect(avance.evaluer({}).estInterprete, isFalse);
    });

    test('changer de mode conserve plages et règles', () {
      final retour = avance.copyWith(
          interpretation:
              avance.interpretation.copyWith(mode: ModeInterpretation.simple));
      expect(retour.interpretation.plages.length, 2);
      expect(retour.interpretation.regles.length, 3);
    });
  });

  group('sérialisation', () {
    test('aller-retour JSON v2', () {
      final copie = ScoreDefinition.decode(def.encode());
      expect(copie.encode(), def.encode());
      expect(copie.resultats.length, 2);
      expect(copie.sousChamps.first.type, TypeSousChamp.texte);
      expect(copie.interpretation.resultatId, 'r1');
    });

    test('texte sérialisé sans identifiant ni options', () {
      expect(texte.toJson(), {'libelle': 'Consigne', 'type': 'texte'});
    });

    test('mise en forme du texte et mode compact conservés', () {
      const titre = SousChampScore(
        id: '',
        libelle: 'Partie A',
        type: TypeSousChamp.texte,
        styleTexte: StyleTexte.titre,
        gras: true,
        italique: true,
      );
      const compact = SousChampScore(
        id: 'q1',
        libelle: 'Côté',
        type: TypeSousChamp.radio,
        compact: true,
        options: [OptionValuee(libelle: 'Droit', valeur: 1)],
      );
      final relu = ScoreDefinition.decode(
          const ScoreDefinition(sousChamps: [titre, compact]).encode());
      final t = relu.sousChamps[0];
      expect(t.styleTexte, StyleTexte.titre);
      expect(t.gras, isTrue);
      expect(t.italique, isTrue);
      expect(relu.sousChamps[1].compact, isTrue);
      expect(t.dupliquer('').styleTexte, StyleTexte.titre);
    });

    test('libellé compact : un seul mot', () {
      expect(SousChampScore.estUnSeulMot('Droit'), isTrue);
      expect(SousChampScore.estUnSeulMot(' Gauche '), isTrue);
      expect(SousChampScore.estUnSeulMot('Très bon'), isFalse);
      expect(SousChampScore.estUnSeulMot(''), isFalse);
    });

    test('migration depuis le format v1 (formule unique)', () {
      const v1 = '{"version":1,"decimales":2,'
          '"sousChamps":[{"id":"q1","libelle":"D","type":"mesure"}],'
          '"formule":"q1 * 2",'
          '"plages":[{"min":0,"max":10,"texte":"OK","couleur":null}]}';
      final d = ScoreDefinition.decode(v1);
      expect(d.resultats.single.id, 'r1');
      expect(d.resultats.single.formule, 'q1 * 2');
      expect(d.resultats.single.decimales, 2);
      expect(d.interpretation.resultatId, 'r1');
      expect(d.interpretation.plages.single.texte, 'OK');
      expect(d.evaluer({'q1': 3.0}).texte, 'OK');
    });
  });

  group('problèmes à la sauvegarde', () {
    test('score complet : aucun problème', () {
      expect(def.problemes(), isEmpty);
    });

    test('aucun résultat et formule invalide signalés', () {
      expect(const ScoreDefinition(sousChamps: [mesure]).problemes(),
          contains('Aucun résultat de score.'));
      const faux = SousChampScore(
          id: 'r1', libelle: 'F', type: TypeSousChamp.resultat, formule: 'q1 +');
      expect(const ScoreDefinition(sousChamps: [mesure, faux]).problemes(),
          isNotEmpty);
    });
  });

  test('saisie décimale avec virgule', () {
    expect(parseNombre('2,5'), 2.5);
    expect(parseNombre(' 3.75 '), 3.75);
    expect(parseNombre(''), isNull);
    expect(parseNombre('abc'), isNull);
  });
}
