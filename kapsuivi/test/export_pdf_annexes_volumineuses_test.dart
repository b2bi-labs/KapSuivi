// Annexes de score volumineuses : un score dont un groupe dépasse une page, et
// plusieurs annexes, ne doivent pas faire échouer l'export (régression :
// PdfTooBigPageException « more than 20 pages »). Génération par le service,
// donc avec la police Roboto embarquée comme dans l'application.
import 'package:drift/native.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kapsuivi/core/database/app_database.dart';
import 'package:kapsuivi/core/utils/media_service.dart';
import 'package:kapsuivi/features/bilan/data/export/bilan_pdf_service.dart';
import 'package:kapsuivi/features/bilan/data/models/score_definition.dart';
import 'package:kapsuivi/features/bilan/data/models/template_definition.dart';
import 'package:kapsuivi/features/bilan/data/models/valeur_champ.dart';
import 'package:kapsuivi/features/bilan/data/repositories/bilan_repository.dart';
import 'package:kapsuivi/features/bilan/data/repositories/score_repository.dart';
import 'package:kapsuivi/features/bilan/data/repositories/template_repository.dart';
import 'package:kapsuivi/features/settings/data/repositories/praticien_repository.dart';

class _MediaFaux extends Fake implements MediaService {
  @override
  Future<Uint8List?> loadSignature(String? p) async => null;
  @override
  Future<Uint8List?> readRelative(String p) async => null;
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('score à grand groupe : annexes sur plusieurs pages, sans erreur',
      (tester) async {
    final db = AppDatabase(NativeDatabase.memory());
    addTearDown(db.close);
    final res = await tester.runAsync(() async {
      final repo = BilanRepository(db);
      await db.customStatement(
          "INSERT INTO patients (uuid, nom, prenom, date_naissance, date_creation, date_mise_a_jour) "
          "VALUES ('p1', 'DUPONT', 'Hélène', 0, 0, 0)");
      await db.into(db.traitements).insert(TraitementsCompanion.insert(
            uuid: 't1',
            patientUuid: 'p1',
            titre: 'Lombalgie',
            dateDebut: DateTime(2026, 1, 1),
            dateCreation: DateTime(2026, 1, 1),
            dateMiseAJour: DateTime(2026, 1, 1),
          ));
      final scores = ScoreRepository(db);
      final s = await scores.creer('Complet');
      await scores.enregistrerDefinition(
        s,
        ScoreDefinition(
          sousChamps: [
            const SousChampScore(
                id: 't0',
                libelle: 'Consigne en début',
                type: TypeSousChamp.texte,
                gras: true),
            SousChampScore(
                id: 't1',
                libelle: 'Douleur',
                type: TypeSousChamp.texte,
                styleTexte: StyleTexte.titre),
            SousChampScore(
                id: 'q1',
                libelle: 'EVA',
                type: TypeSousChamp.mesure,
                unite: 'cm',
                min: 0,
                max: 10),
            SousChampScore(
                id: 'q2',
                libelle: 'Nuit',
                type: TypeSousChamp.radio,
                compact: true,
                options: [
                  OptionValuee(libelle: 'Oui', valeur: 1),
                  OptionValuee(libelle: 'Non', valeur: 0),
                ]),
            SousChampScore(
                id: 't2',
                libelle: 'Fonction',
                type: TypeSousChamp.texte,
                styleTexte: StyleTexte.titre),
            SousChampScore(
                id: 'q3',
                libelle: 'Signes associés avec un libellé assez long pour passer à la ligne',
                type: TypeSousChamp.cases,
                options: [
                  OptionValuee(
                      libelle: 'Option avec un libellé vraiment très long '
                          'pour vérifier le retour à la ligne dans le PDF',
                      valeur: 1.5),
                  OptionValuee(libelle: 'B', valeur: 2),
                ]),
            SousChampScore(
                id: 'q4',
                libelle: 'Compact multiple',
                type: TypeSousChamp.cases,
                compact: true,
                options: [
                  OptionValuee(libelle: 'Un', valeur: 1),
                  OptionValuee(libelle: 'Deux', valeur: 2),
                  OptionValuee(libelle: 'Trois', valeur: 3),
                ]),
            for (var i = 0; i < 25; i++)
              SousChampScore(
                  id: 'g$i',
                  libelle: 'Question numéro $i',
                  type: TypeSousChamp.radio,
                  options: const [
                    OptionValuee(libelle: 'Aucune', valeur: 0),
                    OptionValuee(libelle: 'Légère', valeur: 1),
                    OptionValuee(libelle: 'Modérée', valeur: 2),
                    OptionValuee(libelle: 'Forte', valeur: 3),
                    OptionValuee(libelle: 'Extrême', valeur: 4),
                  ]),            SousChampScore(
                id: 'r1',
                libelle: 'Total',
                type: TypeSousChamp.resultat,
                formule: 'q1 + q2',
                decimales: 1,
                unite: 'pts'),
            SousChampScore(
                id: 'r2',
                libelle: 'Total2',
                type: TypeSousChamp.resultat,
                formule: 'q1 * 2'),
          ],
          interpretation: Interpretation(
            mode: ModeInterpretation.avance,
            regles: [
              RegleInterpretation(
                  condition: 'r1 > 0', texte: 'Interprétation avancée'),
            ],
          ),
        ),
      );
      final modeles = TemplateRepository(db);
      final tpl = await modeles.creer('M');
      await modeles.enregistrer(
        tpl,
        nom: 'M',
        definition: TemplateDefinition(sections: [
          SectionModele(uuid: 's1', titre: 'S', elements: [
            ChampModele(
                uuid: 'c1',
                type: TypeChamp.score,
                libelle: 'Mon score',
                params: {'scoreUuid': s}),
            BlocModele(uuid: 'b', titre: 'Bloc', elements: [
              ChampModele(
                  uuid: 'c2',
                  type: TypeChamp.score,
                  libelle: 'Score en bloc',
                  params: {'scoreUuid': s}),
            ]),
          ]),
        ]),
      );
      final bilan =
          await repo.creerDepuisModele(traitementUuid: 't1', templateUuid: tpl);
      final charge = (await repo.charger(bilan))!;
      final l = {for (final d in charge.definitions.values) d.libelle: d.ligneeUuid};
      final v = const ValeurScore(
        saisie: {
          'q1': 6.0,
          'q2': 0,
          'q3': [0, 1],
          'q4': [1]
        },
        resultats: {'r1': 6.0, 'r2': 12.0},
        interpretation:
            InterpretationRealisee(texte: 'Interprétation avancée', couleur: 0xFF4CAF50),
        commentaire: 'Un commentaire',
      );
      await repo.appliquer(
          bilan, LotBilan(valeurs: {l['Mon score']!: v, l['Score en bloc']!: v}));

      final service = BilanPdfService(
        db: db,
        media: _MediaFaux(),
        bilans: repo,
        praticiens: PraticienRepository(db),
      );
      try {
        final pdf = await service.generer(bilan, annexesScores: true);
        final texte = String.fromCharCodes(pdf.octets);
        // Deux annexes, chacune plus haute qu'une page.
        return (texte.startsWith('%PDF-'),
            RegExp(r'/Type\s*/Page\b').allMatches(texte).length);
      } catch (e) {
        return e;
      }
    });
    expect(res, isA<(bool, int)>(), reason: '$res');
    final (valide, pages) = res as (bool, int);
    expect(valide, isTrue);
    expect(pages, greaterThan(4)); // 1 page de corps + 2 annexes sur ≥ 2 pages
  });
}

