// Présentation du PDF : pas de nom de traitement, titres gardés avec leur
// contenu (pas de saut de page juste après un titre), score encadré, échelle
// rendue avec sa piste, son minimum et son maximum.
import 'dart:convert';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:kapsuivi/core/database/app_database.dart';
import 'package:kapsuivi/features/bilan/data/export/annexe_score_pdf.dart';
import 'package:kapsuivi/features/bilan/data/export/export_bilan_pdf.dart';
import 'package:kapsuivi/features/bilan/data/models/agencement_bilan.dart';
import 'package:kapsuivi/features/bilan/data/models/score_definition.dart';
import 'package:kapsuivi/features/bilan/data/models/template_definition.dart';
import 'package:kapsuivi/features/bilan/data/models/valeur_champ.dart';
import 'package:kapsuivi/features/bilan/data/repositories/bilan_repository.dart';
import 'package:kapsuivi/features/bilan/data/repositories/template_repository.dart';

void main() {
  late AppDatabase db;
  late BilanRepository repo;
  late TemplateRepository modeles;

  setUp(() async {
    db = AppDatabase(NativeDatabase.memory());
    repo = BilanRepository(db);
    modeles = TemplateRepository(db);
    await db.customStatement(
        "INSERT INTO patients (uuid, nom, prenom, date_naissance, date_creation, date_mise_a_jour) "
        "VALUES ('p1', 'DUPONT', 'Jean', 0, 0, 0)");
    await db.into(db.traitements).insert(TraitementsCompanion.insert(
          uuid: 't1',
          patientUuid: 'p1',
          titre: 'TraitementSecret',
          dateDebut: DateTime(2026, 1, 1),
          dateCreation: DateTime(2026, 1, 1),
          dateMiseAJour: DateTime(2026, 1, 1),
        ));
  });

  tearDown(() => db.close());

  /// Crée un bilan depuis [def] ; [valeurs] : libellé → valeur.
  Future<ChargementBilan> creer(
      TemplateDefinition def, Map<String, ValeurChamp> valeurs) async {
    final tpl = await modeles.creer('M');
    await modeles.enregistrer(tpl, nom: 'M', definition: def);
    final bilan =
        await repo.creerDepuisModele(traitementUuid: 't1', templateUuid: tpl);
    var charge = (await repo.charger(bilan))!;
    final lignees = {
      for (final d in charge.definitions.values) d.libelle: d.ligneeUuid,
    };
    await repo.appliquer(
      bilan,
      LotBilan(valeurs: {
        for (final e in valeurs.entries) lignees[e.key]!: e.value,
      }),
    );
    charge = (await repo.charger(bilan))!;
    return charge;
  }

  Future<String> pdf(ChargementBilan charge,
      {String texteLibre = '', bool garderTitres = true}) async {
    final octets = await genererBilanPdf(
      ContexteExportPdf(
        patient: await db.select(db.patients).getSingle(),
        traitement: await db.select(db.traitements).getSingle(),
        charge: charge,
        texteLibre: texteLibre,
        lireMedia: (_) async => null,
        aplatirBodyChart: (_, _) async => null,
      ),
      compresser: false,
      garderTitres: garderTitres,
    );
    return latin1.decode(octets);
  }

  test('le nom du traitement n\'apparaît pas', () async {
    final charge = await creer(
        TemplateDefinition(sections: [
          SectionModele(uuid: 's', titre: 'Section', elements: [
            ChampModele(
                uuid: 'c', type: TypeChamp.texteCourt, libelle: 'Libelle'),
          ]),
        ]),
        {'Libelle': const ValeurTexte('Valeur')});
    final p = await pdf(charge);
    expect(p, isNot(contains('TraitementSecret')));
    expect(p, contains('Valeur'));
  });

  group('titres gardés avec leur contenu', () {
    // 60 blocs « TitreNNNN » portant chacun un champ « ChampNNNN » rempli.
    // Le texte libre (k lignes) décale le contenu pour que, selon k, la fin
    // de page tombe juste après un titre.
    Future<ChargementBilan> beaucoup() {
      String n(int i) => i.toString().padLeft(4, '0');
      return creer(
        TemplateDefinition(sections: [
          SectionModele(uuid: 's', titre: 'Section', elements: [
            for (var i = 0; i < 60; i++)
              BlocModele(uuid: 'b$i', titre: 'Titre${n(i)}', elements: [
                ChampModele(
                    uuid: 'c$i',
                    type: TypeChamp.texteCourt,
                    libelle: 'Champ${n(i)}'),
              ]),
          ]),
        ]),
        {
          for (var i = 0; i < 60; i++)
            'Champ${n(i)}': ValeurTexte('Val${n(i)}'),
        },
      );
    }

    /// Pages dont le dernier mot du corps est un titre.
    int titresOrphelins(String contenu) {
      var n = 0;
      for (final page in contenu.split('endstream')) {
        final mots = RegExp(r'Td \[\(([^)]*)\)\]TJ')
            .allMatches(page)
            .map((m) => m.group(1)!)
            .where((m) =>
                m.startsWith('Titre') ||
                m.startsWith('Champ') ||
                m.startsWith('Val'))
            .toList();
        if (mots.isNotEmpty && mots.last.startsWith('Titre')) n++;
      }
      return n;
    }

    test('aucune page ne se termine sur un titre', () async {
      final charge = await beaucoup();
      var sans = 0;
      for (var k = 0; k <= 12; k++) {
        final texte = List.filled(k, 'ligne').join('\n');
        final groupe = await pdf(charge, texteLibre: texte);
        expect(titresOrphelins(groupe), 0, reason: 'k=$k (avec regroupement)');
        sans += titresOrphelins(
            await pdf(charge, texteLibre: texte, garderTitres: false));
      }
      // Le test est sensible : sans regroupement, un titre finit une page.
      expect(sans, greaterThan(0));
    });
  });

  /// Position x absolue de chaque mot du flux (translations `cm` cumulées).
  Map<String, double> positionsX(String pdf) {
    final jeton = RegExp(r'(?<![\w/])(q|Q)(?![\w])'
        r'|1 0 0 1 ([\-\d.]+) ([\-\d.]+) cm'
        r'|([\-\d.]+) ([\-\d.]+) Td \[\(([^)]*)\)\]TJ');
    final pile = <double>[0];
    final res = <String, double>{};
    for (final m in jeton.allMatches(pdf)) {
      final op = m.group(1);
      if (op == 'q') {
        pile.add(pile.last);
      } else if (op == 'Q') {
        if (pile.length > 1) pile.removeLast();
      } else if (m.group(2) != null) {
        final haut = pile.removeLast();
        pile.add(haut + double.parse(m.group(2)!));
      } else {
        res.putIfAbsent(m.group(6)!, () => pile.last + double.parse(m.group(4)!));
      }
    }
    return res;
  }

  test('une colonne vide n\'est pas rendue : les autres se partagent la largeur',
      () async {
    ChampModele champ(String id, String lib) =>
        ChampModele(uuid: id, type: TypeChamp.texteCourt, libelle: lib);
    final charge = await creer(
        TemplateDefinition(sections: [
          SectionModele(uuid: 's', titre: 'Section', elements: [
            // 3 colonnes, celle du milieu vide.
            ColonnesModele(uuid: 'c3', colonnes: [
              [champ('a', 'ColA')],
              const [],
              [champ('c', 'ColC')],
            ]),
            // 2 colonnes, la première vide.
            ColonnesModele(uuid: 'c2', colonnes: [
              const [],
              [champ('d', 'ColD')],
            ]),
          ]),
        ]),
        {
          'ColA': const ValeurTexte('va'),
          'ColC': const ValeurTexte('vc'),
          'ColD': const ValeurTexte('vd'),
        });
    final x = positionsX(await pdf(charge));
    // Deux colonnes de 515,3 pt : la seconde commence à mi-largeur (et non au
    // deux tiers, comme avec trois colonnes).
    expect(x['ColC']! - x['ColA']!, closeTo(257.6, 1));
    // Une seule colonne restante : elle occupe toute la largeur, à gauche.
    expect(x['ColD']!, closeTo(x['ColA']!, 0.5));
  });

  test('gras et italique des textes fixes : page, colonne et case de tableau',
      () async {
    final charge = await creer(
        TemplateDefinition(sections: [
          SectionModele(uuid: 's', titre: 'Section', elements: [
            const TexteModele(uuid: 't1', contenu: 'TextePage', gras: true),
            const TexteModele(uuid: 't1b', contenu: 'TexteNormal'),
            ColonnesModele(uuid: 'co', colonnes: [
              [const TexteModele(uuid: 't2', contenu: 'TexteColonne', gras: true)],
              [const TexteModele(uuid: 't3', contenu: 'TexteItalique', italique: true)],
            ]),
            const TableauModele(uuid: 'tb', titre: 'Tab', cases: [
              [TexteModele(uuid: 't4', contenu: 'TexteCase', gras: true), null],
            ]),
          ]),
        ]),
        {});
    final p = await pdf(charge);

    /// Police (F5 normale, F7 gras, F? italique…) du mot [mot] : dernier
    /// `/Fn` posé avant lui.
    String police(String mot) {
      final i = p.indexOf('[($mot)]TJ');
      expect(i, greaterThan(0), reason: mot);
      return RegExp(r'/(F\d+) \d+ Tf').allMatches(p.substring(0, i)).last.group(1)!;
    }

    // Noms de police par BaseFont déclaré dans le document.
    String nomPolice(String f) => RegExp('/BaseFont/([\\w-]+)[^>]*?/Name/$f\\b')
        .firstMatch(p)!
        .group(1)!;

    expect(nomPolice(police('TextePage')), contains('Bold'));
    expect(nomPolice(police('TexteColonne')), contains('Bold'));
    expect(nomPolice(police('TexteCase')), contains('Bold'));
    expect(nomPolice(police('TexteNormal')), isNot(contains('Bold')));
    expect(nomPolice(police('TexteItalique')),
        anyOf(contains('Oblique'), contains('Italic')));
  });

  test('bloc titré dans une colonne : titre et contenu exportés, sauf si masqué',
      () async {
    TemplateDefinition modele({required bool masque}) => TemplateDefinition(
          sections: [
            SectionModele(uuid: 's', titre: 'Section', elements: [
              ColonnesModele(uuid: 'co', colonnes: [
                [
                  BlocModele(
                    uuid: 'b',
                    titre: 'BlocEnColonne',
                    attributs: AttributsModele(invisiblePdf: masque),
                    elements: const [
                      TexteModele(uuid: 't', contenu: 'TexteDuBloc'),
                    ],
                  ),
                ],
                [const TexteModele(uuid: 't2', contenu: 'TexteVoisin')],
              ]),
            ]),
          ],
        );

    var p = await pdf(await creer(modele(masque: false), {}));
    expect(p, contains('[(BlocEnColonne)]TJ'));
    expect(p, contains('[(TexteDuBloc)]TJ'));
    expect(p, contains('[(TexteVoisin)]TJ'));

    // Bloc invisible PDF : ni son titre ni son contenu, le voisin reste.
    p = await pdf(await creer(modele(masque: true), {}));
    expect(p, isNot(contains('BlocEnColonne')));
    expect(p, isNot(contains('TexteDuBloc')));
    expect(p, contains('[(TexteVoisin)]TJ'));
  });

  test('score encadré, échelle avec piste, minimum et maximum', () async {
    final charge = await creer(
        TemplateDefinition(sections: [
          SectionModele(uuid: 's', titre: 'Section', elements: [
            ChampModele(
              uuid: 'e',
              type: TypeChamp.echelle,
              libelle: 'EchelleDouleur',
              params: {
                'unite': 'mm',
                'min': 0,
                'max': 10,
                'pas': 1,
                'plages': [
                  {'debut': 0, 'couleur': 0xFF4CAF50, 'libelle': 'Faible'},
                  {'debut': 5, 'couleur': 0xFFF44336, 'libelle': 'Forte'},
                ],
              },
            ),
            ChampModele(
                uuid: 'v',
                type: TypeChamp.echelle,
                libelle: 'EchelleVide',
                params: {'min': 0, 'max': 100, 'pas': 10}),
            const TableauModele(uuid: 'tb', titre: 'Tab', cases: [
              [
                ChampModele(
                    uuid: 'ec',
                    type: TypeChamp.echelle,
                    params: {'min': 20, 'max': 80, 'pas': 5}),
                null,
              ],
            ]),
            ColonnesModele(uuid: 'co', colonnes: [
              [
                ChampModele(
                    uuid: 'ecol',
                    type: TypeChamp.echelle,
                    libelle: 'EchelleColonne',
                    params: {'min': 300, 'max': 900, 'pas': 100}),
              ],
              const [],
            ]),
          ]),
        ]),
        {
          'EchelleDouleur': const ValeurNombre(7),
          'EchelleColonne': const ValeurNombre(500),
        });
    final p = await pdf(charge);
    // Valeur et libellé de plage ; minimum et maximum avec l'unité.
    // (le générateur écrit chaque mot séparément)
    for (final mot in ['(7)', '(Forte)', '(10)', '(mm)']) {
      expect(p, contains(mot), reason: mot);
    }
    // Sans valeur : bornes seules.
    expect(p, contains('(100)'));
    // En case de tableau et en colonne : bornes présentes, pas d'erreur.
    for (final mot in ['(20)', '(80)', '(300)', '(900)', '(500)']) {
      expect(p, contains(mot), reason: mot);
    }
    // Piste : plages colorées découpées dans une piste arrondie, graduations
    // et poignée (courbes de Bézier de l'ellipse) tracées.
    expect(p, contains('W n'));
    expect(p, contains('B Q')); // poignée remplie et contournée
    expect(p, contains('0.29804 0.68627 0.31373 rg')); // plage verte
  });

  test('annexe de score : le cadre d\'interprétation n\'est jamais coupé',
      () async {
    // Cadre d'interprétation : bordure 0,8 pt de couleur distincte ; le texte
    // « Alteree » est dans le cadre. Une page qui porte l'un sans l'autre
    // montre un cadre coupé (vide en bas de page, contenu à la suivante).
    const bordure = '0.07059 0.20392 0.33725 RG 0.8 w';
    Future<int> cadresCoupes(int nbQuestions, {required bool garder}) async {
      final score = ScoreDefinition(
        sousChamps: [
          for (var i = 0; i < nbQuestions; i++)
            SousChampScore(
                id: 'q$i', libelle: 'Question$i', type: TypeSousChamp.mesure),
          const SousChampScore(
              id: 'r1',
              libelle: 'Total',
              type: TypeSousChamp.resultat,
              formule: 'q0'),
        ],
        interpretation: const Interpretation(
          resultatId: 'r1',
          plages: [PlageInterpretation(min: 0, max: 100, texte: 'Alteree')],
        ),
      );
      final widgets = construireAnnexeScore(
        numero: 1,
        titre: 'Score',
        score: score,
        valeur: const ValeurScore(
          saisie: {'q0': 3},
          resultats: {'r1': 3},
          interpretation:
              InterpretationRealisee(texte: 'Alteree', couleur: 0xFF123456),
        ),
        garder: garder,
      );
      final doc = pw.Document(compress: false);
      doc.addPage(pw.MultiPage(maxPages: 50, build: (_) => widgets));
      final contenu = latin1.decode(await doc.save());
      var coupes = 0;
      for (final page in contenu.split('endstream')) {
        if (page.contains(bordure) != page.contains('(Alteree)')) coupes++;
      }
      return coupes;
    }

    var sansProtection = 0;
    for (var n = 14; n <= 60; n++) {
      expect(await cadresCoupes(n, garder: true), 0, reason: '$n questions');
      sansProtection += await cadresCoupes(n, garder: false);
    }
    // Le test est sensible : sans protection, un cadre se coupe.
    expect(sansProtection, greaterThan(0));
  });}
