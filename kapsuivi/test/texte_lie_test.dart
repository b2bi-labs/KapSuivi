// Texte fixe lié à un champ, bloc ou tableau de sa section : la visibilité au
// PDF suit la cible (désactivée, invisible PDF, non exportée car vide).
import 'dart:convert';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kapsuivi/core/database/app_database.dart';
import 'package:kapsuivi/features/bilan/data/export/export_bilan_pdf.dart';
import 'package:kapsuivi/features/bilan/data/models/agencement_bilan.dart';
import 'package:kapsuivi/features/bilan/data/models/instanciation.dart';
import 'package:kapsuivi/features/bilan/data/models/template_definition.dart';
import 'package:kapsuivi/features/bilan/data/models/valeur_champ.dart';
import 'package:kapsuivi/features/bilan/data/repositories/bilan_repository.dart';
import 'package:kapsuivi/features/bilan/data/repositories/template_repository.dart';

ChampModele _champ(String uuid, String lib) =>
    ChampModele(uuid: uuid, type: TypeChamp.texteCourt, libelle: lib);

/// Générateur d'uuid déterministe : n1, n2…
GenerateurId _ids([String prefixe = 'n']) {
  var i = 0;
  return () => '$prefixe${++i}';
}

TemplateDefinition _modele() => TemplateDefinition(sections: [
      SectionModele(uuid: 's1', titre: 'S1', elements: [
        _champ('c1', 'A'),
        const TexteModele(uuid: 't1', contenu: 'Lie', lieA: 'c1'),
        BlocModele(uuid: 'b1', titre: 'B', elements: [_champ('c2', 'D')]),
      ]),
      SectionModele(uuid: 's2', titre: 'S2', elements: [
        _champ('c3', 'E'),
      ]),
    ]);

