// Schéma 8 : requêtes favorites du module Documents. Migration depuis un
// schéma 7 avec des données, sans perte (`.kiro/steering/evolution-donnees.md`).
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kapsuivi/core/database/app_database.dart';
import 'package:kapsuivi/features/bilan/data/models/statut_bilan.dart';
import 'package:kapsuivi/features/documents/data/models/filtre_documents.dart';
import 'package:kapsuivi/features/documents/data/repositories/requete_document_repository.dart';

void main() {
  test('migration 7 → 8 : données conservées, table vide, index créés',
      () async {
    final db = AppDatabase(NativeDatabase.memory(setup: (raw) {
      // Schéma 7 réduit aux colonnes exigées par les FK et la lecture.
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
        CREATE TABLE traitement_tags (
          id INTEGER PRIMARY KEY AUTOINCREMENT,
          uuid TEXT NOT NULL UNIQUE
        );
        CREATE TABLE traitement_tag_liens (
          traitement_uuid TEXT NOT NULL REFERENCES traitements (uuid) ON DELETE CASCADE,
          tag_uuid TEXT NOT NULL REFERENCES traitement_tags (uuid) ON DELETE CASCADE,
          PRIMARY KEY (traitement_uuid, tag_uuid)
        );
        CREATE TABLE bilans (
          id INTEGER PRIMARY KEY AUTOINCREMENT,
          uuid TEXT NOT NULL UNIQUE,
          traitement_uuid TEXT NOT NULL REFERENCES traitements (uuid) ON DELETE CASCADE,
          titre TEXT NOT NULL,
          date INTEGER NOT NULL,
          statut TEXT NOT NULL DEFAULT 'a_completer',
          agencement_snapshot TEXT NOT NULL,
          date_creation INTEGER NOT NULL,
          date_mise_a_jour INTEGER NOT NULL
        );
        CREATE TABLE bilan_tags (
          id INTEGER PRIMARY KEY AUTOINCREMENT,
          uuid TEXT NOT NULL UNIQUE
        );
        CREATE TABLE bilan_tag_liens (
          uuid TEXT NOT NULL UNIQUE,
          bilan_uuid TEXT NOT NULL REFERENCES bilans (uuid) ON DELETE CASCADE,
          tag_uuid TEXT NOT NULL REFERENCES bilan_tags (uuid) ON DELETE CASCADE,
          date_creation INTEGER NOT NULL,
          date_mise_a_jour INTEGER NOT NULL,
          PRIMARY KEY (bilan_uuid, tag_uuid)
        );
        INSERT INTO patients (uuid) VALUES ('p1');
        INSERT INTO traitements
          (uuid, patient_uuid, titre, date_debut, date_creation, date_mise_a_jour)
        VALUES ('t1', 'p1', 'Lombalgie', 1000, 1000, 1000);
        INSERT INTO bilans
          (uuid, traitement_uuid, titre, date, statut, agencement_snapshot,
           date_creation, date_mise_a_jour)
        VALUES ('b1', 't1', 'Bilan initial', 2000, 'a_envoyer', '{}', 1000, 1000);
        INSERT INTO bilan_tags (uuid) VALUES ('g1');
        INSERT INTO bilan_tag_liens
          (uuid, bilan_uuid, tag_uuid, date_creation, date_mise_a_jour)
        VALUES ('l1', 'b1', 'g1', 1000, 1000);
        PRAGMA user_version = 7;
      ''');
    }));
    addTearDown(db.close);

    // Ouverture = migration.
    final b = await db.select(db.bilans).getSingle();
    expect(b.uuid, 'b1');
    expect(b.titre, 'Bilan initial');
    expect(b.statut, 'a_envoyer');
    expect(await db.select(db.bilanTagLiens).get(), hasLength(1));

    // Table créée, vide, utilisable.
    expect(await db.select(db.requetesDocuments).get(), isEmpty);
    final repo = RequeteDocumentRepository(db);
    final uuid = await repo.creer(
        'À envoyer', const FiltreDocuments(statuts: {StatutBilan.aEnvoyer}));
    final r = await db.select(db.requetesDocuments).getSingle();
    expect(r.uuid, uuid);

    // Index présents.
    final index = await db
        .customSelect("SELECT name FROM sqlite_master WHERE type = 'index'")
        .get();
    final noms = index.map((r) => r.read<String>('name')).toSet();
    expect(
        noms,
        containsAll([
          'idx_bilans_traitement',
          'idx_traitements_patient',
          'idx_bilan_tag_liens_tag',
          'idx_traitement_tag_liens_tag',
        ]));

    expect(await db.customSelect('PRAGMA foreign_key_check').get(), isEmpty);
  });

  test('base neuve : table et index du schéma 8 présents', () async {
    final db = AppDatabase(NativeDatabase.memory());
    addTearDown(db.close);
    expect(AppDatabase.versionSchema, greaterThanOrEqualTo(8));
    expect(await db.select(db.requetesDocuments).get(), isEmpty);
    final index = await db
        .customSelect("SELECT name FROM sqlite_master WHERE name LIKE 'idx_%'")
        .get();
    expect(index.length, greaterThanOrEqualTo(4));
  });

  group('RequeteDocumentRepository', () {
    late AppDatabase db;
    late RequeteDocumentRepository repo;

    setUp(() {
      db = AppDatabase(NativeDatabase.memory());
      repo = RequeteDocumentRepository(db);
    });
    tearDown(() => db.close());

    test('créer, relire le filtre, renommer, remplacer, supprimer', () async {
      const f = FiltreDocuments(
          statuts: {StatutBilan.aEnvoyer},
          etatTraitement: EtatTraitement.actif,
          ordreInverse: true);
      final uuid = await repo.creer('  À envoyer  ', f);
      var r = (await repo.getAll()).single;
      expect(r.uuid, uuid);
      expect(r.nom, 'À envoyer');
      expect(FiltreDocuments.decode(r.filtre), f);

      await repo.renommer(uuid, 'Actifs à envoyer');
      await repo.remplacerFiltre(uuid, const FiltreDocuments(nom: 'épaule'));
      r = (await repo.getAll()).single;
      expect(r.nom, 'Actifs à envoyer');
      expect(FiltreDocuments.decode(r.filtre).nom, 'épaule');
      expect(r.uuid, uuid);
      expect(r.dateMiseAJour.isBefore(r.dateCreation), isFalse);

      await repo.supprimer(uuid);
      expect(await repo.getAll(), isEmpty);
    });

    test('tri par nom sans accents ni casse ; doublons tolérés en base',
        () async {
      await repo.creer('zèbre', const FiltreDocuments());
      await repo.creer('Étape', const FiltreDocuments());
      await repo.creer('abc', const FiltreDocuments());
      await repo.creer('ABC', const FiltreDocuments());
      final noms = (await repo.getAll()).map((r) => r.nom).toList();
      expect(noms, ['abc', 'ABC', 'Étape', 'zèbre']);
    });

    test('trouverParNom ignore casse et accents, et l\'uuid exclu', () async {
      final u = await repo.creer('À envoyer', const FiltreDocuments());
      expect((await repo.trouverParNom('a ENVOYER'))?.uuid, u);
      expect(await repo.trouverParNom('a envoyer', sauf: u), isNull);
      expect(await repo.trouverParNom('autre'), isNull);
    });

    test('nom vide ou trop long refusé', () async {
      expect(() => repo.creer('   ', const FiltreDocuments()),
          throwsArgumentError);
      expect(() => repo.creer('x' * 61, const FiltreDocuments()),
          throwsArgumentError);
    });
  });
}
