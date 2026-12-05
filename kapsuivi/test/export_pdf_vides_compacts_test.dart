// Export PDF : éléments vides omis (bloc, tableau, section dont rien n'est
// exporté) et réponse des choix compacts sur la ligne du libellé.
import 'dart:convert';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kapsuivi/core/database/app_database.dart';
import 'package:kapsuivi/features/bilan/data/export/export_bilan_pdf.dart';
import 'package:kapsuivi/features/bilan/data/models/agencement_bilan.dart';
import 'package:kapsuivi/features/bilan/data/models/template_definition.dart';
import 'package:kapsuivi/features/bilan/data/models/valeur_champ.dart';
import 'package:kapsuivi/features/bilan/data/repositories/bilan_repository.dart';
import 'package:kapsuivi/features/bilan/data/repositories/template_repository.dart';

void main() {
  late AppDatabase db;
  late BilanRepository repo;
  late String bilan;
  late Map<String, String> lignees; // libellé → ligneeUuid

  ChampModele texte(String uuid, String lib) =>
      ChampModele(uuid: uuid, type: TypeChamp.texteCourt, libelle: lib);

  ChampModele choix(String uuid, String lib, TypeChamp type,
          {bool compact = false, List<String> options = const ['Oui', 'Non']}) =>
      ChampModele(uuid: uuid, type: type, libelle: lib, params: {
        'options': [for (final o in options) {'libelle': o}],
        if (compact) 'compact': true,
      });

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
    final tpl = await modeles.creer('Vides');
    await modeles.enregistrer(
      tpl,
      nom: 'Vides',
      definition: TemplateDefinition(sections: [
        SectionModele(uuid: 's1', titre: 'SectionPleine', elements: [
          texte('c1', 'ChampVisible'),
          // Bloc dont tous les champs sont masqués.
          BlocModele(uuid: 'b1', titre: 'BlocToutMasque', elements: [
            texte('c2', 'MasqueUn'),
            texte('c3', 'MasqueDeux'),
          ]),
          // Bloc ne contenant qu'un bloc vide (récursif).
          BlocModele(uuid: 'b2', titre: 'BlocExterieurVide', elements: [
            BlocModele(uuid: 'b3', titre: 'BlocInterieurVide', elements: [
              texte('c4', 'MasqueTrois'),
            ]),
          ]),
          // Bloc avec un champ exporté : conservé, avec son titre.
          BlocModele(uuid: 'b4', titre: 'BlocAvecContenu', elements: [
            texte('c5', 'ChampDansBloc'),
            texte('c6', 'MasqueQuatre'),
          ]),
          // Tableau dont toutes les cases sont vides : omis ; avec un texte
          // fixe dans une case : conservé.
          const TableauModele(uuid: 'tb1', titre: 'TableauVide', cases: [
            [null, null],
          ]),
          const TableauModele(uuid: 'tb2', titre: 'TableauNonVide', cases: [
            [TexteModele(uuid: 'tx', contenu: 'TexteDansCase'), null],
          ]),
        ]),
        // Section dont tout est masqué ou vide.
        SectionModele(uuid: 's2', titre: 'SectionToutMasquee', elements: [
          texte('c8', 'MasqueSix'),
          BlocModele(uuid: 'b5', titre: 'BlocDansSectionVide', elements: [
            texte('c9', 'MasqueSept'),
          ]),
        ]),
        SectionModele(uuid: 's3', titre: 'SectionCompacte', elements: [
          choix('c10', 'LibCompactUnique', TypeChamp.choixUnique,
              compact: true, options: ['Gauche', 'Droite']),
          choix('c11', 'LibCompactMultiple', TypeChamp.choixMultiple,
              compact: true, options: ['Lundi', 'Mardi', 'Mercredi']),
          choix('c12', 'LibCompactVide', TypeChamp.choixUnique, compact: true),
          choix('c13', 'LibChoixNormal', TypeChamp.choixUnique,
              options: ['Rouge', 'Vert']),
        ]),
      ]),
    );
    bilan =
        await repo.creerDepuisModele(traitementUuid: 't1', templateUuid: tpl);
    final charge = (await repo.charger(bilan))!;
    lignees = {
      for (final d in charge.definitions.values) d.libelle: d.ligneeUuid,
    };

    var ag = charge.agencement;
    ChampBilan champ(String lib) => ag
        .parcourir()
        .map((n) => n.element)
        .whereType<ChampBilan>()
        .firstWhere((e) => e.ligneeUuid == lignees[lib]);
    for (final lib in [
      'MasqueUn',
      'MasqueDeux',
      'MasqueTrois',
      'MasqueQuatre',
      'MasqueSix',
      'MasqueSept',
    ]) {
      ag = ag.avecAttribut(champ(lib).uuid, Attribut.invisiblePdf, true);
    }

    await repo.appliquer(
      bilan,
      LotBilan(agencement: ag, valeurs: {
        lignees['ChampVisible']!: const ValeurTexte('ValVisible'),
        lignees['ChampDansBloc']!: const ValeurTexte('ValDansBloc'),
        lignees['MasqueUn']!: const ValeurTexte('ValMasqueUn'),
        lignees['LibCompactUnique']!: const ValeurChoix(option: 1),
        lignees['LibCompactMultiple']!: ValeurChoixMultiple(
            [const OptionCochee(0), const OptionCochee(2)]),
        lignees['LibChoixNormal']!: const ValeurChoix(option: 0),
      }),
    );
  });

  tearDown(() => db.close());

  Future<String> generer({bool ignorerChampsVides = false}) async {
    final charge = (await repo.charger(bilan))!;
    final traitement = await db.select(db.traitements).getSingle();
    final patient = await db.select(db.patients).getSingle();
    final octets = await genererBilanPdf(
      ContexteExportPdf(
        patient: patient,
        traitement: traitement,
        charge: charge,
        ignorerChampsVides: ignorerChampsVides,
        lireMedia: (_) async => null,
        aplatirBodyChart: (_, _) async => null,
      ),
      compresser: false,
    );
    return latin1.decode(octets);
  }

  test('ignorer les champs vides : champs sans valeur omis, le reste gardé',
      () async {
    final avec = await generer();
    expect(avec, contains('LibCompactVide')); // exporté (« — ») par défaut

    final sans = await generer(ignorerChampsVides: true);
    expect(sans, isNot(contains('LibCompactVide')));
    for (final present in [
      'ChampVisible',
      'ChampDansBloc',
      'BlocAvecContenu',
      'LibCompactUnique',
      'LibChoixNormal',
      'TexteDansCase', // texte fixe : toujours exporté
    ]) {
      expect(sans, contains(present), reason: present);
    }
  });

  test('blocs, tableaux et sections sans contenu exporté sont omis', () async {
    final pdf = await generer();

    // Conservés.
    for (final present in [
      'SectionPleine',
      'ChampVisible',
      'BlocAvecContenu',
      'ChampDansBloc',
      'TableauNonVide',
      'TexteDansCase',
      'SectionCompacte',
    ]) {
      expect(pdf, contains(present), reason: present);
    }
    // Omis : titres vides et contenus masqués.
    for (final absent in [
      'BlocToutMasque',
      'BlocExterieurVide',
      'BlocInterieurVide',
      'TableauVide',
      'SectionToutMasquee',
      'BlocDansSectionVide',
      'MasqueUn',
      'ValMasqueUn',
      'MasqueSix',
    ]) {
      expect(pdf, isNot(contains(absent)), reason: absent);
    }
  });

  /// Position absolue de chaque mot du flux : le générateur écrit chaque texte
  /// sous la forme `x y Td [(mot)]TJ`, dans des `q … Q` qui empilent des
  /// translations `1 0 0 1 tx ty cm`. On les cumule pour comparer les lignes.
  Map<String, ({double x, double y})> positions(String pdf) {
    final jeton = RegExp(r'(?<![\w/])(q|Q)(?![\w])'
        r'|1 0 0 1 ([\-\d.]+) ([\-\d.]+) cm'
        r'|([\-\d.]+) ([\-\d.]+) Td \[\(([^)]*)\)\]TJ');
    final pile = <({double x, double y})>[(x: 0, y: 0)];
    final res = <String, ({double x, double y})>{};
    for (final m in jeton.allMatches(pdf)) {
      final op = m.group(1);
      if (op == 'q') {
        pile.add(pile.last);
      } else if (op == 'Q') {
        if (pile.length > 1) pile.removeLast();
      } else if (m.group(2) != null) {
        final haut = pile.removeLast();
        pile.add((
          x: haut.x + double.parse(m.group(2)!),
          y: haut.y + double.parse(m.group(3)!),
        ));
      } else {
        final haut = pile.last;
        res.putIfAbsent(
            m.group(6)!,
            () => (
                  x: haut.x + double.parse(m.group(4)!),
                  y: haut.y + double.parse(m.group(5)!),
                ));
      }
    }
    return res;
  }

  test('choix compact : réponse sur la ligne du libellé', () async {
    final pdf = await generer();
    final p = positions(pdf);

    // Choix unique : « LibCompactUnique : Droite » sur une même ligne.
    expect(p['LibCompactUnique'], isNotNull);
    expect(p['Droite'], isNotNull);
    expect(p['Droite']!.y, closeTo(p['LibCompactUnique']!.y, 1.5));
    expect(p['Droite']!.x, greaterThan(p['LibCompactUnique']!.x));

    // Choix multiple : options cochées sur la même ligne que le libellé.
    // (les mots sont écrits un par un : « Lundi, » porte sa virgule)
    expect(p['Lundi,'], isNotNull);
    expect(p['Lundi,']!.y, closeTo(p['LibCompactMultiple']!.y, 1.5));
    expect(pdf, contains('(Mercredi)'));
    expect(pdf, isNot(contains('(Mardi)'))); // non cochée

    // Sans réponse : le libellé et son « : » sont présents.
    expect(p['LibCompactVide'], isNotNull);

    // Choix non compact : la réponse reste sous le libellé.
    expect(p['Rouge']!.y, lessThan(p['LibChoixNormal']!.y - 5));
  });
}