void main() {
  group('modèle', () {
    test('lieA : relu, écrit seulement s\'il est renseigné', () {
      final d = _modele();
      final json = jsonDecode(d.encode()) as Map;
      final textes = (json['sections'][0]['elements'] as List)
          .where((e) => e['kind'] == 'texte');
      expect(textes.single['lieA'], 'c1');
      expect(TemplateDefinition.decode(d.encode()).trouver('t1'),
          isA<TexteModele>().having((t) => t.lieA, 'lieA', 'c1'));

      // Texte non lié : JSON inchangé (pas de clé `lieA`).
      expect(const TexteModele(uuid: 'x', contenu: 'a').toJson(),
          isNot(contains('lieA')));
      // Ancien JSON sans `lieA`.
      expect(
          TexteModele.fromJson({'kind': 'texte', 'uuid': 'x', 'contenu': 'a'})
              .lieA,
          isNull);
    });

    test('lié : plus aucun attribut applicable, la bascule est sans effet', () {
      final t = _modele().trouver('t1')!;
      expect(t.attributsApplicables, isEmpty);
      expect((t.avecAttribut(Attribut.invisiblePdf, true) as TexteModele)
          .invisiblePdf, isFalse);
      // Sans lien : l'attribut se gère comme avant.
      final libre = (t as TexteModele).copyWith(lieA: null);
      expect(libre.attributsApplicables, [Attribut.invisiblePdf]);
      expect((libre.avecAttribut(Attribut.invisiblePdf, true) as TexteModele)
          .invisiblePdf, isTrue);
    });

    test('cibles : champs, blocs et tableaux de la même section seulement', () {
      final d = TemplateDefinition(sections: [
        SectionModele(uuid: 's1', titre: 'S1', elements: [
          _champ('c1', 'A'),
          const TexteModele(uuid: 't1', contenu: 'T'),
          const TexteModele(uuid: 't2', contenu: 'T2'),
          BlocModele(uuid: 'b1', titre: 'B', elements: [_champ('c2', 'D')]),
          const TableauModele(uuid: 'tb', titre: 'Tab', cases: [
            [null],
          ]),
          ColonnesModele(uuid: 'co', colonnes: [
            [_champ('c4', 'F')],
            const [],
          ]),
        ]),
        SectionModele(uuid: 's2', titre: 'S2', elements: [_champ('c3', 'E')]),
      ]);
      expect(d.ciblesDeLien('t1').map((n) => n.element.uuid),
          ['c1', 'b1', 'c2', 'tb', 'c4']);
    });

    test('supprimer la cible retire le lien ; le texte reprend son attribut',
        () {
      final d = _modele().supprimer('c1');
      expect((d.trouver('t1') as TexteModele).lieA, isNull);
      // Supprimer le bloc d'un champ lié à l'intérieur : idem.
      final d2 = TemplateDefinition(sections: [
        SectionModele(uuid: 's1', titre: 'S1', elements: [
          BlocModele(uuid: 'b1', titre: 'B', elements: [_champ('c2', 'D')]),
          const TexteModele(uuid: 't1', contenu: 'T', lieA: 'c2'),
        ]),
      ]).supprimer('b1');
      expect((d2.trouver('t1') as TexteModele).lieA, isNull);
    });

    test('déplacer : le lien survit dans la section, est retiré hors section',
        () {
      final dans = _modele().deplacer('c1', const DansConteneur('b1'));
      expect((dans.trouver('t1') as TexteModele).lieA, 'c1');

      final hors = _modele().deplacer('c1', const DansConteneur('s2'));
      expect((hors.trouver('t1') as TexteModele).lieA, isNull);

      final texteHors = _modele().deplacer('t1', const DansConteneur('s2'));
      expect((texteHors.trouver('t1') as TexteModele).lieA, isNull);
    });

    test('modifier le champ lié ne rompt pas le lien', () {
      final d = _modele();
      final c = d.trouver('c1') as ChampModele;
      final apres = d.remplacer(c.copyWith(libelle: 'Autre'));
      expect((apres.trouver('t1') as TexteModele).lieA, 'c1');
    });

    test('dupliquer : texte seul → même cible ; bloc → cible copiée', () {
      final seul = _modele().dupliquer('t1', genererId: _ids());
      final copie = seul.noeuds
          .map((n) => n.element)
          .whereType<TexteModele>()
          .firstWhere((t) => t.uuid != 't1');
      expect(copie.lieA, 'c1');

      final d = TemplateDefinition(sections: [
        SectionModele(uuid: 's1', titre: 'S1', elements: [
          BlocModele(uuid: 'b1', titre: 'B', elements: [
            _champ('c2', 'D'),
            const TexteModele(uuid: 't1', contenu: 'T', lieA: 'c2'),
          ]),
        ]),
      ]);
      final bloc = d.dupliquer('b1', genererId: _ids());
      final nouveau = bloc.sections.single.elements[1] as BlocModele;
      final champ = nouveau.elements[0] as ChampModele;
      final texte = nouveau.elements[1] as TexteModele;
      expect(champ.uuid, isNot('c2'));
      expect(texte.lieA, champ.uuid);
    });

    test('copie de section (import) : lien interne suivi, extérieur retiré', () {
      final s = SectionModele(uuid: 's1', titre: 'S', elements: [
        _champ('c1', 'A'),
        const TexteModele(uuid: 't1', contenu: 'T', lieA: 'c1'),
        const TexteModele(uuid: 't2', contenu: 'T2', lieA: 'absent'),
      ]);
      final copie = s.copierAvecNouveauxIds(_ids());
      final champ = copie.elements[0] as ChampModele;
      expect((copie.elements[1] as TexteModele).lieA, champ.uuid);

      final d = const TemplateDefinition(sections: [])
          .copyWith(sections: [_modele().sections.first])
          .ajouterSections([copie]);
      final importee = d.sections.last;
      expect((importee.elements[1] as TexteModele).lieA, champ.uuid);
      expect((importee.elements[2] as TexteModele).lieA, isNull);
    });
  });

  group('agencement', () {
    test('instancier : le lien pointe l\'uuid d\'agencement de la cible', () {
      final r = instancier(_modele().sections,
          genererId: _ids());
      final ag = AgencementBilan(sections: r.sections);
      final texte =
          ag.parcourir().map((n) => n.element).whereType<TexteBilan>().single;
      final cible = ag.element(texte.lieA!);
      expect(cible, isA<ChampBilan>());
      expect(cible!.uuid, isNot('c1'));
    });

    test('instancier une section sans la cible : lien retiré', () {
      final r = instancier([
        SectionModele(uuid: 's', titre: 'S', elements: const [
          TexteModele(uuid: 't', contenu: 'T', lieA: 'ailleurs'),
        ]),
      ], genererId: _ids());
      final t = r.sections.single.elements.single as TexteBilan;
      expect(t.lieA, isNull);
    });

    test('JSON et copie de bilan', () {
      final ag = AgencementBilan(
          sections: instancier(_modele().sections, genererId: _ids())
              .sections);
      final relu = AgencementBilan.decode(ag.encode());
      final t = relu.parcourir().map((n) => n.element).whereType<TexteBilan>()
          .single;
      expect(t.lieA, isNotNull);

      final copie = ag.copierAvecNouveauxIds(_ids('copie'));
      final tc = copie.parcourir().map((n) => n.element)
          .whereType<TexteBilan>().single;
      expect(tc.lieA, isNot(t.lieA));
      expect(copie.element(tc.lieA!), isA<ChampBilan>());

      // Lié : l'attribut ne se bascule plus sur le texte.
      final apres = copie.avecAttribut(tc.uuid, Attribut.invisiblePdf, true);
      expect(
          apres.parcourir().map((n) => n.element).whereType<TexteBilan>()
              .single.invisiblePdf,
          isFalse);
    });
  });

  group('PDF', () {
    late AppDatabase db;
    late BilanRepository repo;
    late String bilan;
    late Map<String, String> lignees; // libellé → ligneeUuid

    setUp(() async {
      db = AppDatabase(NativeDatabase.memory());
      repo = BilanRepository(db);
      await db.customStatement(
          "INSERT INTO patients (uuid, nom, prenom, date_naissance, date_creation, date_mise_a_jour) "
          "VALUES ('p1', 'DUPONT', 'Jean', 0, 0, 0)");
      await db.into(db.traitements).insert(TraitementsCompanion.insert(
            uuid: 't1',
            patientUuid: 'p1',
            titre: 'Lombalgie',
            dateDebut: DateTime(2026, 1, 1),
            dateCreation: DateTime(2026, 1, 1),
            dateMiseAJour: DateTime(2026, 1, 1),
          ));
      final modeles = TemplateRepository(db);
      final tpl = await modeles.creer('Liens');
      await modeles.enregistrer(
        tpl,
        nom: 'Liens',
        definition: TemplateDefinition(sections: [
          SectionModele(uuid: 's1', titre: 'Section', elements: [
            _champ('c1', 'ChampA'),
            const TexteModele(uuid: 't1', contenu: 'TexteLieChamp', lieA: 'c1'),
            const TexteModele(
                uuid: 't2',
                contenu: 'TexteLieInvisible',
                invisiblePdf: true,
                lieA: 'c1'),
            const TexteModele(uuid: 't3', contenu: 'TexteLibre'),
            BlocModele(uuid: 'b1', titre: 'BlocB', elements: [
              _champ('c2', 'ChampB'),
            ]),
            const TexteModele(uuid: 't4', contenu: 'TexteLieBloc', lieA: 'b1'),
            const TableauModele(uuid: 'tb', titre: 'Tab', cases: [
              [TexteModele(uuid: 't5', contenu: 'TexteEnCase', lieA: 'c1'), null],
            ]),
          ]),
        ]),
      );
      bilan =
          await repo.creerDepuisModele(traitementUuid: 't1', templateUuid: tpl);
      final charge = (await repo.charger(bilan))!;
      lignees = {
        for (final d in charge.definitions.values) d.libelle: d.ligneeUuid,
      };
    });

    tearDown(() => db.close());

    /// PDF du bilan après [maj] (attributs, valeurs) ; texte brut du flux.
    Future<String> generer({
      bool ignorer = false,
      bool champAPlein = true,
      Future<AgencementBilan> Function(AgencementBilan ag)? maj,
    }) async {
      var charge = (await repo.charger(bilan))!;
      var ag = charge.agencement;
      if (maj != null) ag = await maj(ag);
      await repo.appliquer(
        bilan,
        LotBilan(agencement: ag, valeurs: {
          if (champAPlein) lignees['ChampA']!: const ValeurTexte('ValA'),
        }),
      );
      charge = (await repo.charger(bilan))!;
      final traitement = await db.select(db.traitements).getSingle();
      final patient = await db.select(db.patients).getSingle();
      final octets = await genererBilanPdf(
        ContexteExportPdf(
          patient: patient,
          traitement: traitement,
          charge: charge,
          ignorerChampsVides: ignorer,
          lireMedia: (_) async => null,
          aplatirBodyChart: (_, _) async => null,
        ),
        compresser: false,
      );
      return latin1.decode(octets);
    }

    ChampBilan champ(AgencementBilan ag, String lib) => ag
        .parcourir()
        .map((n) => n.element)
        .whereType<ChampBilan>()
        .firstWhere((e) => e.ligneeUuid == lignees[lib]);

    BlocBilan bloc(AgencementBilan ag) =>
        ag.parcourir().map((n) => n.element).whereType<BlocBilan>().single;

    const lies = ['TexteLieChamp', 'TexteLieInvisible', 'TexteEnCase'];

    test('cible exportée : textes liés imprimés (leur attribut propre est '
        'ignoré), texte libre inchangé', () async {
      final pdf = await generer();
      for (final t in [...lies, 'TexteLibre', 'TexteLieBloc']) {
        expect(pdf, contains(t), reason: t);
      }
    });

    test('cible invisible PDF : textes liés absents', () async {
      final pdf = await generer(
          maj: (ag) async => ag.avecAttribut(
              champ(ag, 'ChampA').uuid, Attribut.invisiblePdf, true));
      for (final t in lies) {
        expect(pdf, isNot(contains(t)), reason: t);
      }
      expect(pdf, contains('TexteLibre'));
      expect(pdf, contains('TexteLieBloc'));
    });

    test('cible désactivée : textes liés absents', () async {
      final pdf = await generer(
          maj: (ag) async => ag.avecAttribut(
              champ(ag, 'ChampA').uuid, Attribut.desactive, true));
      for (final t in lies) {
        expect(pdf, isNot(contains(t)), reason: t);
      }
      expect(pdf, contains('TexteLibre'));
    });

    test('cible vide non exportée : textes liés absents ; exportée (« — ») : '
        'présents', () async {
      final avec = await generer(champAPlein: false);
      for (final t in lies) {
        expect(avec, contains(t), reason: t);
      }
      final sans = await generer(ignorer: true, champAPlein: false);
      for (final t in lies) {
        expect(sans, isNot(contains(t)), reason: t);
      }
      expect(sans, contains('TexteLibre'));
    });

    test('cible bloc : suit son invisibilité et son contenu vide', () async {
      // Bloc dont le seul champ est vide, option « ignorer » : texte absent.
      final vide = await generer(ignorer: true);
      expect(vide, isNot(contains('TexteLieBloc')));
      expect(vide, contains('TexteLieChamp'));

      // Bloc invisible PDF : texte absent même sans l'option.
      final invisible = await generer(
          maj: (ag) async =>
              ag.avecAttribut(bloc(ag).uuid, Attribut.invisiblePdf, true));
      expect(invisible, isNot(contains('TexteLieBloc')));
      expect(invisible, contains('TexteLieChamp'));
    });

    test('champ du bloc invisible : le bloc n\'a plus de contenu à exporter',
        () async {
      final pdf = await generer(
          ignorer: true,
          maj: (ag) async => ag.avecAttribut(
              champ(ag, 'ChampB').uuid, Attribut.invisiblePdf, true));
      expect(pdf, isNot(contains('TexteLieBloc')));
    });
  });
}
