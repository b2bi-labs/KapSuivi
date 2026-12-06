// Agencement figé d'un bilan (design §10.2) et instanciation d'un modèle
// (design §10.3) : modèles Dart purs, sans base ni interface.
import 'package:flutter_test/flutter_test.dart';
import 'package:kapsuivi/features/bilan/data/models/agencement_bilan.dart';
import 'package:kapsuivi/features/bilan/data/models/instanciation.dart';
import 'package:kapsuivi/features/bilan/data/models/score_definition.dart';
import 'package:kapsuivi/features/bilan/data/models/template_definition.dart';

GenerateurId compteur() {
  var n = 0;
  return () => 'id${++n}';
}

ChampModele champ(String uuid, TypeChamp type,
        {String libelle = 'Champ',
        Map<String, Object?> params = const {},
        AttributsModele attributs = const AttributsModele()}) =>
    ChampModele(
        uuid: uuid,
        type: type,
        libelle: libelle,
        params: params,
        attributs: attributs);

/// Modèle couvrant tous les genres d'éléments.
List<SectionModele> modele() => [
      SectionModele(uuid: 's1', titre: 'Examen', elements: [
        champ('c1', TypeChamp.mesure,
            libelle: 'EVA',
            params: {'unite': 'mm'},
            attributs: const AttributsModele(suivi: true, memo: true)),
        const TexteModele(uuid: 't1', contenu: 'Consigne', gras: true),
        BlocModele(
          uuid: 'b1',
          titre: 'Épaule',
          attributs: const AttributsModele(desactive: true),
          elements: [
            champ('c2', TypeChamp.texteCourt,
                libelle: 'Note',
                attributs: const AttributsModele(invisiblePdf: true)),
            champ('c3', TypeChamp.score,
                libelle: 'Score', params: {'scoreUuid': 'sc1'}),
          ],
        ),
      ]),
      SectionModele(uuid: 's2', titre: 'Mobilité', elements: [
        TableauModele(
          uuid: 'tab1',
          titre: 'Amplitudes',
          attributs: const AttributsModele(memo: true, invisiblePdf: true),
          cases: [
            [
              const TexteModele(uuid: 't2', contenu: 'Flexion'),
              champ('c4', TypeChamp.mesure,
                  libelle: 'Ignoré',
                  attributs: const AttributsModele(
                      suivi: true, desactive: true, invisiblePdf: true)),
            ],
            [null, null],
          ],
        ),
        ColonnesModele(uuid: 'col1', titre: 'Cols', colonnes: [
          [champ('c5', TypeChamp.mesure, libelle: 'Gauche')],
          [champ('c6', TypeChamp.mesure, libelle: 'Droite')],
        ]),
      ]),
    ];

ScoreDefinition scoreVide() => const ScoreDefinition();

