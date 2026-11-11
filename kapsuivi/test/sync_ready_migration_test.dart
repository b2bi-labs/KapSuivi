// Migration v3 → v4 (dette sync-ready) : liens traitement→patient et
// traitement↔tag par `uuid`, identité stable du praticien. Vérifie le
// remplissage des nouvelles colonnes depuis un schéma v3 existant, puis le
// comportement des repositories sur le nouveau schéma.
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kapsuivi/core/database/app_database.dart';
import 'package:kapsuivi/features/settings/data/repositories/praticien_repository.dart';
import 'package:kapsuivi/features/traitements/data/repositories/traitement_repository.dart';

/// Schéma v3 (avant la migration) : liens par `id`, praticien sans uuid.
void _creerSchemaV3(dynamic raw) {
  raw.execute('''
    CREATE TABLE patients (
      id INTEGER PRIMARY KEY AUTOINCREMENT,
      uuid TEXT NOT NULL UNIQUE,
      nom TEXT NOT NULL,
      prenom TEXT NOT NULL,
      date_naissance INTEGER NOT NULL,
      numero_secu TEXT, email TEXT, sexe TEXT, medecin_traitant TEXT,
      antecedents TEXT, antecedents_familiaux TEXT, traitements_en_cours TEXT,
      activite_profession TEXT, loisirs TEXT, habitudes_consommation TEXT,
      avatar_path TEXT,
      date_creation INTEGER NOT NULL,
      date_mise_a_jour INTEGER NOT NULL,
      archive INTEGER NOT NULL DEFAULT 0 CHECK (archive IN (0, 1))
    );
    CREATE TABLE traitements (
      id INTEGER PRIMARY KEY AUTOINCREMENT,
      uuid TEXT NOT NULL UNIQUE,
      patient_id INTEGER NOT NULL REFERENCES patients (id) ON DELETE CASCADE,
      titre TEXT NOT NULL,
      date_debut INTEGER NOT NULL,
      date_fin INTEGER,
      notes_libres TEXT,
      date_creation INTEGER NOT NULL,
      date_mise_a_jour INTEGER NOT NULL
    );
    CREATE TABLE traitement_tags (
      id INTEGER PRIMARY KEY AUTOINCREMENT,
      uuid TEXT NOT NULL UNIQUE,
      nom TEXT NOT NULL,
      couleur INTEGER NOT NULL,
      date_creation INTEGER NOT NULL
    );
    CREATE TABLE traitement_tag_liens (
      traitement_id INTEGER NOT NULL REFERENCES traitements (id) ON DELETE CASCADE,
      tag_id INTEGER NOT NULL REFERENCES traitement_tags (id) ON DELETE CASCADE,
      PRIMARY KEY (traitement_id, tag_id)
    );
    CREATE TABLE praticiens (
      id INTEGER NOT NULL DEFAULT 1,
      nom_prenom TEXT NOT NULL,
      profession TEXT NOT NULL,
      adresse TEXT, telephone TEXT, messagerie_securisee TEXT, courriel TEXT,
      numero_adeli TEXT, numero_rpps TEXT, signature_path TEXT,
      date_mise_a_jour INTEGER NOT NULL,
      PRIMARY KEY (id)
    );
    INSERT INTO patients (id, uuid, nom, prenom, date_naissance, date_creation, date_mise_a_jour)
      VALUES (1, 'p-uuid-1', 'DUPONT', 'Jean', 0, 0, 0),
             (2, 'p-uuid-2', 'MARTIN', 'Anne', 0, 0, 0);
    INSERT INTO traitements (id, uuid, patient_id, titre, date_debut, date_creation, date_mise_a_jour)
      VALUES (10, 't-uuid-1', 1, 'Lombalgie', 0, 0, 0),
             (20, 't-uuid-2', 2, 'Epaule', 0, 0, 0);
    INSERT INTO traitement_tags (id, uuid, nom, couleur, date_creation)
      VALUES (100, 'g-uuid-a', 'A', 1, 0), (200, 'g-uuid-b', 'B', 2, 0);
    INSERT INTO traitement_tag_liens (traitement_id, tag_id)
      VALUES (10, 100), (10, 200), (20, 200);
    INSERT INTO praticiens (id, nom_prenom, profession, date_mise_a_jour)
      VALUES (1, 'DURAND Paul', 'Kinésithérapeute', 1700000000);
    -- Parents minimaux des liens de tags de bilan (seules les colonnes
    -- utiles à la clé étrangère sont nécessaires pour ce test).
    CREATE TABLE bilans (id INTEGER PRIMARY KEY AUTOINCREMENT, uuid TEXT NOT NULL UNIQUE);
    CREATE TABLE bilan_tags (
      id INTEGER PRIMARY KEY AUTOINCREMENT,
      uuid TEXT NOT NULL UNIQUE,
      nom TEXT NOT NULL, couleur INTEGER NOT NULL,
      date_creation INTEGER NOT NULL, date_mise_a_jour INTEGER NOT NULL
    );
    CREATE TABLE bilan_tag_liens (
      bilan_uuid TEXT NOT NULL REFERENCES bilans (uuid) ON DELETE CASCADE,
      tag_uuid TEXT NOT NULL REFERENCES bilan_tags (uuid) ON DELETE CASCADE,
      PRIMARY KEY (bilan_uuid, tag_uuid)
    );
    INSERT INTO bilans (id, uuid) VALUES (1, 'b-uuid-1'), (2, 'b-uuid-2');
    INSERT INTO bilan_tags (id, uuid, nom, couleur, date_creation, date_mise_a_jour)
      VALUES (1, 'bt-uuid-1', 'À envoyer', 1, 0, 0);
    INSERT INTO bilan_tag_liens (bilan_uuid, tag_uuid)
      VALUES ('b-uuid-1', 'bt-uuid-1'), ('b-uuid-2', 'bt-uuid-1');
    PRAGMA user_version = 3;
  ''');
}

