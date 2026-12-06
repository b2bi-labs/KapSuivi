// Schéma 9 : mémo et suivi du traitement (tables `traitement_memo_patient` et
// `suivi_notes`). Migration depuis un schéma 8 avec des données, sans perte
// (`.kiro/steering/evolution-donnees.md`).
import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kapsuivi/core/database/app_database.dart';

void main() {
  test('migration 8 → 9 : données conservées, tables vides, index créé',
      () async {
    final db = AppDatabase(NativeDatabase.memory(setup: (raw) {
      // Schéma 8 réduit aux tables nécessaires à la lecture et aux FK.
      raw.execute('''
        CREATE TABLE patients (
          id INTEGER PRIMARY KEY AUTOINCREMENT,
          uuid TEXT NOT NULL UNIQUE
        );
        CREATE TABLE traitements (
          id INTEGER PRIMARY KEY AUTOINCREMENT,
          uuid TEXT NOT NULL UNIQUE,
          patient_uuid TEXT NOT NULL REFERENCES patients (uuid) ON DELETE CASCADE,
          titre TEXT NOT NULL,
          date_debut INTEGER NOT NULL,
          date_fin INTEGER NULL,
          notes_libres TEXT NULL,
          export_pdf_note TEXT NULL,
          export_pdf_annexes_scores INTEGER NOT NULL DEFAULT 0,
          export_pdf_ignorer_vides INTEGER NOT NULL DEFAULT 1,
          date_creation INTEGER NOT NULL,
          date_mise_a_jour INTEGER NOT NULL
        );
        INSERT INTO patients (uuid) VALUES ('p1');
        INSERT INTO traitements
          (uuid, patient_uuid, titre, date_debut, notes_libres, date_creation,
           date_mise_a_jour)
        VALUES ('t1', 'p1', 'Lombalgie', 1000, 'Allergie latex', 1000, 1000);
        PRAGMA user_version = 8;
      ''');
    }));
    addTearDown(db.close);

    // Ouverture = migration. Données existantes intactes, note comprise.
    final t = await db.select(db.traitements).getSingle();
    expect(t.uuid, 't1');
    expect(t.notesLibres, 'Allergie latex');

    // Tables créées, vides, utilisables.
    expect(await db.select(db.traitementMemoPatient).get(), isEmpty);
    expect(await db.select(db.suiviNotes).get(), isEmpty);
    final maintenant = DateTime(2026, 3, 1);
    await db.into(db.suiviNotes).insert(SuiviNotesCompanion.insert(
          uuid: 'n1',
          traitementUuid: 't1',
          dateNote: maintenant,
          texte: const Value('Bonne évolution'),
          dateCreation: maintenant,
          dateMiseAJour: maintenant,
        ));
    expect((await db.select(db.suiviNotes).getSingle()).texte,
        'Bonne évolution');

    final index = await db
        .customSelect("SELECT name FROM sqlite_master WHERE type = 'index'")
        .get();
    expect(index.map((r) => r.read<String>('name')),
        contains('idx_suivi_notes_traitement'));

    expect(await db.customSelect('PRAGMA foreign_key_check').get(), isEmpty);
  });

  group('base neuve', () {
    late AppDatabase db;
    final maintenant = DateTime(2026, 3, 1);

    setUp(() async {
      db = AppDatabase(NativeDatabase.memory());
      await db.customStatement(
          "INSERT INTO patients (uuid, nom, prenom, date_naissance, date_creation, date_mise_a_jour) "
          "VALUES ('p1', 'DUPONT', 'Jean', 0, 0, 0)");
      await db.into(db.traitements).insert(TraitementsCompanion.insert(
            uuid: 't1',
            patientUuid: 'p1',
            titre: 'Lombalgie',
            dateDebut: maintenant,
            dateCreation: maintenant,
            dateMiseAJour: maintenant,
          ));
    });
    tearDown(() => db.close());

    test('version 9', () {
      expect(AppDatabase.versionSchema, 9);
    });

    test('une note sans texte ni photo est refusée par la base (R4.5)',
        () async {
      await expectLater(
        db.into(db.suiviNotes).insert(SuiviNotesCompanion.insert(
              uuid: 'vide',
              traitementUuid: 't1',
              dateNote: maintenant,
              dateCreation: maintenant,
              dateMiseAJour: maintenant,
            )),
        throwsA(anything),
      );
      // Photo seule : acceptée.
      await db.into(db.suiviNotes).insert(SuiviNotesCompanion.insert(
            uuid: 'photo',
            traitementUuid: 't1',
            dateNote: maintenant,
            photoId: const Value('img1'),
            dateCreation: maintenant,
            dateMiseAJour: maintenant,
          ));
      expect(await db.select(db.suiviNotes).get(), hasLength(1));
    });

    test('un couple (traitement, champ patient) est unique', () async {
      Future<void> ajouter(String uuid) =>
          db.into(db.traitementMemoPatient).insert(
                TraitementMemoPatientCompanion.insert(
                  uuid: uuid,
                  traitementUuid: 't1',
                  champPatient: 'nom',
                  dateCreation: maintenant,
                  dateMiseAJour: maintenant,
                ),
              );
      await ajouter('m1');
      await expectLater(ajouter('m2'), throwsA(anything));
    });

    test('supprimer le traitement supprime ses notes et ses choix mémo',
        () async {
      await db.into(db.suiviNotes).insert(SuiviNotesCompanion.insert(
            uuid: 'n1',
            traitementUuid: 't1',
            dateNote: maintenant,
            texte: const Value('x'),
            dateCreation: maintenant,
            dateMiseAJour: maintenant,
          ));
      await db.into(db.traitementMemoPatient).insert(
            TraitementMemoPatientCompanion.insert(
              uuid: 'm1',
              traitementUuid: 't1',
              champPatient: 'nom',
              dateCreation: maintenant,
              dateMiseAJour: maintenant,
            ),
          );
      await db.customStatement("DELETE FROM traitements WHERE uuid = 't1'");
      expect(await db.select(db.suiviNotes).get(), isEmpty);
      expect(await db.select(db.traitementMemoPatient).get(), isEmpty);
    });

    test('une note ne peut pas référencer un traitement absent', () async {
      await expectLater(
        db.into(db.suiviNotes).insert(SuiviNotesCompanion.insert(
              uuid: 'n',
              traitementUuid: 'inconnu',
              dateNote: maintenant,
              texte: const Value('x'),
              dateCreation: maintenant,
              dateMiseAJour: maintenant,
            )),
        throwsA(anything),
      );
    });
  });
}
