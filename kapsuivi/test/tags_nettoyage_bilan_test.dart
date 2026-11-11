// Tâche 7.7 : tags de bilan (liens immédiats, cascade) et nettoyage des médias
// à la suppression d'un traitement ou d'un patient (design §10.13, §10.14).
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kapsuivi/core/database/app_database.dart';
import 'package:kapsuivi/core/utils/media_service.dart';
import 'package:kapsuivi/features/bilan/data/models/template_definition.dart';
import 'package:kapsuivi/features/bilan/data/models/valeur_champ.dart';
import 'package:kapsuivi/features/bilan/data/repositories/bilan_repository.dart';
import 'package:kapsuivi/features/bilan/data/repositories/bilan_tag_repository.dart';
import 'package:kapsuivi/features/bilan/data/repositories/fond_body_chart_repository.dart';
import 'package:kapsuivi/features/bilan/data/repositories/template_repository.dart';
import 'package:kapsuivi/features/patients/data/repositories/patient_repository.dart';
import 'package:kapsuivi/features/traitements/data/repositories/traitement_repository.dart';

class _MediaFaux extends Fake implements MediaService {
  final Set<String> fichiers = {};

  @override
  Future<void> deleteRelative(String relativePath) async =>
      fichiers.remove(relativePath);
}