void main() {
  group('migration v3 → v4', () {
    late AppDatabase db;

    setUp(() {
      db = AppDatabase(NativeDatabase.memory(setup: _creerSchemaV3));
    });
    tearDown(() async => db.close());

    test('les traitements pointent vers le patient par uuid', () async {
      final rows = await db.select(db.traitements).get();
      final parId = {for (final t in rows) t.id: t.patientUuid};
      expect(parId, {10: 'p-uuid-1', 20: 'p-uuid-2'});
      expect(rows.map((t) => t.titre).toSet(), {'Lombalgie', 'Epaule'});
    });

    test('les liens de tags sont convertis en uuid, sans perte', () async {
      final rows = await db.select(db.traitementTagLiens).get();
      expect(
        rows.map((l) => (l.traitementUuid, l.tagUuid)).toSet(),
        {
          ('t-uuid-1', 'g-uuid-a'),
          ('t-uuid-1', 'g-uuid-b'),
          ('t-uuid-2', 'g-uuid-b'),
        },
      );
    });

    test('le praticien reçoit un uuid v4 et une date de création', () async {
      final p = await PraticienRepository(db).get();
      expect(p, isNotNull);
      expect(p!.nomPrenom, 'DURAND Paul');
      expect(
        p.uuid,
        matches(RegExp(
            r'^[0-9a-f]{8}-[0-9a-f]{4}-4[0-9a-f]{3}-[89ab][0-9a-f]{3}-[0-9a-f]{12}$')),
      );
      expect(p.dateCreation, p.dateMiseAJour);
    });

    test('les liens de tags de bilan reçoivent uuid distincts et dates',
        () async {
      final rows = await db.select(db.bilanTagLiens).get();
      expect(rows, hasLength(2));
      expect(rows.map((l) => (l.bilanUuid, l.tagUuid)).toSet(),
          {('b-uuid-1', 'bt-uuid-1'), ('b-uuid-2', 'bt-uuid-1')});
      final v4 = RegExp(
          r'^[0-9a-f]{8}-[0-9a-f]{4}-4[0-9a-f]{3}-[89ab][0-9a-f]{3}-[0-9a-f]{12}$');
      for (final l in rows) {
        expect(l.uuid, matches(v4));
        expect(l.dateCreation.year, greaterThan(2020));
        expect(l.dateMiseAJour, l.dateCreation);
      }
      expect(rows.map((l) => l.uuid).toSet(), hasLength(2));
    });

    test('les clés étrangères référencent les colonnes uuid', () async {
      Future<Set<String>> cibles(String table) async {
        final rows = await db
            .customSelect('PRAGMA foreign_key_list($table)')
            .get();
        return rows
            .map((r) => '${r.read<String>('table')}.${r.read<String>('to')}')
            .toSet();
      }

      expect(await cibles('traitements'), {'patients.uuid'});
      expect(await cibles('traitement_tag_liens'),
          {'traitements.uuid', 'traitement_tags.uuid'});
      final violations =
          await db.customSelect('PRAGMA foreign_key_check').get();
      expect(violations, isEmpty);
    });

    test('la suppression d\'un patient cascade par uuid', () async {
      await db.customStatement("DELETE FROM patients WHERE uuid = 'p-uuid-1'");
      expect((await db.select(db.traitements).get()).map((t) => t.id), [20]);
      expect(
        (await db.select(db.traitementTagLiens).get())
            .map((l) => l.traitementUuid)
            .toSet(),
        {'t-uuid-2'},
      );
    });
  });

  group('repositories sur schéma neuf', () {
    late AppDatabase db;

    setUp(() {
      db = AppDatabase(NativeDatabase.memory());
    });
    tearDown(() async => db.close());

    test('praticien : uuid et dateCreation conservés à la mise à jour',
        () async {
      final repo = PraticienRepository(db);
      await repo.save(nomPrenom: 'DURAND Paul', profession: 'Kiné');
      final avant = (await repo.get())!;
      await repo.save(
          nomPrenom: 'DURAND Paul', profession: 'Kiné', telephone: '0102');
      final apres = (await repo.get())!;
      expect(apres.uuid, avant.uuid);
      expect(apres.dateCreation, avant.dateCreation);
      expect(apres.telephone, '0102');
      expect(await db.select(db.praticiens).get(), hasLength(1));
    });

    test('traitement : création et remplacement des tags par uuid', () async {
      await db.customStatement(
          "INSERT INTO patients (uuid, nom, prenom, date_naissance, date_creation, date_mise_a_jour) "
          "VALUES ('p1', 'DUPONT', 'Jean', 0, 0, 0)");
      await db.customStatement(
          "INSERT INTO traitement_tags (uuid, nom, couleur, date_creation) "
          "VALUES ('ga', 'A', 1, 0), ('gb', 'B', 2, 0)");
      final repo = TraitementRepository(db);

      final id = await repo.create(
          patientUuid: 'p1', titre: 'Lombalgie', tagUuids: ['ga']);
      final t = (await db.select(db.traitements).get()).single;
      expect(t.id, id);
      expect(t.patientUuid, 'p1');
      expect((await repo.watchTagsForTraitement(t.uuid).first).map((g) => g.uuid),
          ['ga']);

      await repo.updateTraitement(t, tagUuids: ['gb']);
      expect((await repo.watchTagsForTraitement(t.uuid).first).map((g) => g.uuid),
          ['gb']);

      final liste = await repo.watchByPatient('p1').first;
      expect(liste.single.tags.map((g) => g.uuid), ['gb']);

      await repo.delete(t.id);
      expect(await db.select(db.traitementTagLiens).get(), isEmpty);
    });
  });
}