void main() {
  group('instancier', () {
    late ResultatInstanciation r;
    setUp(() {
      r = instancier(modele(),
          genererId: compteur(),
          scoreDe: (uuid) => uuid == 'sc1' ? scoreVide() : null);
    });

    test('une lignée neuve par champ, y compris en case et en colonne', () {
      expect(r.definitions, hasLength(6));
      final lignees = r.definitions.map((d) => d.ligneeUuid).toSet();
      expect(lignees, hasLength(6));
      expect(r.sections.map((s) => s.titre), ['Examen', 'Mobilité']);
      expect(r.sections.first.uuid, isNot('s1'));
    });

    test('champ hors case : suivi / mémo repris du modèle', () {
      final eva = r.definitions.firstWhere((d) => d.libelle == 'EVA');
      expect(eva.suivi, isTrue);
      expect(eva.memo, isTrue);
      expect(eva.unite, 'mm');
      expect(eva.type, TypeChamp.mesure);
      final note = r.definitions.firstWhere((d) => d.libelle == 'Note');
      expect(note.suivi, isFalse);
    });

    test('champ en case : sans libellé, sans suivi, mémo du tableau', () {
      final enCase = r.definitions.firstWhere((d) => d.ligneeUuid ==
          ((r.sections[1].elements.first as TableauBilan).cases[0][1]
                  as ChampBilan)
              .ligneeUuid);
      expect(enCase.libelle, '');
      expect(enCase.suivi, isFalse);
      expect(enCase.memo, isTrue);
    });

    test('drapeaux d\'agencement : repris hors case, ignorés en case', () {
      final bloc = r.sections[0].elements[2] as BlocBilan;
      expect(bloc.desactive, isTrue);
      expect((bloc.elements[0] as ChampBilan).invisiblePdf, isTrue);
      final tableau = r.sections[1].elements[0] as TableauBilan;
      expect(tableau.desactive, isFalse);
      expect(tableau.invisiblePdf, isTrue);
      final enCase = tableau.cases[0][1] as ChampBilan;
      expect(enCase.desactive, isFalse);
      expect(enCase.invisiblePdf, isFalse);
      expect(tableau.cases[0][0], isA<TexteBilan>());
      expect(tableau.cases[1], [null, null]);
    });

    test('colonnes : attributs repris du modèle seulement avec un titre', () {
      ColonnesModele colonnes(String uuid, String titre) => ColonnesModele(
            uuid: uuid,
            titre: titre,
            attributs: const AttributsModele(desactive: true, invisiblePdf: true),
            colonnes: [
              [champ('x$uuid', TypeChamp.mesure, libelle: 'Gauche')],
              const [],
            ],
          );
      final res = instancier([
        SectionModele(uuid: 's', titre: 'S', elements: [
          colonnes('avec', 'Genou'),
          colonnes('sans', ''),
        ]),
      ], genererId: compteur());
      final [avec as ColonnesBilan, sans as ColonnesBilan] =
          res.sections.single.elements;
      expect((avec.desactive, avec.invisiblePdf), (true, true));
      // Sans titre, le bloc est une mise en page pure : aucun attribut.
      expect((sans.desactive, sans.invisiblePdf), (false, false));

      // JSON : aller-retour, attributs écrits seulement s'ils sont vrais.
      final relu = ColonnesBilan.fromJson(avec.toJson());
      expect((relu.desactive, relu.invisiblePdf), (true, true));
      expect(sans.toJson().containsKey('desactive'), isFalse);
    });

    test('score : définition figée si trouvée, sinon absente', () {
      final score = r.definitions.firstWhere((d) => d.type == TypeChamp.score);
      expect(score.scoreFige, isNotNull);
      expect(score.scoreUuid, 'sc1');
      final sans = instancier(modele(), genererId: compteur());
      expect(
          sans.definitions
              .firstWhere((d) => d.type == TypeChamp.score)
              .scoreFige,
          isNull);
    });

    test('deux instanciations ne partagent aucun uuid', () {
      final a = instancier(modele());
      final b = instancier(modele());
      Set<String> ids(ResultatInstanciation x) => {
            for (final n in AgencementBilan(sections: x.sections).parcourir())
              n.element.uuid,
            for (final d in x.definitions) d.ligneeUuid,
          };
      expect(ids(a).intersection(ids(b)), isEmpty);
    });

    test('les params sont copiés, pas partagés', () {
      final eva = r.definitions.firstWhere((d) => d.libelle == 'EVA');
      expect(eva.params, {'unite': 'mm'});
      expect(identical(eva.params, modele()[0].elements[0]), isFalse);
    });

    test('toutes les lignées citées par l\'agencement ont une définition', () {
      final ag = AgencementBilan(sections: r.sections);
      expect(ag.lignees, r.definitions.map((d) => d.ligneeUuid).toSet());
    });
  });

  group('AgencementBilan', () {
    late AgencementBilan ag;
    setUp(() {
      ag = AgencementBilan(
          sections: instancier(modele(), genererId: compteur()).sections);
    });

    test('encode / decode : aller-retour à l\'identique', () {
      final copie = AgencementBilan.decode(ag.encode());
      expect(copie.encode(), ag.encode());
      expect(copie.toJson()['version'], AgencementBilan.formatVersion);
    });

    test('JSON illisible ou version trop récente : exception dédiée', () {
      expect(() => AgencementBilan.decode('pas du json'),
          throwsA(isA<AgencementIllisibleException>()));
      expect(() => AgencementBilan.decode('[1,2]'),
          throwsA(isA<AgencementIllisibleException>()));
      expect(() => AgencementBilan.decode('{"version": 99, "sections": []}'),
          throwsA(isA<AgencementIllisibleException>()));
      expect(
          () => AgencementBilan.decode(
              '{"version":1,"sections":[{"uuid":"s","elements":[{"kind":"x"}]}]}'),
          throwsA(isA<AgencementIllisibleException>()));
    });

    test('héritage calculé : descendants d\'un bloc désactivé', () {
      final noeuds = {
        for (final n in ag.parcourir()) n.element.uuid: n,
      };
      final bloc = ag.sections[0].elements[2] as BlocBilan;
      for (final e in bloc.elements) {
        expect(noeuds[e.uuid]!.desactiveEffectif, isTrue,
            reason: 'hérité du bloc');
      }
      final premier = ag.sections[0].elements[0];
      expect(noeuds[premier.uuid]!.desactiveEffectif, isFalse);
      // L'héritage n'est jamais recopié dans les éléments.
      expect((bloc.elements[1] as ChampBilan).desactive, isFalse);
    });

    test('invisible PDF du tableau valable pour ses cases', () {
      final tableau = ag.sections[1].elements[0] as TableauBilan;
      final noeuds = {for (final n in ag.parcourir()) n.element.uuid: n};
      final enCase = tableau.cases[0][1]!;
      expect(noeuds[enCase.uuid]!.invisiblePdfEffectif, isTrue);
      expect(noeuds[enCase.uuid]!.enCase, isTrue);
    });

    test('un champ en case ignore ses propres drapeaux', () {
      final tableau = ag.sections[1].elements[0] as TableauBilan;
      final enCase = tableau.cases[0][1]! as ChampBilan;
      final modifie = ag.avecAttribut(tableau.uuid, Attribut.invisiblePdf, false)
          .avecAttribut(enCase.uuid, Attribut.desactive, true);
      final n = modifie
          .parcourir()
          .firstWhere((x) => x.element.uuid == enCase.uuid);
      expect(n.desactiveEffectif, isFalse);
      expect(n.invisiblePdfEffectif, isFalse);
    });

    test('avecAttribut : desactive / invisiblePdf seulement', () {
      final champ = ag.sections[0].elements[0] as ChampBilan;
      final a = ag.avecAttribut(champ.uuid, Attribut.desactive, true);
      expect((a.element(champ.uuid) as ChampBilan).desactive, isTrue);
      // memo / suivi vivent dans la lignée : sans effet ici.
      expect(ag.avecAttribut(champ.uuid, Attribut.memo, true).encode(),
          ag.encode());
      // Le bloc colonnes (ici titré « Cols ») porte les deux attributs, jamais
      // memo / suivi.
      final col = ag.sections[1].elements[1];
      final d = ag.avecAttribut(col.uuid, Attribut.desactive, true);
      expect((d.element(col.uuid) as ColonnesBilan).desactive, isTrue);
      final i = ag.avecAttribut(col.uuid, Attribut.invisiblePdf, true);
      expect((i.element(col.uuid) as ColonnesBilan).invisiblePdf, isTrue);
      expect(ag.avecAttribut(col.uuid, Attribut.memo, true).encode(),
          ag.encode());
      // Les champs des colonnes héritent de l'état du bloc.
      final enfant = (col as ColonnesBilan).colonnes[0].single;
      final noeud = d.parcourir().firstWhere((n) => n.element.uuid == enfant.uuid);
      expect(noeud.desactiveEffectif, isTrue);
      // Sans titre : mise en page pure, aucun attribut.
      final sansTitre = ColonnesBilan(uuid: 'x', colonnes: col.colonnes);
      expect(sansTitre.avecTitre, isFalse);
      expect(sansTitre.avecAttribut(Attribut.desactive, true), same(sansTitre));
      // Immuabilité.
      expect((ag.element(champ.uuid) as ChampBilan).desactive, isFalse);
    });

    test('deplacerSection réordonne sans perdre de section', () {
      final s0 = ag.sections[0].uuid;
      final a = ag.deplacerSection(s0, 1);
      expect(a.sections.map((s) => s.titre), ['Mobilité', 'Examen']);
      expect(ag.deplacerSection('inconnue', 0).encode(), ag.encode());
    });

    test('copierAvecNouveauxIds : uuid neufs, lignées conservées', () {
      final copie = ag.copierAvecNouveauxIds(uuidV4);
      expect(copie.lignees, ag.lignees);
      final avant = {for (final n in ag.parcourir()) n.element.uuid};
      final apres = {for (final n in copie.parcourir()) n.element.uuid};
      expect(avant.intersection(apres), isEmpty);
    });

    test('ajouterSections ajoute à la fin dans l\'ordre', () {
      final extra = instancier(modele(), genererId: compteur()).sections;
      final a = ag.ajouterSections(extra);
      expect(a.sections, hasLength(4));
      expect(a.sections[2].titre, 'Examen');
    });
  });
}
