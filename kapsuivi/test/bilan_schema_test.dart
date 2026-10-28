// Vérifie que le schéma du Bilan (Phase 2a, tâche #1) s'instancie correctement :
// toutes les tables sont créées, la vue de suivi existe, et les FK par uuid
// sont bien appliquées (PRAGMA foreign_keys). Base native en mémoire.
import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kapsuivi/core/database/app_database.dart';

void main() {
  late AppDatabase db;

  setUp(() {
    db = AppDatabase(NativeDatabase.memory(setup: (raw) {
      raw.execute('PRAGMA foreign_keys = ON;');
    }));
  });

  tearDown(() async {
    await db.close();
  });

  Future<Set<String>> objectsOfType(String type) async {
    final rows = await db
        .customSelect(
          "SELECT name FROM sqlite_master WHERE type = ? AND name NOT LIKE 'sqlite_%'",
          variables: [Variable<String>(type)],
        )
        .get();
    return rows.map((r) => r.read<String>('name')).toSet();
  }

  test('toutes les tables du Bilan sont créées', () async {
    final tables = await objectsOfType('table');
    expect(
      tables,
      containsAll(<String>[
        'templates',
        'scores',
        'fonds_body_chart',
        'traitement_champs_bilan',
        'bilans',
        'bilan_valeurs',
        'sessions_suivi',
        'suivi_valeurs',
        'bilan_tags',
        'bilan_tag_liens',
      ]),
    );
  });

  test('la vue v_valeurs_indicateur existe', () async {
    final views = await objectsOfType('view');
    expect(views, contains('v_valeurs_indicateur'));
  });

  test('la vue est interrogeable (UNION ALL compile)', () async {
    final rows = await db
        .customSelect('SELECT * FROM v_valeurs_indicateur')
        .get();
    expect(rows, isEmpty);
  });

  test('les FK par uuid sont appliquées (insert orphelin rejeté)', () async {
    // Insérer un bilan rattaché à un traitement inexistant doit échouer.
    await expectLater(
      db.customStatement(
        "INSERT INTO bilans (uuid, traitement_uuid, titre, date, "
        "agencement_snapshot, date_creation, date_mise_a_jour) "
        "VALUES ('b1', 'traitement-inexistant', 'T', 0, '{}', 0, 0)",
      ),
      throwsA(isA<Exception>()),
    );
  });
}