void main() {
  late AppDatabase db;
  late _MediaFaux media;
  late BilanRepository repo;
  late String tpl;

  Future<void> traitement(String uuid, {String patient = 'p1'}) =>
      db.into(db.traitements).insert(TraitementsCompanion.insert(
            uuid: uuid,
            patientUuid: patient,
            titre: uuid,
            dateDebut: DateTime(2026, 1, 1),
            dateCreation: DateTime(2026, 1, 1),
            dateMiseAJour: DateTime(2026, 1, 1),
          ));

  Future<String> bilanAvecPhotos(String traitementUuid, List<String> ids) async {
    final b = await repo.creerDepuisModele(
        traitementUuid: traitementUuid, templateUuid: tpl);
    final lignee = (await repo.charger(b))!.definitions.keys.single;
    await repo.appliquer(
      b,
      LotBilan(valeurs: {
        lignee: ValeurMedias([for (final i in ids) MediaRef(i, 'jpg')]),
      }),
    );
    media.fichiers.addAll([for (final i in ids) 'bilans/$i']);
    return b;
  }

  setUp(() async {
    db = AppDatabase(NativeDatabase.memory());
    media = _MediaFaux();
    repo = BilanRepository(db, media: media);
    await db.customStatement(
        "INSERT INTO patients (uuid, nom, prenom, date_naissance, date_creation, date_mise_a_jour) "
        "VALUES ('p1', 'DUPONT', 'Jean', 0, 0, 0)");
    await traitement('t1');
    final modeles = TemplateRepository(db);
    tpl = await modeles.creer('Photos');
    await modeles.enregistrer(
      tpl,
      nom: 'Photos',
      definition: const TemplateDefinition(sections: [
        SectionModele(uuid: 's1', titre: 'S', elements: [
          ChampModele(uuid: 'c1', type: TypeChamp.photo, libelle: 'Face'),
        ]),
      ]),
    );
  });

  tearDown(() => db.close());

  group('tags de bilan', () {
    late BilanTagRepository tags;
    late String bilan;

    setUp(() async {
      tags = BilanTagRepository(db);
      bilan = await repo.creerDepuisModele(
          traitementUuid: 't1', templateUuid: tpl);
    });

    test('création sync-ready : uuid et dates ; modification met à jour la date',
        () async {
      final uuid = await tags.creer(nom: '  Urgent ', couleur: 0xFFF44336);
      final t = (await tags.getAll()).single;
      expect(t.uuid, uuid);
      expect(t.nom, 'Urgent');
      expect(t.dateCreation, isNotNull);

      await Future<void>.delayed(const Duration(milliseconds: 1100));
      await tags.modifier(uuid, nom: 'Très urgent', couleur: 1);
      final apres = (await tags.getAll()).single;
      expect(apres.nom, 'Très urgent');
      expect(apres.dateMiseAJour.isAfter(t.dateMiseAJour), isTrue);
      expect(apres.dateCreation, t.dateCreation);
    });

    test('lien immédiat, idempotent, retirable', () async {
      final a = await tags.creer(nom: 'A', couleur: 1);
      final b = await tags.creer(nom: 'B', couleur: 2);
      await tags.definirLien(bilan, a, applique: true);
      await tags.definirLien(bilan, a, applique: true); // sans doublon
      await tags.definirLien(bilan, b, applique: true);
      expect(
          [for (final t in await tags.watchTagsDuBilan(bilan).first) t.nom],
          ['A', 'B']);
      await tags.definirLien(bilan, a, applique: false);
      expect(
          [for (final t in await tags.watchTagsDuBilan(bilan).first) t.nom],
          ['B']);
      final lien = await db.select(db.bilanTagLiens).getSingle();
      expect(lien.uuid, isNotEmpty); // lien sync-ready
    });

    test('supprimer un tag le retire de tous les bilans', () async {
      final a = await tags.creer(nom: 'A', couleur: 1);
      final autre = await repo.creerDepuisModele(
          traitementUuid: 't1', templateUuid: tpl);
      await tags.definirLien(bilan, a, applique: true);
      await tags.definirLien(autre, a, applique: true);
      await tags.supprimer(a);
      expect(await db.select(db.bilanTagLiens).get(), isEmpty);
      expect(await tags.watchTagsDuBilan(bilan).first, isEmpty);
    });

    test('supprimer un bilan retire ses liens, pas le tag', () async {
      final a = await tags.creer(nom: 'A', couleur: 1);
      await tags.definirLien(bilan, a, applique: true);
      await repo.supprimer(bilan);
      expect(await db.select(db.bilanTagLiens).get(), isEmpty);
      expect(await tags.getAll(), hasLength(1));
    });

    test('un bilan copié ne reprend pas les tags', () async {
      final a = await tags.creer(nom: 'A', couleur: 1);
      await tags.definirLien(bilan, a, applique: true);
      final copie = await repo.copierBilan(sourceBilanUuid: bilan);
      expect(await tags.watchTagsDuBilan(copie).first, isEmpty);
    });
  });

  group('nettoyage des médias', () {
    test('supprimer un traitement supprime ses fichiers, pas ceux partagés',
        () async {
      await traitement('t2');
      await bilanAvecPhotos('t1', ['m1', 'm2']);
      await bilanAvecPhotos('t2', ['m2', 'm3']); // m2 cité par t1 et t2
      final traitements = TraitementRepository(db, bilans: repo);
      final id = (await (db.select(db.traitements)
                ..where((t) => t.uuid.equals('t1')))
              .getSingle())
          .id;

      await traitements.delete(id);
      expect(media.fichiers, {'bilans/m2', 'bilans/m3'});
    });

    test('supprimer un patient supprime les fichiers de tous ses traitements',
        () async {
      await traitement('t2');
      await bilanAvecPhotos('t1', ['m1']);
      await bilanAvecPhotos('t2', ['m2']);
      final patients = PatientRepository(db, media, bilans: repo);
      final id = (await db.select(db.patients).getSingle()).id;

      await patients.delete(id);
      expect(media.fichiers, isEmpty);
      expect(await db.select(db.bilanValeurs).get(), isEmpty);
    });

    test('sans service de bilans : suppression en base inchangée', () async {
      await bilanAvecPhotos('t1', ['m1']);
      final id = (await db.select(db.traitements).getSingle()).id;
      await TraitementRepository(db).delete(id);
      expect(await db.select(db.traitements).get(), isEmpty);
      expect(media.fichiers, {'bilans/m1'}); // rien nettoyé, sans erreur
    });
  });

  test('un fond porté seulement par la lignée d\'un champ reste référencé',
      () async {
    await db.into(db.fondsBodyChart).insert(FondsBodyChartCompanion.insert(
          uuid: 'f1',
          nom: 'Dos',
          origine: 'importe',
          imagePath: 'absent.png',
          dateCreation: DateTime(2026),
          dateMiseAJour: DateTime(2026),
        ));
    final modeles = TemplateRepository(db);
    final tplFond = await modeles.creer('Schéma');
    await modeles.enregistrer(
      tplFond,
      nom: 'Schéma',
      definition: const TemplateDefinition(sections: [
        SectionModele(uuid: 's1', titre: 'S', elements: [
          ChampModele(
              uuid: 'c1',
              type: TypeChamp.bodyChart,
              libelle: 'Douleurs',
              params: {'fondUuid': 'f1'}),
        ]),
      ]),
    );
    await repo.creerDepuisModele(traitementUuid: 't1', templateUuid: tplFond);
    // Modèle supprimé, aucune valeur : seule la lignée cite encore le fond.
    await modeles.supprimer(tplFond);

    final fonds = FondBodyChartRepository(db, media);
    expect(await fonds.nombreReferences('f1'), 1);
    expect(await fonds.supprimer('f1'), isFalse); // masqué, pas supprimé
  });
}
