// Repositories du bilan (design §10.3, §10.4, §10.6) : création atomique depuis
// un modèle, chargement, écriture par lot, valeurs (absence de ligne = non
// renseigné). Base native en mémoire.
import 'package:drift/drift.dart' hide isNotNull, isNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kapsuivi/core/database/app_database.dart';
import 'package:kapsuivi/features/bilan/data/models/agencement_bilan.dart';
import 'package:kapsuivi/features/bilan/data/models/score_definition.dart';
import 'package:kapsuivi/features/bilan/data/models/statut_bilan.dart';
import 'package:kapsuivi/features/bilan/data/models/template_definition.dart';
import 'package:kapsuivi/features/bilan/data/models/valeur_champ.dart';
import 'package:kapsuivi/features/bilan/data/repositories/bilan_repository.dart';
import 'package:kapsuivi/features/bilan/data/repositories/score_repository.dart';
import 'package:kapsuivi/features/bilan/data/repositories/template_repository.dart';
import 'package:kapsuivi/features/bilan/data/repositories/valeur_bilan_repository.dart';

void main() {
  late AppDatabase db;
  late BilanRepository repo;
  late String traitementUuid;
  late String templateUuid;
  late String scoreUuid;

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
    traitementUuid = 't1';

    scoreUuid = await ScoreRepository(db).creer('Oswestry');
    final modeles = TemplateRepository(db);
    templateUuid = await modeles.creer('Lombalgie initiale');
    await modeles.enregistrer(
      templateUuid,
      nom: 'Lombalgie initiale',
      definition: TemplateDefinition(sections: [
        SectionModele(uuid: 's1', titre: 'Examen', elements: [
          ChampModele(
              uuid: 'c1',
              type: TypeChamp.mesure,
              libelle: 'EVA',
              params: const {'unite': 'mm'},
              attributs: const AttributsModele(suivi: true)),
          ChampModele(
              uuid: 'c2',
              type: TypeChamp.score,
              libelle: 'Oswestry',
              params: {'scoreUuid': scoreUuid}),
          const TexteModele(uuid: 't1', contenu: 'Consigne'),
        ]),
        const SectionModele(uuid: 's2', titre: 'Conclusion'),
      ]),
    );
  });

  tearDown(() async => db.close());

  Future<String> creer() => repo.creerDepuisModele(
        traitementUuid: traitementUuid,
        templateUuid: templateUuid,
        maintenant: DateTime(2026, 11, 5, 14, 30),
      );

  group('creerDepuisModele', () {
    test('titre par défaut, date du jour à 00:00, statut À compléter',
        () async {
      final uuid = await creer();
      final b = (await repo.charger(uuid))!.bilan;
      expect(b.titre, 'Bilan Lombalgie initiale du 05/11/2026');
      expect(b.date, DateTime(2026, 11, 5));
      expect(StatutBilan.fromCode(b.statut), StatutBilan.aCompleter);
      expect(b.templateSourceUuid, templateUuid);
      expect(b.traitementUuid, traitementUuid);
    });

    test('lignées et bilan créés ensemble, agencement cohérent', () async {
      final c = (await repo.charger(await creer()))!;
      expect(c.agencement.sections.map((s) => s.titre),
          ['Examen', 'Conclusion']);
      expect(c.agencement.lignees, hasLength(2));
      expect(c.definitions.keys.toSet(), c.agencement.lignees);
      final eva = c.definitions.values
          .firstWhere((d) => d.type == TypeChamp.mesure);
      expect(eva.libelle, 'EVA');
      expect(eva.unite, 'mm');
      expect(eva.suivi, isTrue);
      final score =
          c.definitions.values.firstWhere((d) => d.type == TypeChamp.score);
      expect(score.scoreUuid, scoreUuid);
      expect(score.scoreFige, isNotNull);
    });

    test('le score est figé : modifier la librairie ne change pas le bilan',
        () async {
      final scores = ScoreRepository(db);
      await scores.enregistrerDefinition(
          scoreUuid,
          const ScoreDefinition(sousChamps: [
            SousChampScore(
                id: 'q1', libelle: 'Avant', type: TypeSousChamp.mesure),
          ]));
      final uuid = await creer();
      await scores.enregistrerDefinition(
          scoreUuid,
          const ScoreDefinition(sousChamps: [
            SousChampScore(
                id: 'q1', libelle: 'Après', type: TypeSousChamp.mesure),
            SousChampScore(
                id: 'q2', libelle: 'Autre', type: TypeSousChamp.mesure),
          ]));
      final c = (await repo.charger(uuid))!;
      final figee = c.definitions.values
          .firstWhere((d) => d.type == TypeChamp.score)
          .scoreFige!;
      expect(figee.sousChamps.map((s) => s.libelle), ['Avant']);
    });

    test('score introuvable : lignée créée sans définition figée', () async {
      await db.customStatement('DELETE FROM scores');
      final c = (await repo.charger(await creer()))!;
      final score =
          c.definitions.values.firstWhere((d) => d.type == TypeChamp.score);
      expect(score.scoreFige, isNull);
    });

    test('deux bilans du même modèle : lignées distinctes, rien d\'écrasé',
        () async {
      final a = (await repo.charger(await creer()))!;
      final b = (await repo.charger(await creer()))!;
      expect(a.agencement.lignees.intersection(b.agencement.lignees), isEmpty);
      final rows = await db.select(db.traitementChampsBilan).get();
      expect(rows, hasLength(4));
    });

    test('modèle ou traitement introuvable : rien n\'est créé', () async {
      await expectLater(
          repo.creerDepuisModele(
              traitementUuid: traitementUuid, templateUuid: 'inconnu'),
          throwsStateError);
      await expectLater(
          repo.creerDepuisModele(
              traitementUuid: 'inconnu', templateUuid: templateUuid),
          throwsA(anything));
      expect(await db.select(db.bilans).get(), isEmpty);
      expect(await db.select(db.traitementChampsBilan).get(), isEmpty,
          reason: 'transaction atomique : aucune lignée orpheline');
    });
  });

  group('charger', () {
    test('bilan inconnu : null', () async {
      expect(await repo.charger('inconnu'), isNull);
    });

    test('agencement illisible : BilanIllisibleException', () async {
      final uuid = await creer();
      await (db.update(db.bilans)..where((b) => b.uuid.equals(uuid)))
          .write(const BilansCompanion(agencementSnapshot: Value('{pas json')));
      await expectLater(
          repo.charger(uuid), throwsA(isA<BilanIllisibleException>()));
    });

    test('lignée sans définition : absente de la map, sans plantage',
        () async {
      final uuid = await creer();
      await db.customStatement('DELETE FROM traitement_champs_bilan');
      final c = (await repo.charger(uuid))!;
      expect(c.definitions, isEmpty);
      expect(c.agencement.lignees, isNotEmpty);
    });
  });

  group('appliquer', () {
    test('écrit les valeurs, les efface, et touche dateMiseAJour', () async {
      final uuid = await creer();
      final c = (await repo.charger(uuid))!;
      final eva = c.definitions.values
          .firstWhere((d) => d.type == TypeChamp.mesure)
          .ligneeUuid;
      final avant = c.bilan.dateMiseAJour;
      await Future<void>.delayed(const Duration(milliseconds: 1100));

      await repo.appliquer(uuid, LotBilan(valeurs: {eva: const ValeurNombre(7)}));
      var apres = (await repo.charger(uuid))!;
      expect(apres.valeurs[eva], const ValeurNombre(7));
      expect(apres.bilan.dateMiseAJour.isAfter(avant), isTrue);

      // Mise à jour : même ligne (contrainte UNIQUE bilanUuid + ligneeUuid).
      await repo.appliquer(uuid, LotBilan(valeurs: {eva: const ValeurNombre(9)}));
      expect(await db.select(db.bilanValeurs).get(), hasLength(1));
      expect((await repo.charger(uuid))!.valeurs[eva], const ValeurNombre(9));

      // Valeur vide ou null : la ligne disparaît (non renseigné).
      await repo.appliquer(uuid, LotBilan(valeurs: {eva: const ValeurNombre(null)}));
      expect(await db.select(db.bilanValeurs).get(), isEmpty);
      await repo.appliquer(uuid, LotBilan(valeurs: {eva: const ValeurNombre(1)}));
      await repo.appliquer(uuid, LotBilan(valeurs: {eva: null}));
      expect(await db.select(db.bilanValeurs).get(), isEmpty);
    });

    test('la valeur chiffrée est lisible dans la vue de suivi', () async {
      final uuid = await creer();
      final eva = (await repo.charger(uuid))!
          .definitions
          .values
          .firstWhere((d) => d.type == TypeChamp.mesure)
          .ligneeUuid;
      await repo.appliquer(uuid, LotBilan(valeurs: {eva: const ValeurNombre(6.5)}));
      final rows = await db.customSelect('SELECT * FROM v_valeurs_indicateur').get();
      expect(rows, hasLength(1));
      expect(rows.single.read<double>('valeur_num'), 6.5);
      expect(rows.single.read<String>('traitement_uuid'), traitementUuid);
      expect(rows.single.read<String>('origine'), 'bilan');
    });

    test('méta : titre, date, statut ; agencement ; bascules memo / suivi',
        () async {
      final uuid = await creer();
      final c = (await repo.charger(uuid))!;
      final eva = c.definitions.values
          .firstWhere((d) => d.type == TypeChamp.mesure)
          .ligneeUuid;
      final element = c.agencement.sections.first.elements.first;

      await repo.appliquer(
        uuid,
        LotBilan(
          titre: 'Bilan initial',
          date: DateTime(2026, 10, 1),
          statut: StatutBilan.aEnvoyer,
          agencement: c.agencement
              .avecAttribut(element.uuid, Attribut.desactive, true),
          memo: {eva: true},
          suivi: {eva: false},
        ),
      );
      final r = (await repo.charger(uuid))!;
      expect(r.bilan.titre, 'Bilan initial');
      expect(r.bilan.date, DateTime(2026, 10, 1));
      expect(StatutBilan.fromCode(r.bilan.statut), StatutBilan.aEnvoyer);
      expect(
          (r.agencement.element(element.uuid) as ChampBilan).desactive, isTrue);
      expect(r.definitions[eva]!.memo, isTrue);
      expect(r.definitions[eva]!.suivi, isFalse);
    });

    test('lot vide ou bilan supprimé : sans effet, sans erreur', () async {
      final uuid = await creer();
      await repo.appliquer(uuid, const LotBilan());
      await repo.appliquer('inconnu',
          const LotBilan(valeurs: {'x': ValeurNombre(1)}));
      expect(await db.select(db.bilanValeurs).get(), isEmpty);
    });

    test('un lot est atomique : une erreur n\'écrit rien', () async {
      final uuid = await creer();
      final eva = (await repo.charger(uuid))!
          .definitions
          .values
          .firstWhere((d) => d.type == TypeChamp.mesure)
          .ligneeUuid;
      // Valeur déjà présente puis lot dont le titre échoue : on force l'échec
      // en supprimant la table des valeurs avant l'appel.
      await db.customStatement('DROP TABLE bilan_valeurs');
      await expectLater(
          repo.appliquer(
              uuid,
              LotBilan(
                titre: 'Ne doit pas s\'écrire',
                valeurs: {eva: const ValeurNombre(1)},
              )),
          throwsA(anything));
      final b = await (db.select(db.bilans)..where((x) => x.uuid.equals(uuid)))
          .getSingle();
      expect(b.titre, isNot('Ne doit pas s\'écrire'));
    });
  });

  group('ValeurBilanRepository', () {
    test('lecture tolérante : une ligne illisible est ignorée', () async {
      final uuid = await creer();
      final vr = ValeurBilanRepository(db);
      await vr.ecrire(uuid, 'l1', const ValeurTexte('ok'));
      await db.customStatement(
          "INSERT INTO bilan_valeurs (uuid, bilan_uuid, lignee_uuid, type_valeur, valeur_data, date_creation, date_mise_a_jour) "
          "VALUES ('x', '$uuid', 'l2', 'famille_inconnue', '{}', 0, 0)");
      final lues = await vr.lire(uuid);
      expect(lues.keys, ['l1']);
    });
  });

  group('watchParTraitement', () {
    test('date décroissante puis création décroissante', () async {
      Future<String> creerA(int heure) => repo.creerDepuisModele(
            traitementUuid: traitementUuid,
            templateUuid: templateUuid,
            maintenant: DateTime(2026, 11, 5, heure),
          );
      final a = await creerA(10);
      final b = await creerA(11);
      await repo.appliquer(a, LotBilan(date: DateTime(2026, 1, 1)));
      await repo.appliquer(b, LotBilan(date: DateTime(2026, 6, 1)));
      final c = await creerA(12);
      await repo.appliquer(c, LotBilan(date: DateTime(2026, 6, 1)));
      final liste = await repo.watchParTraitement(traitementUuid).first;
      expect(liste.map((x) => x.uuid), [c, b, a]);
    });
  });
}
