import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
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
                  gras: true,
                  invisiblePdf: true),
              s)
          .insererEnDernier(bloc, s)
          .inserer(champ(TypeChamp.score, {'scoreUuid': 'sc-1'}),
              DansConteneur(bloc.uuid))
          .insererEnDernier(tableau, s)
          // Mesure : type admis en case (R2.36).
          .inserer(champ(TypeChamp.mesure, {'unite': 'kg'}),
              DansCase(tableau.uuid, ligne: 1, colonne: 0));

      final relu = TemplateDefinition.decode(def.encode());
      expect(relu.encode(), def.encode());
      expect(relu.toJson()['version'], TemplateDefinition.formatVersion);

      final texte = relu.sections.single.elements[1] as TexteModele;
      expect(texte.contenu, 'Consigne');
      expect(texte.gras, isTrue);
      expect(texte.invisiblePdf, isTrue);

      final t = relu.sections.single.elements[3] as TableauModele;
      expect((t.cases[1][0]! as ChampModele).unite, 'kg');
      expect(t.cases[0][0], isNull);
    });

    test('chaîne vide → définition vide', () {
      expect(TemplateDefinition.decode('  ').sections, isEmpty);
    });

    test('tableau : dimensions dérivées de cases, repli sur en-têtes si vide',
        () {
      TableauModele tableau(Map<String, Object?> extra) {
        final def = TemplateDefinition.fromJson({
          'version': 1,
          'sections': [
            {
              'uuid': 's',
              'titre': 'S',
              'elements': [
                {'kind': 'tableau', 'uuid': 't', ...extra},
              ],
            },
          ],
        });
        return def.sections.single.elements.single as TableauModele;
      }

      // Dimensions dérivées de `cases` (lignes irrégulières complétées).
      final derive = tableau({
        'cases': [
          [null, null],
          [null],
        ],
      });
      expect(derive.nbLignes, 2);
      expect(derive.nbColonnes, 2);
      expect(derive.cases.every((l) => l.length == 2), isTrue);

      // `cases` absent : repli sur les anciennes clés `lignes` / `colonnes`.
      final repli = tableau({
        'colonnes': ['A', 'B', 'C'],
        'lignes': ['1'],
      });
      expect(repli.nbLignes, 1);
      expect(repli.nbColonnes, 3);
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

    group('import de sections (R2.55–R2.58)', () {
      /// Section source riche : bloc contenant un score, tableau avec un
      /// champ en case, colonnes, fond de body chart.
      SectionModele sectionSource() {
        var def = TemplateDefinition.nouveau(genererId: id);
        final s = def.sections.single.uuid;
        final bloc = BlocModele.nouveau(genererId: id);
        final tableau = TableauModele.nouveau(genererId: id);
        final colonnes = ColonnesModele.nouveau(genererId: id);
        def = def
            .insererEnDernier(bloc, s)
            .inserer(champ(TypeChamp.score, {'scoreUuid': 'sc-1'}),
                DansConteneur(bloc.uuid))
            .insererEnDernier(tableau, s)
            .inserer(champ(TypeChamp.mesure, {'unite': 'kg'}),
                DansCase(tableau.uuid, ligne: 0, colonne: 0))
            .insererEnDernier(colonnes, s)
            .inserer(champ(TypeChamp.texteCourt),
                DansColonne(colonnes.uuid, colonne: 0))
            .insererEnDernier(champ(TypeChamp.bodyChart, {'fondUuid': 'f-1'}), s);
        return def.sections.single.copyWith(titre: 'Examen');
      }

      Set<String> uuids(SectionModele s) => {
            s.uuid,
            for (final n in TemplateDefinition(sections: [s]).noeuds)
              n.element.uuid,
          };

      test('copie profonde : uuids tous neufs, contenu et références conservés',
          () {
        final source = sectionSource();
        final copie = source.copierAvecNouveauxIds(id);

        // Aucun uuid commun, aucune perte (même nombre d'éléments).
        expect(uuids(copie).intersection(uuids(source)), isEmpty);
        expect(uuids(copie), hasLength(uuids(source).length));

        // Titre, structure et références inchangés (R2.57, R2.58).
        expect(copie.titre, 'Examen');
        final def = TemplateDefinition(sections: [copie]);
        expect(def.scoresReferences, {'sc-1'});
        expect(def.fondsReferences, {'f-1'});
        final tableau = copie.elements.whereType<TableauModele>().single;
        expect((tableau.cases[0][0]! as ChampModele).unite, 'kg');
        expect(copie.elements.map((e) => e.runtimeType),
            source.elements.map((e) => e.runtimeType));
      });

      test('ajouterSections : en fin, dans l\'ordre, sans toucher l\'existant',
          () {
        final def = TemplateDefinition.nouveau(genererId: id);
        final a = sectionSource().copierAvecNouveauxIds(id);
        final b = SectionModele(uuid: id(), titre: 'Synthèse');

        final apres = def.ajouterSections([a, b]);
        expect(apres.sections.map((s) => s.uuid),
            [def.sections.single.uuid, a.uuid, b.uuid]);
        // Immuable : la définition d'origine n'a pas bougé.
        expect(def.sections, hasLength(1));
        // Liste vide : aucun changement.
        expect(identical(def.ajouterSections(const []), def), isTrue);
      });

      test('titre en double conservé tel quel (R2.58)', () {
        final def = TemplateDefinition.nouveau(genererId: id);
        final doublon = SectionModele(uuid: id(), titre: 'Section 1');
        final apres = def.ajouterSections([doublon]);
        expect(apres.sections.map((s) => s.titre), ['Section 1', 'Section 1']);
        expect(apres.sections.map((s) => s.uuid).toSet(), hasLength(2));
      });

      test('3 niveaux de blocs : copiés sans troncature (R2.58)', () {
        var def = TemplateDefinition.nouveau(genererId: id);
        final s = def.sections.single.uuid;
        final b1 = BlocModele.nouveau(genererId: id);
        final b2 = BlocModele.nouveau(genererId: id);
        final b3 = BlocModele.nouveau(genererId: id);
        def = def
            .insererEnDernier(b1, s)
            .inserer(b2, DansConteneur(b1.uuid))
            .inserer(b3, DansConteneur(b2.uuid));
        final copie = def.sections.single.copierAvecNouveauxIds(id);
        final importe = TemplateDefinition(sections: [copie]);
        expect(importe.noeuds.length, def.noeuds.length);
        // Le bloc le plus profond reste au niveau 3.
        final profond = importe.noeuds.last.element;
        expect(importe.niveauConteneur(profond.uuid), 3);
      });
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

    test('blocs imbriqués jusqu\'à 4 niveaux, refus au-delà (R2.7)', () {
      var def = TemplateDefinition.nouveau(genererId: id);
      final s = def.sections.single.uuid;
      final b1 = BlocModele.nouveau(genererId: id);
      final b2 = BlocModele.nouveau(genererId: id);
      final b3 = BlocModele.nouveau(genererId: id);
      final b4 = BlocModele.nouveau(genererId: id);
      def = def
          .insererEnDernier(b1, s)
          .inserer(b2, DansConteneur(b1.uuid))
          .inserer(b3, DansConteneur(b2.uuid))
          .inserer(b4, DansConteneur(b3.uuid));
      expect(def.niveauConteneur(b2.uuid), 2);
      expect(def.niveauConteneur(b3.uuid), 3);
      expect(def.niveauConteneur(b4.uuid), 4);
      expect(def.problemes().where((p) => p.contains('niveaux')), isEmpty);

      // Un tableau compte comme un bloc : admis au niveau 4…
      expect(
          def.verifierInsertion(
              TableauModele.nouveau(genererId: id), DansConteneur(b3.uuid)),
          isNull);

      // …mais aucun bloc (titré ou tableau) au 5e niveau.
      final b5 = BlocModele.nouveau(genererId: id);
      expect(def.verifierInsertion(b5, DansConteneur(b4.uuid)),
          RefusInsertion.profondeurMax);
      expect(
          def.verifierInsertion(
              TableauModele.nouveau(genererId: id), DansConteneur(b4.uuid)),
          RefusInsertion.profondeurMax);
      expect(
          def.verifierInsertion(
              ColonnesModele.nouveau(genererId: id), DansConteneur(b4.uuid)),
          RefusInsertion.profondeurMax);
      expect(() => def.inserer(b5, DansConteneur(b4.uuid)),
          throwsA(isA<InsertionInvalideException>()));
      // Un champ reste admis dans un bloc de niveau 4.
      expect(
          def.verifierInsertion(champ(TypeChamp.mesure), DansConteneur(b4.uuid)),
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
      def = def.inserer(
          BlocModele.nouveau(genererId: id),
          DansConteneur(((def.trouver(b.uuid) as BlocModele).elements.single
                  as BlocModele)
              .elements
              .single
              .uuid));
      // b a une hauteur de 4 : il ne peut pas entrer dans `hote` (niveau 1).
      expect(def.trouver(b.uuid)!.hauteurBlocs, 4);
      expect(def.verifierInsertion(def.trouver(b.uuid)!, DansConteneur(hote.uuid)),
          RefusInsertion.profondeurMax);
    });

    test('colonnes titrées : attributs désactivé / invisible PDF (R2.43)', () {
      final nu = ColonnesModele.nouveau(genererId: id);
      // Sans titre : mise en page pure, aucun attribut.
      expect(nu.attributsApplicables, isEmpty);
      expect(nu.avecAttribut(Attribut.desactive, true).attributs.desactive,
          isFalse);

      final titre = nu.copyWith(titre: 'Genou');
      expect(titre.attributsApplicables,
          [Attribut.desactive, Attribut.invisiblePdf]);
      final actif = titre.avecAttribut(Attribut.invisiblePdf, true)
          as ColonnesModele;
      expect(actif.attributs.invisiblePdf, isTrue);
      expect(actif.attributsActifs, [Attribut.invisiblePdf]);
      // memo / suivi ne s'appliquent pas à un bloc.
      expect(actif.avecAttribut(Attribut.memo, true), same(actif));

      // JSON : aller-retour, et sans attribut le JSON d'origine est conservé.
      final relu = ColonnesModele.fromJson(
          Map<String, dynamic>.from(jsonDecode(jsonEncode(actif.toJson())) as Map));
      expect(relu.attributs.invisiblePdf, isTrue);
      expect(titre.toJson().containsKey('attributs'), isFalse);

      // Titre retiré : attributs hors vigueur, conservés pour un retour.
      final sansTitre = actif.copyWith(titre: '');
      expect(sansTitre.attributs.invisiblePdf, isFalse);
      expect(sansTitre.copyWith(titre: 'Genou').attributs.invisiblePdf, isTrue);
    });

    test('texte long : taille et auto-grandissement', () {
      ChampModele texte(Map<String, Object?> params) => ChampModele(
          uuid: 't', type: TypeChamp.texteLong, libelle: 'N', params: params);
      // Jamais réglé : comportement d'origine (2 lignes, jusqu'à 4).
      expect(texte({}).dimensionTexteLong, (min: 2, max: 4));
      // Taille fixe : le défilement prend le relais.
      expect(texte({'lignes': 6}).dimensionTexteLong, (min: 6, max: 6));
      // Auto-grandissement : part de N lignes, sans limite.
      expect(texte({'lignes': 3, 'autoGrandissement': true}).dimensionTexteLong,
          (min: 3, max: null));
      // Valeur hors bornes ramenée dans [2 ; 20].
      expect(texte({'lignes': 99}).lignesTexte, ChampModele.lignesTexteMax);
      expect(texte({'lignes': 0}).lignesTexte, ChampModele.lignesTexteMin);
    });

    test('aide à la saisie rapide : textes lus, types et cas vides', () {
      ChampModele champ(TypeChamp type, Map<String, Object?> params) =>
          ChampModele(uuid: 'a', type: type, libelle: 'N', params: params);
      final avec = {
        'aideSaisie': true,
        'aideSaisieTextes': [' Douleur ', '', 'au repos', 3],
      };
      // Textes nettoyés (espaces, lignes vides, valeurs non texte), dans l'ordre.
      expect(champ(TypeChamp.texteCourt, avec).textesAideSaisie,
          ['Douleur', 'au repos']);
      expect(champ(TypeChamp.texteLong, avec).aideSaisie, isTrue);
      // Option décochée, sans texte, ou type non concerné : inactive.
      expect(
          champ(TypeChamp.texteCourt,
              {'aideSaisieTextes': ['A']}).aideSaisie,
          isFalse);
      expect(
          champ(TypeChamp.texteCourt,
              {'aideSaisie': true, 'aideSaisieTextes': <String>[]}).aideSaisie,
          isFalse);
      expect(champ(TypeChamp.mesure, avec).aideSaisie, isFalse);
      expect(champ(TypeChamp.texteCourt, const {}).textesAideSaisie, isEmpty);
    });

    test('mesure : champ de précision', () {
      final m = ChampModele(
          uuid: 'm',
          type: TypeChamp.mesure,
          libelle: 'EVA',
          params: const {'precision': true});
      expect(m.precision, isTrue);
      expect(ChampModele.nouveau(TypeChamp.mesure, genererId: id).precision,
          isFalse);
    });

    test('tableau : un champ par case, jamais de bloc ni de texte (R2.8)', () {
      var def = TemplateDefinition.nouveau(genererId: id);
      final s = def.sections.single.uuid;
      final t = TableauModele.nouveau(genererId: id);
      def = def.insererEnDernier(t, s);
      final dest = DansCase(t.uuid, ligne: 0, colonne: 1);

      // Bloc refusé en case ; texte fixe admis ; type non admis signalé (R2.36).
      expect(def.verifierInsertion(BlocModele.nouveau(genererId: id), dest),
          RefusInsertion.horsChampDansCase);
      expect(def.verifierInsertion(TexteModele.nouveau(genererId: id), dest),
          isNull);
      expect(def.verifierInsertion(champ(TypeChamp.texteLong), dest),
          RefusInsertion.typeNonAdmisEnCase);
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
      expect(grand.nbLignes, 3);
      expect(grand.nbColonnes, 3);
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
          // Mesure admise en case ; body chart refusé en case (R2.36) → section.
          .inserer(champ(TypeChamp.mesure), DansCase(t.uuid, ligne: 0, colonne: 0))
          .insererEnDernier(champ(TypeChamp.bodyChart, {'fondUuid': 'fd-1'}), s)
          .insererEnDernier(champ(TypeChamp.score, {'scoreUuid': 'sc-2'}), s);
      expect(def.scoresReferences, {'sc-1', 'sc-2'});
      expect(def.fondsReferences, {'fd-1'});
    });

    test('problèmes signalés (sauvegarde autorisée mais avertie)', () {
      var def = TemplateDefinition.nouveau(genererId: id);
      // Une section vide n'est pas un problème.
      expect(def.problemes(), isEmpty);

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

  group('attributs applicables', () {
    test('texte : invisible PDF seul ; anciennes clés style / désactivé '
        'ignorées', () {
      final t = TexteModele.fromJson({
        'kind': 'texte',
        'uuid': 't',
        'contenu': 'Consigne',
        'style': 'titre',
        'attributs': {'desactive': true, 'invisiblePdf': true},
      });
      expect(t.attributsApplicables, [Attribut.invisiblePdf]);
      expect(t.attributs.desactive, isFalse);
      expect(t.invisiblePdf, isTrue);
      expect(t.toJson().containsKey('style'), isFalse);
      // Un attribut non applicable est sans effet.
      expect(t.avecAttribut(Attribut.desactive, true).attributs.desactive,
          isFalse);
    });

    test('bloc titré : ni mémo ni suivi ; ancien JSON nettoyé à la lecture',
        () {
      final bloc = BlocModele.nouveau(genererId: id);
      expect(bloc.attributsApplicables,
          [Attribut.desactive, Attribut.invisiblePdf]);
      // Sans effet s'il ne s'applique pas.
      expect(bloc.avecAttribut(Attribut.memo, true).attributs.memo, isFalse);

      final ancien = BlocModele.fromJson({
        'kind': 'bloc',
        'uuid': 'b',
        'titre': 'Épaule',
        'attributs': {
          'desactive': true,
          'invisiblePdf': false,
          'memo': true,
          'suivi': true,
        },
        'elements': <Object>[],
      });
      expect(ancien.attributs.memo, isFalse);
      expect(ancien.attributs.suivi, isFalse);
      expect(ancien.attributs.desactive, isTrue);
      expect(ancien.attributsActifs, [Attribut.desactive]);
    });

    test('tableau : désactivé, invisible PDF, mémo', () {
      expect(TableauModele.nouveau(genererId: id).attributsApplicables,
          [Attribut.desactive, Attribut.invisiblePdf, Attribut.memo]);
    });

    test('champ : suivi réservé aux valeurs chiffrées', () {
      expect(champ(TypeChamp.mesure).attributsApplicables,
          contains(Attribut.suivi));
      expect(champ(TypeChamp.texteCourt).attributsApplicables,
          isNot(contains(Attribut.suivi)));

      final c = champ(TypeChamp.mesure).avecAttribut(Attribut.memo, true);
      expect(c.attributs.memo, isTrue);
      expect((c as ChampModele).type, TypeChamp.mesure);
    });
  });

  group('champs à choix (R2.23)', () {
    test('un nouveau champ à choix : libellé « Choix », deux options', () {
      for (final t in TypeChamp.typesChoix) {
        expect(champ(t).libelle, 'Choix');
        expect(champ(t).options.map((o) => o.libelle),
            ['Option 1', 'Option 2']);
      }
      expect(champ(TypeChamp.mesure).libelle, 'Mesure');
      expect(champ(TypeChamp.mesure).params, isEmpty);
    });

    test('conversion de type : même uuid, libellé, options, attributs', () {
      final liste = champ(TypeChamp.listeDeroulante).copyWith(
        libelle: 'Douleur',
        attributs: const AttributsModele(memo: true),
      );
      final radio = liste.copyWith(type: TypeChamp.choixUnique);
      expect(radio.uuid, liste.uuid);
      expect(radio.type, TypeChamp.choixUnique);
      expect(radio.libelle, 'Douleur');
      expect(radio.options.map((o) => o.libelle), ['Option 1', 'Option 2']);
      expect(radio.attributs.memo, isTrue);

      // Remplacement dans l'arbre par uuid (« Modifier » de l'éditeur).
      var def = TemplateDefinition.nouveau(genererId: id);
      def = def.insererEnDernier(liste, def.sections.single.uuid);
      def = def.remplacer(radio);
      expect((def.trouver(liste.uuid) as ChampModele).type,
          TypeChamp.choixUnique);
    });

    test('paramètres typés relus depuis le JSON', () {
      ChampModele lire(String type, Map<String, Object?> params) =>
          ChampModele.fromJson({
            'kind': 'champ',
            'uuid': 'c',
            'type': type,
            'libelle': 'Signes',
            'params': params,
          });
      final params = {
        'options': [
          {'libelle': 'Rougeur'},
          'Œdème', // forme courte tolérée
        ],
        'precision': true,
        'compact': true,
        'texteEditable': true,
        'unite': ' ',
      };

      final multiple = lire('choixMultiple', params);
      expect(multiple.options.map((o) => o.libelle), ['Rougeur', 'Œdème']);
      expect(multiple.precision, isTrue); // une précision par option cochée
      expect(multiple.compact, isTrue);
      expect(multiple.unite, isNull); // unité blanche = pas d'unité

      // Réglages sans effet hors des types concernés.
      final liste = lire('listeDeroulante', params);
      expect(liste.texteEditable, isTrue);
      expect(liste.compact, isFalse); // pas de compact pour une liste
      expect(liste.precision, isFalse);
      expect(const OptionChamp(libelle: 'A').toJson(), {'libelle': 'A'});
    });

    test('compact : options d\'un seul mot exigées', () {
      var def = TemplateDefinition.nouveau(genererId: id);
      def = def.insererEnDernier(
          champ(TypeChamp.choixUnique, {
            'compact': true,
            'options': [
              {'libelle': 'Droite'},
              {'libelle': 'Les deux'},
            ],
          }),
          def.sections.single.uuid);
      expect(def.problemes().any((m) => m.contains('compact')), isTrue);
    });

    test('champ à choix sans option signalé', () {
      var def = TemplateDefinition.nouveau(genererId: id);
      def = def.insererEnDernier(
          champ(TypeChamp.choixUnique, {'options': <Object>[]}),
          def.sections.single.uuid);
      expect(def.problemes().any((m) => m.contains('aucune option')), isTrue);
    });
  });

  group('tableau (6.6a)', () {
    test('types admis en case : champ admis / texte fixe ; refus sinon', () {
      var def = TemplateDefinition.nouveau(genererId: id);
      final s = def.sections.single.uuid;
      final t = TableauModele.nouveau(genererId: id);
      def = def.insererEnDernier(t, s);
      final c = DansCase(t.uuid, ligne: 0, colonne: 0);

      expect(def.verifierInsertion(champ(TypeChamp.echelle), c), isNull);
      expect(def.verifierInsertion(TexteModele.nouveau(genererId: id), c), isNull);
      expect(def.verifierInsertion(champ(TypeChamp.photo), c),
          RefusInsertion.typeNonAdmisEnCase);
      expect(def.verifierInsertion(champ(TypeChamp.score), c),
          RefusInsertion.typeNonAdmisEnCase);
      expect(def.verifierInsertion(BlocModele.nouveau(genererId: id), c),
          RefusInsertion.horsChampDansCase);
    });

    test('dupliquer une case place la copie après le tableau', () {
      var def = TemplateDefinition.nouveau(genererId: id);
      final s = def.sections.single.uuid;
      final t = TableauModele.nouveau(genererId: id);
      final a = champ(TypeChamp.mesure);
      def = def
          .insererEnDernier(t, s)
          .inserer(a, DansCase(t.uuid, ligne: 0, colonne: 0));
      def = def.dupliquer(a.uuid);
      final elems = def.sections.single.elements;
      // Tableau puis la copie du champ, au premier niveau de la section.
      expect(elems, hasLength(2));
      expect(elems[0], isA<TableauModele>());
      expect(elems[1], isA<ChampModele>());
      expect(elems[1].uuid, isNot(a.uuid));
    });

    test('échange de deux cases', () {
      var def = TemplateDefinition.nouveau(genererId: id);
      final s = def.sections.single.uuid;
      final t = TableauModele.nouveau(genererId: id);
      final a = champ(TypeChamp.mesure);
      final b = champ(TypeChamp.texteCourt);
      def = def
          .insererEnDernier(t, s)
          .inserer(a, DansCase(t.uuid, ligne: 0, colonne: 0))
          .inserer(b, DansCase(t.uuid, ligne: 1, colonne: 1));
      def = def.echanger(
        DansCase(t.uuid, ligne: 0, colonne: 0),
        DansCase(t.uuid, ligne: 1, colonne: 1),
      );
      final tab = def.trouver(t.uuid) as TableauModele;
      expect(tab.cases[0][0]!.uuid, b.uuid);
      expect(tab.cases[1][1]!.uuid, a.uuid);
    });
  });

  group('colonnes (6.6b)', () {
    test('bloc colonnes : pas d\'attribut, admet champs et textes, pas de bloc',
        () {
      final col = ColonnesModele.nouveau(genererId: id);
      expect(col.nbColonnes, 2);
      expect(col.attributsApplicables, isEmpty);

      var def = TemplateDefinition.nouveau(genererId: id);
      final s = def.sections.single.uuid;
      def = def.insererEnDernier(col, s);
      final dest = DansColonne(col.uuid, colonne: 0);

      expect(def.verifierInsertion(champ(TypeChamp.score), dest), isNull);
      // Un bloc titré est admis ; ni tableau ni autre bloc colonnes.
      expect(def.verifierInsertion(BlocModele.nouveau(genererId: id), dest),
          isNull);
      expect(
          def.verifierInsertion(TableauModele.nouveau(genererId: id), dest),
          RefusInsertion.horsChampDansColonne);
      expect(
          def.verifierInsertion(ColonnesModele.nouveau(genererId: id), dest),
          RefusInsertion.horsChampDansColonne);
    });

    test('bloc titré dans une colonne : niveaux, contenu, déplacement', () {
      var def = TemplateDefinition.nouveau(genererId: id);
      final s = def.sections.single.uuid;
      final col = ColonnesModele.nouveau(genererId: id);
      final bloc = BlocModele.nouveau(genererId: id);
      final a = champ(TypeChamp.mesure);
      def = def
          .insererEnDernier(col, s)
          .inserer(bloc, DansColonne(col.uuid, colonne: 1))
          .inserer(a, DansConteneur(bloc.uuid));

      // Colonnes = niveau 1, bloc dans la colonne = niveau 2.
      expect(def.niveauConteneur(col.uuid), 1);
      expect(def.niveauConteneur(bloc.uuid), 2);
      expect(def.noeud(a.uuid)!.conteneurUuid, bloc.uuid);
      expect(def.problemes().where((p) => p.contains('niveaux')), isEmpty);

      // La profondeur compte : des blocs imbriqués jusqu'au niveau 4, pas au-delà.
      final b3 = BlocModele.nouveau(genererId: id);
      final b4 = BlocModele.nouveau(genererId: id);
      def = def
          .inserer(b3, DansConteneur(bloc.uuid))
          .inserer(b4, DansConteneur(b3.uuid));
      expect(def.niveauConteneur(b4.uuid), 4);
      expect(
          def.verifierInsertion(
              BlocModele.nouveau(genererId: id), DansConteneur(b4.uuid)),
          RefusInsertion.profondeurMax);
      // Un bloc de hauteur 3 ne tient pas dans une colonne de niveau 2.
      final profond = BlocModele(uuid: 'p', elements: [
        BlocModele(uuid: 'p2', elements: [BlocModele(uuid: 'p3')]),
      ]);
      final colImbriquee = ColonnesModele.nouveau(genererId: id);
      def = def.inserer(colImbriquee, DansConteneur(bloc.uuid));
      expect(
          def.verifierInsertion(
              profond, DansColonne(colImbriquee.uuid, colonne: 0)),
          RefusInsertion.profondeurMax);

      // Le bloc de la colonne se déplace (ici, vers l'autre colonne) et se
      // duplique dans la même colonne, avec son contenu.
      def = def.deplacer(bloc.uuid, DansColonne(col.uuid, colonne: 0));
      expect((def.trouver(col.uuid) as ColonnesModele).colonnes[0].single.uuid,
          bloc.uuid);
      def = def.dupliquer(bloc.uuid, genererId: id);
      final colonne0 = (def.trouver(col.uuid) as ColonnesModele).colonnes[0];
      expect(colonne0, hasLength(2));
      expect((colonne0[1] as BlocModele).elements, isNotEmpty);
    });

    test('dupliquer un champ de colonne : copie dans la même colonne', () {
      var def = TemplateDefinition.nouveau(genererId: id);
      final s = def.sections.single.uuid;
      final col = ColonnesModele.nouveau(genererId: id);
      final a = champ(TypeChamp.mesure);
      def = def
          .insererEnDernier(col, s)
          .inserer(a, DansColonne(col.uuid, colonne: 1));
      def = def.dupliquer(a.uuid);
      final c = def.trouver(col.uuid) as ColonnesModele;
      expect(c.colonnes[1], hasLength(2));
      expect(c.colonnes[1][0].uuid, a.uuid);
      expect(c.colonnes[1][1].uuid, isNot(a.uuid));
    });

    test('déplacement entre deux éléments dans une colonne', () {
      var def = TemplateDefinition.nouveau(genererId: id);
      final s = def.sections.single.uuid;
      final col = ColonnesModele.nouveau(genererId: id);
      final a = champ(TypeChamp.mesure);
      final b = champ(TypeChamp.texteCourt);
      final c = champ(TypeChamp.texteLong);
      def = def
          .insererEnDernier(col, s)
          .inserer(a, DansColonne(col.uuid, colonne: 0))
          .inserer(b, DansColonne(col.uuid, colonne: 0))
          .inserer(c, DansColonne(col.uuid, colonne: 0));
      // a (index 0) déplacé entre b et c : indicateur à l'index 2 avant retrait.
      def = def.deplacer(a.uuid, DansColonne(col.uuid, colonne: 0, index: 2));
      final cols = (def.trouver(col.uuid) as ColonnesModele).colonnes[0];
      expect(cols.map((e) => e.uuid), [b.uuid, a.uuid, c.uuid]);
    });

    test('réduction du nombre de colonnes : report sans perte', () {
      final a = champ(TypeChamp.mesure);
      final b = champ(TypeChamp.texteCourt);
      var col = ColonnesModele.nouveau(genererId: id, nb: 3);
      col = col.copyWith(colonnes: [
        [a],
        const [],
        [b],
      ]);
      final reduit = col.avecNbColonnes(2);
      expect(reduit.nbColonnes, 2);
      // La 3e colonne (b) est reportée en fin de la dernière conservée.
      expect(reduit.colonnes[1].map((e) => e.uuid), [b.uuid]);
    });
  });
}
