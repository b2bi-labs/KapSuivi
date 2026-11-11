// Migration v4 → v5 : réparation d'une base déjà en v4 dont `bilan_tag_liens`
// n'a ni `uuid` ni dates (build intermédiaire du schéma 4). Les liens
// existants sont conservés et l'écriture d'un lien redevient possible.
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kapsuivi/core/database/app_database.dart';
import 'package:kapsuivi/features/bilan/data/repositories/bilan_tag_repository.dart';

/// Parents minimaux + ancienne `bilan_tag_liens` (sans uuid), version 4.
void _creerBaseV4Incomplete(dynamic raw) {
  raw.execute('''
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
    INSERT INTO bilans (id, uuid) VALUES (1, 'b1'), (2, 'b2');
    INSERT INTO bilan_tags (id, uuid, nom, couleur, date_creation, date_mise_a_jour)
      VALUES (1, 'bt1', 'Urgent', 1, 0, 0);
    INSERT INTO bilan_tag_liens (bilan_uuid, tag_uuid) VALUES ('b1', 'bt1');
    PRAGMA user_version = 4;
  ''');
}

void main() {
  late AppDatabase db;

  setUp(() => db = AppDatabase(NativeDatabase.memory(setup: _creerBaseV4Incomplete)));
  tearDown(() async => db.close());

  test('le lien existant reçoit uuid et dates, sans perte', () async {
    final liens = await db.select(db.bilanTagLiens).get();
    expect(liens, hasLength(1));
    expect(liens.single.bilanUuid, 'b1');
    expect(liens.single.tagUuid, 'bt1');
    expect(liens.single.uuid, isNotEmpty);
  });

  test('appliquer un tag fonctionne à nouveau', () async {
    final repo = BilanTagRepository(db);
    await repo.definirLien('b2', 'bt1', applique: true);
    final liens = await db.select(db.bilanTagLiens).get();
    expect(liens.map((l) => l.bilanUuid).toSet(), {'b1', 'b2'});
    expect(liens.map((l) => l.uuid).toSet(), hasLength(2));
  });
}
