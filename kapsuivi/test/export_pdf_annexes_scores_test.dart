// Export PDF : option « Exporter le détail des scores en annexe ». Le score
// garde son rendu dans le corps, suivi de « Score complet en annexe N » ; le
// détail (formulaire réalisé, résultats, interprétation) est rangé en fin de
// document, numéroté dans l'ordre d'apparition.
import 'dart:convert';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kapsuivi/core/database/app_database.dart';
import 'package:kapsuivi/features/bilan/data/export/export_bilan_pdf.dart';
import 'package:kapsuivi/features/bilan/data/models/score_definition.dart';
import 'package:kapsuivi/features/bilan/data/models/template_definition.dart';
import 'package:kapsuivi/features/bilan/data/models/valeur_champ.dart';
import 'package:kapsuivi/features/bilan/data/repositories/bilan_repository.dart';
import 'package:kapsuivi/features/bilan/data/repositories/score_repository.dart';
import 'package:kapsuivi/features/bilan/data/repositories/template_repository.dart';

void main() {
  late AppDatabase db;
  late BilanRepository repo;
  late String bilan;
  late Map<String, String> lignees; // libellé de champ → ligneeUuid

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

    final scores = ScoreRepository(db);
    final scoreA = await scores.creer('Score A');
    await scores.enregistrerDefinition(
      scoreA,
      const ScoreDefinition(
        sousChamps: [
          SousChampScore(
              id: 'q1',
              libelle: 'DouleurMax',
              type: TypeSousChamp.mesure,
              unite: 'cm'),
          SousChampScore(
              id: 'q2',
              libelle: 'Marche',
              type: TypeSousChamp.radio,
              options: [
                OptionValuee(libelle: 'OptionRare', valeur: 3),
                OptionValuee(libelle: 'OptionFrequente', valeur: 1),
              ]),
          SousChampScore(
              id: 'q3',
              libelle: 'Signes',
              type: TypeSousChamp.cases,
              options: [
                OptionValuee(libelle: 'SigneUn', valeur: 1),
                OptionValuee(libelle: 'SigneDeux', valeur: 2),
              ]),
          SousChampScore(
              id: 'r1',
              libelle: 'Total',
              type: TypeSousChamp.resultat,
              formule: 'q1 + q2 + q3'),
        ],
        interpretation: Interpretation(
          resultatId: 'r1',
          plages: [
            PlageInterpretation(min: 0, max: 100, texte: 'InterpretationDetaillee'),
          ],
        ),
      ),
    );
    final scoreB = await scores.creer('Score B');
    await scores.enregistrerDefinition(
      scoreB,
      const ScoreDefinition(sousChamps: [
        SousChampScore(
            id: 'q1', libelle: 'QuestionSecond', type: TypeSousChamp.mesure),
      ]),
    );

    ChampModele score(String uuid, String lib, String scoreUuid) => ChampModele(
        uuid: uuid,
        type: TypeChamp.score,
        libelle: lib,
        params: {'scoreUuid': scoreUuid});
    final modeles = TemplateRepository(db);
    final tpl = await modeles.creer('Annexes');
    await modeles.enregistrer(
      tpl,
      nom: 'Annexes',
      definition: TemplateDefinition(sections: [
        SectionModele(uuid: 's1', titre: 'Premiere', elements: [
          score('c1', 'ChampScoreUn', scoreA),
          score('c3', 'ChampSansSaisie', scoreB),
        ]),
        SectionModele(uuid: 's2', titre: 'Seconde', elements: [
          score('c2', 'ChampScoreDeux', scoreB),
        ]),
      ]),
    );
    bilan =
        await repo.creerDepuisModele(traitementUuid: 't1', templateUuid: tpl);
    final charge = (await repo.charger(bilan))!;
    lignees = {
      for (final d in charge.definitions.values) d.libelle: d.ligneeUuid,
    };

    await repo.appliquer(
      bilan,
      LotBilan(valeurs: {
        lignees['ChampScoreUn']!: ValeurScore(
          saisie: const {
            'q1': 7.5,
            'q2': 1,
            'q3': [0, 1],
          },
          resultats: const {'r1': 12.5},
          interpretation: const InterpretationRealisee(
              texte: 'InterpretationDetaillee', couleur: 0xFFF44336),
          commentaire: 'CommentaireDuScore',
        ),
        lignees['ChampScoreDeux']!: const ValeurScore(
          saisie: {'q1': 4.0},
          resultats: {},
        ),
      }),
    );
  });

  tearDown(() => db.close());

  Future<String> generer({required bool annexes}) async {
    final charge = (await repo.charger(bilan))!;
    final traitement = await db.select(db.traitements).getSingle();
    final patient = await db.select(db.patients).getSingle();
    final octets = await genererBilanPdf(
      ContexteExportPdf(
        patient: patient,
        traitement: traitement,
        charge: charge,
        annexesScores: annexes,
        lireMedia: (_) async => null,
        aplatirBodyChart: (_, _) async => null,
      ),
      compresser: false,
    );
    expect(String.fromCharCodes(octets.take(5)), '%PDF-');
    return latin1.decode(octets);
  }

  int occurrences(String texte, String mot) =>
      RegExp('\\($mot\\)').allMatches(texte).length;

  test('option cochée : renvois dans le corps et annexes numérotées en fin',
      () async {
    final pdf = await generer(annexes: true);

    // Deux annexes (les scores réalisés), la troisième n'a aucune saisie.
    expect(occurrences(pdf, 'Annexe'), 2);
    expect(occurrences(pdf, 'annexe'), 2); // « Score complet en annexe N »
    // Numérotation dans l'ordre du document : 1 puis 2.
    final ordre = RegExp(r'\((Annexe|annexe)\)[^\n]*?\((\d)\)')
        .allMatches(pdf)
        .map((m) => m.group(2))
        .toList();
    expect(ordre, containsAllInOrder(['1', '2']));

    // Détail de l'annexe : options, valeurs, résultat, interprétation.
    for (final mot in [
      'DouleurMax',
      'OptionRare',
      'OptionFrequente',
      'SigneUn',
      'SigneDeux',
      'QuestionSecond',
      'CommentaireDuScore',
    ]) {
      expect(pdf, contains(mot), reason: mot);
    }
    // Le score garde son rendu habituel dans le corps (résultat + interprétation).
    expect(pdf, contains('InterpretationDetaillee'));
  });

  test('option décochée : aucun renvoi ni annexe, détail absent', () async {
    final pdf = await generer(annexes: false);
    expect(pdf, isNot(contains('(Annexe)')));
    expect(pdf, isNot(contains('(annexe)')));
    for (final mot in ['DouleurMax', 'OptionRare', 'SigneUn', 'QuestionSecond']) {
      expect(pdf, isNot(contains(mot)), reason: mot);
    }
    expect(pdf, contains('InterpretationDetaillee')); // rendu du corps
  });

  test('chaque score du corps est dans un cadre arrondi gris clair', () async {
    final pdf = await generer(annexes: false);
    // Fond du cadre (0xFAFBFB) : un cadre par score, trois scores au bilan.
    expect(RegExp(r'0\.980\d* 0\.984\d* 0\.984\d* rg').allMatches(pdf).length, 3);
  });}
