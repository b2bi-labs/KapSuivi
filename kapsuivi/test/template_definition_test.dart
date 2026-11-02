import 'package:flutter_test/flutter_test.dart';
import 'package:kapsuivi/features/bilan/data/models/score_definition.dart'
    show StyleTexte;
import 'package:kapsuivi/features/bilan/data/models/template_definition.dart';

void main() {
  /// Générateur d'identifiants déterministe : id1, id2, …
  GenerateurId ids() {
    var n = 0;
    return () => 'id${++n}';
  }

  late GenerateurId id;
  setUp(() => id = ids());

  ChampModele champ(TypeChamp type, [Map<String, Object?>? params]) =>
      ChampModele.nouveau(type, genererId: id, params: params);

  group('création et sérialisation', () {
    test('un modèle neuf a une section par défaut (R2.14)', () {
      final def = TemplateDefinition.nouveau(genererId: id);
      expect(def.sections, hasLength(1));
      expect(def.sections.single.titre, 'Section 1');
      expect(def.sections.single.elements, isEmpty);
    });

    test('aller-retour JSON de tous les types d\'éléments', () {
      var def = TemplateDefinition.nouveau(genererId: id);
      final s = def.sections.single.uuid;
      final bloc = BlocModele.nouveau(genererId: id);
      final tableau = TableauModele.nouveau(genererId: id);
      def = def
          .insererEnDernier(
              champ(TypeChamp.mesure, {'unite': 'mm'}), s)
          .insererEnDernier(
              TexteModele(
                  uuid: id(),
                  contenu: 'Consigne',
                  style: StyleTexte.titre,
                  gras: true,
                  invisiblePdf: true),
              s)
          .insererEnDernier(bloc, s)
          .inserer(champ(TypeChamp.score, {'scoreUuid': 'sc-1'}),
              DansConteneur(bloc.uuid))
          .insererEnDernier(tableau, s)
          .inserer(champ(TypeChamp.bodyChart, {'fondUuid': 'fd-1'}),
              DansCase(tableau.uuid, ligne: 1, colonne: 0));

      final relu = TemplateDefinition.decode(def.encode());
      expect(relu.encode(), def.encode());
      expect(relu.toJson()['version'], TemplateDefinition.formatVersion);

      final texte = relu.sections.single.elements[1] as TexteModele;
      expect(texte.style, StyleTexte.titre);
      expect(texte.gras, isTrue);
      expect(texte.invisiblePdf, isTrue);

      final t = relu.sections.single.elements[3] as TableauModele;
      expect(t.cases[1][0]!.fondUuid, 'fd-1');
      expect(t.cases[0][0], isNull);
    });

    test('chaîne vide → définition vide', () {
      expect(TemplateDefinition.decode('  ').sections, isEmpty);
    });

    test('tableau aux cases incohérentes : normalisé à la lecture', () {
      final def = TemplateDefinition.fromJson({
        'version': 1,
        'sections': [
          {
            'uuid': 's',
            'titre': 'S',
            'elements': [
              {
                'kind': 'tableau',
                'uuid': 't',
                'colonnes': ['A', 'B'],
                'lignes': ['1', '2'],
                'cases': [
                  [null],
                ],
              },
            ],
          },
        ],
      });
      final t = def.sections.single.elements.single as TableauModele;
      expect(t.cases, hasLength(2));
      expect(t.cases.every((l) => l.length == 2), isTrue);
    });
  });

  group('sections', () {
    test('ajout en dernier, renommage, déplacement', () {
      var def = TemplateDefinition.nouveau(genererId: id)
          .ajouterSection('  Examen  ', genererId: id)
          .ajouterSection('Synthèse', genererId: id);
      expect(def.sections.map((s) => s.titre),
          ['Section 1', 'Examen', 'Synthèse']);

      final synthese = def.sections.last.uuid;
      def = def.deplacerSection(synthese, 0);
      expect(def.sections.first.titre, 'Synthèse');

      def = def.renommerSection(synthese, 'Conclusion');
      expect(def.sections.first.titre, 'Conclusion');
    });

    test('suppression : refusée pour la dernière section', () {
      var def = TemplateDefinition.nouveau(genererId: id)
          .ajouterSection('B', genererId: id);
      def = def.supprimerSection(def.sections.first.uuid);
      expect(def.sections.single.titre, 'B');
      expect(() => def.supprimerSection(def.sections.single.uuid),
          throwsStateError);
    });
  });

  group('insertion et imbrication', () {
    test('clic dans la palette : insertion en dernier (R2.16)', () {
      var def = TemplateDefinition.nouveau(genererId: id);
      final s = def.sections.single.uuid;
      final a = champ(TypeChamp.texteCourt);
      final b = champ(TypeChamp.mesure);
      def = def.insererEnDernier(a, s).insererEnDernier(b, s);
      expect(def.sections.single.elements.map((e) => e.uuid), [a.uuid, b.uuid]);
    });

    test('insertion à une position donnée (glisser-déposer, R2.17)', () {
      var def = TemplateDefinition.nouveau(genererId: id);
      final s = def.sections.single.uuid;
      final a = champ(TypeChamp.texteCourt);
      final b = champ(TypeChamp.mesure);
      final c = champ(TypeChamp.echelle);
      def = def
          .insererEnDernier(a, s)
          .insererEnDernier(b, s)
          .inserer(c, DansConteneur(s, index: 1));
      expect(def.sections.single.elements.map((e) => e.uuid),
          [a.uuid, c.uuid, b.uuid]);
    });

    test('blocs imbriqués jusqu\'à 3 niveaux, refus au-delà (R2.7)', () {
      var def = TemplateDefinition.nouveau(genererId: id);
      final s = def.sections.single.uuid;
      final b1 = BlocModele.nouveau(genererId: id);
      final b2 = BlocModele.nouveau(genererId: id);
      final b3 = BlocModele.nouveau(genererId: id);
      def = def
          .insererEnDernier(b1, s)
          .inserer(b2, DansConteneur(b1.uuid))
          .inserer(b3, DansConteneur(b2.uuid));
      expect(def.niveauConteneur(b2.uuid), 2);
      expect(def.niveauConteneur(b3.uuid), 3);

      // Un tableau compte comme un bloc : admis au niveau 3…
      expect(
          def.verifierInsertion(
              TableauModele.nouveau(genererId: id), DansConteneur(b2.uuid)),
          isNull);

      // …mais aucun bloc (titré ou tableau) au 4e niveau.
      final b4 = BlocModele.nouveau(genererId: id);
      expect(def.verifierInsertion(b4, DansConteneur(b3.uuid)),
          RefusInsertion.profondeurMax);
      expect(
          def.verifierInsertion(
              TableauModele.nouveau(genererId: id), DansConteneur(b3.uuid)),
          RefusInsertion.profondeurMax);
      expect(() => def.inserer(b4, DansConteneur(b3.uuid)),
          throwsA(isA<InsertionInvalideException>()));
      // Un champ reste admis dans un bloc de niveau 3.
      expect(
          def.verifierInsertion(champ(TypeChamp.mesure), DansConteneur(b3.uuid)),
          isNull);
    });

    test('la hauteur d\'un bloc compte pour sa destination', () {
      var def = TemplateDefinition.nouveau(genererId: id);
      final s = def.sections.single.uuid;
      final hote = BlocModele.nouveau(genererId: id);
      final b = BlocModele.nouveau(genererId: id);
      def = def.insererEnDernier(hote, s).insererEnDernier(b, s);
      def = def.inserer(BlocModele.nouveau(genererId: id), DansConteneur(b.uuid));
      def = def.inserer(BlocModele.nouveau(genererId: id),
          DansConteneur((def.trouver(b.uuid) as BlocModele).elements.single.uuid));
      // b a une hauteur de 3 : il ne peut pas entrer dans `hote` (niveau 1).
      expect(def.trouver(b.uuid)!.hauteurBlocs, 3);
      expect(def.verifierInsertion(def.trouver(b.uuid)!, DansConteneur(hote.uuid)),
          RefusInsertion.profondeurMax);
    });

    test('tableau : un champ par case, jamais de bloc ni de texte (R2.8)', () {
      var def = TemplateDefinition.nouveau(genererId: id);
      final s = def.sections.single.uuid;
      final t = TableauModele.nouveau(genererId: id);
      def = def.insererEnDernier(t, s);
      final dest = DansCase(t.uuid, ligne: 0, colonne: 1);

      expect(def.verifierInsertion(BlocModele.nouveau(genererId: id), dest),
          RefusInsertion.horsChampDansCase);
      expect(def.verifierInsertion(TexteModele.nouveau(genererId: id), dest),
          RefusInsertion.horsChampDansCase);
      expect(def.verifierInsertion(champ(TypeChamp.mesure), DansConteneur(t.uuid)),
          RefusInsertion.destinationIntrouvable);

      def = def.inserer(champ(TypeChamp.mesure), dest);
      expect(def.verifierInsertion(champ(TypeChamp.mesure), dest),
          RefusInsertion.caseOccupee);
      expect(
          def.verifierInsertion(
              champ(TypeChamp.mesure), DansCase(t.uuid, ligne: 5, colonne: 0)),
          RefusInsertion.destinationIntrouvable);
    });
  });

  group('déplacement, duplication, suppression', () {
    test('déplacement vers le bas dans le même conteneur', () {
      var def = TemplateDefinition.nouveau(genererId: id);
      final s = def.sections.single.uuid;
      final a = champ(TypeChamp.texteCourt);
      final b = champ(TypeChamp.mesure);
      final c = champ(TypeChamp.echelle);
      def = def
          .insererEnDernier(a, s)
          .insererEnDernier(b, s)
          .insererEnDernier(c, s);
      // Indicateur posé entre b et c (index 2 avant retrait) → a passe entre b et c.
      def = def.deplacer(a.uuid, DansConteneur(s, index: 2));
      expect(def.sections.single.elements.map((e) => e.uuid),
          [b.uuid, a.uuid, c.uuid]);
    });

    test('entrer dans un bloc, puis changer de section (R2.18)', () {
      var def = TemplateDefinition.nouveau(genererId: id)
          .ajouterSection('Autre', genererId: id);
      final s1 = def.sections[0].uuid;
      final s2 = def.sections[1].uuid;
      final bloc = BlocModele.nouveau(genererId: id);
      final a = champ(TypeChamp.mesure);
      def = def.insererEnDernier(bloc, s1).insererEnDernier(a, s1);

      def = def.deplacer(a.uuid, DansConteneur(bloc.uuid));
      expect((def.trouver(bloc.uuid) as BlocModele).elements.single.uuid, a.uuid);
      expect(def.sections[0].elements, hasLength(1));

      def = def.deplacer(a.uuid, DansConteneur(s2));
      expect(def.sections[1].elements.single.uuid, a.uuid);
      expect((def.trouver(bloc.uuid) as BlocModele).elements, isEmpty);
    });

    test('un bloc ne peut pas entrer dans son propre contenu', () {
      var def = TemplateDefinition.nouveau(genererId: id);
      final s = def.sections.single.uuid;
      final parent = BlocModele.nouveau(genererId: id);
      final enfant = BlocModele.nouveau(genererId: id);
      def = def.insererEnDernier(parent, s).inserer(enfant, DansConteneur(parent.uuid));
      expect(
          () => def.deplacer(parent.uuid, DansConteneur(enfant.uuid)),
          throwsA(isA<InsertionInvalideException>().having((e) => e.raison,
              'raison', RefusInsertion.dansSonPropreContenu)));
    });

    test('dupliquer un bloc copie tout son contenu avec de nouveaux uuids', () {
      var def = TemplateDefinition.nouveau(genererId: id);
      final s = def.sections.single.uuid;
      final bloc = BlocModele.nouveau(genererId: id);
      final a = champ(TypeChamp.mesure, {'unite': 'cm'});
      def = def.insererEnDernier(bloc, s).inserer(a, DansConteneur(bloc.uuid));

      def = def.dupliquer(bloc.uuid, genererId: id);
      final elements = def.sections.single.elements;
      expect(elements, hasLength(2));
      final copie = elements[1] as BlocModele;
      expect(copie.uuid, isNot(bloc.uuid));
      final champCopie = copie.elements.single as ChampModele;
      expect(champCopie.uuid, isNot(a.uuid));
      expect(champCopie.params['unite'], 'cm');
    });

    test('supprimer un champ de case laisse la case vide', () {
      var def = TemplateDefinition.nouveau(genererId: id);
      final s = def.sections.single.uuid;
      final t = TableauModele.nouveau(genererId: id);
      final a = champ(TypeChamp.mesure);
      def = def
          .insererEnDernier(t, s)
          .inserer(a, DansCase(t.uuid, ligne: 0, colonne: 0));
      def = def.supprimer(a.uuid);
      final tab = def.trouver(t.uuid) as TableauModele;
      expect(tab.cases[0][0], isNull);
      expect(tab.cases, hasLength(2));
    });

    test('remplacer (Modifier) met à jour l\'élément, y compris en case', () {
      var def = TemplateDefinition.nouveau(genererId: id);
      final s = def.sections.single.uuid;
      final t = TableauModele.nouveau(genererId: id);
      final a = champ(TypeChamp.mesure);
      def = def
          .insererEnDernier(t, s)
          .inserer(a, DansCase(t.uuid, ligne: 1, colonne: 1));
      def = def.remplacer(a.copyWith(libelle: 'Flexion'));
      expect((def.trouver(a.uuid) as ChampModele).libelle, 'Flexion');
    });
  });

  group('tableau', () {
    test('redimensionner conserve les cases et compte les pertes', () {
      final a = champ(TypeChamp.mesure);
      final t = TableauModele.nouveau(genererId: id).avecCase(1, 1, a);
      expect(t.casesPerdues(1, 2), 1);
      expect(t.casesPerdues(3, 3), 0);

      final grand = t.redimensionner(3, 3);
      expect(grand.lignes, ['Ligne 1', 'Ligne 2', 'Ligne 3']);
      expect(grand.cases[1][1]!.uuid, a.uuid);
      expect(grand.cases[2][2], isNull);

      final petit = t.redimensionner(1, 1);
      expect(petit.cases, [
        [null],
      ]);
    });
  });

  group('références et problèmes', () {
    test('scores et fonds référencés, y compris dans les blocs et cases', () {
      var def = TemplateDefinition.nouveau(genererId: id);
      final s = def.sections.single.uuid;
      final bloc = BlocModele.nouveau(genererId: id);
      final t = TableauModele.nouveau(genererId: id);
      def = def
          .insererEnDernier(bloc, s)
          .inserer(champ(TypeChamp.score, {'scoreUuid': 'sc-1'}),
              DansConteneur(bloc.uuid))
          .insererEnDernier(t, s)
          .inserer(champ(TypeChamp.bodyChart, {'fondUuid': 'fd-1'}),
              DansCase(t.uuid, ligne: 0, colonne: 0))
          .insererEnDernier(champ(TypeChamp.score, {'scoreUuid': 'sc-2'}), s);
      expect(def.scoresReferences, {'sc-1', 'sc-2'});
      expect(def.fondsReferences, {'fd-1'});
    });

    test('problèmes signalés (sauvegarde autorisée mais avertie)', () {
      var def = TemplateDefinition.nouveau(genererId: id);
      expect(def.problemes(), contains('Section « Section 1 » : vide.'));

      final s = def.sections.single.uuid;
      def = def
          .insererEnDernier(champ(TypeChamp.score), s)
          .insererEnDernier(champ(TypeChamp.bodyChart), s);
      final p = def.problemes();
      expect(p.any((m) => m.contains('ne référence aucun score')), isTrue);
      expect(p.any((m) => m.contains('pas de fond')), isTrue);
    });

    test('suivi applicable uniquement aux valeurs chiffrées (R6.6)', () {
      expect(TypeChamp.mesure.suiviApplicable, isTrue);
      expect(TypeChamp.echelle.suiviApplicable, isTrue);
      expect(TypeChamp.score.suiviApplicable, isTrue);
      expect(TypeChamp.texteCourt.suiviApplicable, isFalse);
      expect(TypeChamp.photo.suiviApplicable, isFalse);
    });
  });
}
