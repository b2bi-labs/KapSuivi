// Valeurs de champ (design §10.4) : traduction vers / depuis le stockage
// hybride, absence de ligne = non renseigné, lecture tolérante.
import 'package:flutter_test/flutter_test.dart';
import 'package:kapsuivi/features/bilan/data/models/valeur_champ.dart';

ValeurChamp? relire(ValeurChamp v) {
  final s = v.stockage;
  return ValeurChamp.depuis(
      typeValeur: s.typeValeur,
      valeurNum: s.valeurNum,
      valeurData: s.valeurData);
}

void main() {
  group('aller-retour par famille', () {
    test('num : mesure sans précision', () {
      const v = ValeurNombre(12.5);
      expect(v.stockage.typeValeur, 'num');
      expect(v.stockage.valeurNum, 12.5);
      expect(v.stockage.valeurData, isNull);
      expect(relire(v), v);
    });

    test('num : échelle avec précision, valeur null', () {
      const v = ValeurNombre(null, precision: 'au repos');
      expect(v.estVide, isFalse);
      expect(v.stockage.valeurNum, isNull);
      expect(relire(v), v);
      expect((relire(v) as ValeurNombre).precision, 'au repos');
    });

    test('texte', () {
      const v = ValeurTexte('Douleur à la flexion');
      expect(v.stockage.typeValeur, 'texte');
      expect(relire(v), v);
    });

    test('choix unique avec précision et texte de liste', () {
      const v = ValeurChoix(option: 2, precision: 'surtout le soir', texte: 'X');
      expect(relire(v), v);
      final r = relire(v) as ValeurChoix;
      expect((r.option, r.precision, r.texte), (2, 'surtout le soir', 'X'));
    });

    test('choix multiple trié par index, précisions conservées', () {
      final v = ValeurChoixMultiple([
        const OptionCochee(3, precision: 'g'),
        const OptionCochee(0),
        const OptionCochee(1),
      ]);
      expect(v.options.map((o) => o.option), [0, 1, 3]);
      final r = relire(v) as ValeurChoixMultiple;
      expect(r.options.map((o) => o.option), [0, 1, 3]);
      expect(r.options.last.precision, 'g');
      expect(r, v);
    });

    test('médias dans l\'ordre d\'ajout', () {
      const v = ValeurMedias([MediaRef('b', 'jpg'), MediaRef('a', 'mp4')]);
      final r = relire(v) as ValeurMedias;
      expect(r.medias.map((m) => m.id), ['b', 'a']);
      expect(r.medias.last.ext, 'mp4');
    });

    test('body chart : fond surchargé et annotation', () {
      const v = ValeurBodyChart(fondUuid: 'f1', annotation: {
        'version': 1,
        'objets': <Object?>[],
      });
      final r = relire(v) as ValeurBodyChart;
      expect(r.fondUuid, 'f1');
      expect(r.annotation, {'version': 1, 'objets': <Object?>[]});
    });

    test('score : saisie, résultats stockés, interprétation, commentaire', () {
      const v = ValeurScore(
        saisie: {'q1': 3.0, 'q2': [0, 2], 'q3': 1},
        resultats: {'r1': 12.0, 'r2': null},
        interpretation: InterpretationRealisee(
            texte: 'Modéré', couleur: 0xFF43A047, modifiee: true),
        commentaire: 'À revoir',
      );
      expect(v.stockage.valeurNum, isNull);
      final r = relire(v) as ValeurScore;
      expect(r.saisie['q2'], [0, 2]);
      expect(r.resultats, {'r1': 12.0, 'r2': null});
      expect(r.interpretation!.texte, 'Modéré');
      expect(r.interpretation!.couleur, 0xFF43A047);
      expect(r.interpretation!.modifiee, isTrue);
      expect(r.commentaire, 'À revoir');
      expect(r, v);
    });
  });

  group('absence de ligne = non renseigné', () {
    test('valeurs vides', () {
      expect(const ValeurNombre(null).estVide, isTrue);
      expect(const ValeurNombre(0).estVide, isFalse,
          reason: '0 est une valeur renseignée');
      expect(const ValeurTexte('  ').estVide, isTrue);
      expect(const ValeurChoix().estVide, isTrue);
      expect(ValeurChoixMultiple(const []).estVide, isTrue);
      expect(const ValeurMedias([]).estVide, isTrue);
      expect(const ValeurBodyChart().estVide, isTrue);
      expect(const ValeurScore().estVide, isTrue);
    });

    test('score : commentaire ou interprétation modifiée suffisent', () {
      expect(const ValeurScore(commentaire: 'x').estVide, isFalse);
      expect(
          const ValeurScore(
                  interpretation:
                      InterpretationRealisee(texte: 'a', modifiee: true))
              .estVide,
          isFalse);
      expect(
          const ValeurScore(
                  interpretation: InterpretationRealisee(texte: 'a'))
              .estVide,
          isTrue,
          reason: 'une proposition non modifiée ne justifie pas une ligne');
    });

    test('une valeur vide n\'a aucun contenu à stocker', () {
      expect(const ValeurBodyChart().donnees, isNull);
      expect(const ValeurScore().donnees, isNull);
      expect(const ValeurChoix().donnees, isNull);
    });
  });

  group('lecture tolérante', () {
    test('famille inconnue ou JSON invalide : null, jamais d\'exception', () {
      expect(
          ValeurChamp.depuis(typeValeur: 'inconnu', valeurData: '{}'), isNull);
      expect(ValeurChamp.depuis(typeValeur: 'texte', valeurData: '{pas json'),
          isNull);
      expect(ValeurChamp.depuis(typeValeur: 'score', valeurData: null), isNull);
      expect(ValeurChamp.depuis(typeValeur: 'score', valeurData: '[1]'), isNull);
    });

    test('données partielles : valeurs par défaut', () {
      expect(ValeurChamp.depuis(typeValeur: 'num', valeurNum: 4),
          const ValeurNombre(4));
      expect(ValeurChamp.depuis(typeValeur: 'choix', valeurData: '{}'), isNull);
      final m = ValeurChamp.depuis(
          typeValeur: 'medias', valeurData: '{"medias":[{"id":"a"},{"x":1}]}');
      expect((m as ValeurMedias).medias.single.id, 'a');
    });
  });
}
