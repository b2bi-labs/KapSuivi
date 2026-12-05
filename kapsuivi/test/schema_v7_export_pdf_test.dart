// Schéma 7 : choix d'export PDF mémorisés par traitement (colonnes
// `export_pdf_*` de `traitements`). Migration depuis un schéma 6 avec des
// données, sans perte (`.kiro/steering/evolution-donnees.md`).
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kapsuivi/core/database/app_database.dart';
import 'package:kapsuivi/features/traitements/data/models/choix_export_pdf.dart';
import 'package:kapsuivi/features/traitements/data/repositories/traitement_repository.dart';

void main() {
  test('migration 6 → 7 : données conservées, nouveaux champs par défaut',
      () async {
    final db = AppDatabase(NativeDatabase.memory(setup: (raw) {
      // Schéma 6 de `patients` (réduit à ce qu'exige la FK) et de
      // `traitements` (sans les colonnes `export_pdf_*`).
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
          date_creation INTEGER NOT NULL,
          date_mise_a_jour INTEGER NOT NULL
        );
        -- Tables lues par les index ajoutés au schéma 8 (la migration
        -- 6 → 7 → 8 s'exécute d'une traite à l'ouverture).
        CREATE TABLE bilans (
          id INTEGER PRIMARY KEY AUTOINCREMENT,
          uuid TEXT NOT NULL UNIQUE,
          traitement_uuid TEXT NOT NULL
        );
        CREATE TABLE bilan_tag_liens (
          uuid TEXT NOT NULL UNIQUE,
          bilan_uuid TEXT NOT NULL,
          tag_uuid TEXT NOT NULL
        );
        CREATE TABLE traitement_tag_liens (
          traitement_uuid TEXT NOT NULL,
          tag_uuid TEXT NOT NULL
        );
        INSERT INTO patients (uuid) VALUES ('p1');
        INSERT INTO traitements
          (uuid, patient_uuid, titre, date_debut, notes_libres, date_creation, date_mise_a_jour)
        VALUES ('t1', 'p1', 'Lombalgie', 1000, 'note', 1000, 1000);
        PRAGMA user_version = 6;
      ''');
    }));
    addTearDown(db.close);

    final t = await db.select(db.traitements).getSingle();
    expect(t.uuid, 't1');
    expect(t.patientUuid, 'p1');
    expect(t.titre, 'Lombalgie');
    expect(t.notesLibres, 'note');
    expect(t.exportPdfNote, isNull);
    expect(t.exportPdfAnnexesScores, isFalse);
    expect(t.exportPdfIgnorerVides, isTrue);

    final fk = await db.customSelect('PRAGMA foreign_key_check').get();
    expect(fk, isEmpty);
  });

  test('choix d\'export : enregistrés, relus, sans toucher au titre', () async {
    final db = AppDatabase(NativeDatabase.memory());
    addTearDown(db.close);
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
    final repo = TraitementRepository(db);

    expect(await repo.lireChoixExportPdf('t1'), const ChoixExportPdf());
    expect(await repo.lireChoixExportPdf('inconnu'), isNull);

    final perime = await db.select(db.traitements).getSingle();
    const choix = ChoixExportPdf(
        texte: 'Bonjour,\nci-joint le bilan.',
        annexesScores: true,
        ignorerChampsVides: true);
    await repo.enregistrerChoixExportPdf('t1', choix);
    expect(await repo.lireChoixExportPdf('t1'), choix);

    // Un objet Traitement périmé (lu avant) ne doit pas effacer le choix.
    await repo.updateTraitement(perime.copyWith(titre: 'Cervicalgie'));
    expect(await repo.lireChoixExportPdf('t1'), choix);
    expect((await db.select(db.traitements).getSingle()).titre, 'Cervicalgie');

    // Note vidée : plus de note.
    await repo.enregistrerChoixExportPdf('t1', const ChoixExportPdf());
    expect((await db.select(db.traitements).getSingle()).exportPdfNote, isNull);
  });
}
