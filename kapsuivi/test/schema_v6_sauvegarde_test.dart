// Schéma 6 : tables `pass_sauvegarde` et `instance` (spec
// sauvegarde-restauration, R15.1). Création neuve ; les migrations depuis les schémas 1 à 5 ont été retirées.
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kapsuivi/core/database/app_database.dart';

void main() {
  test('base neuve : instance créée, aucun pass', () async {
    final db = AppDatabase(NativeDatabase.memory());
    addTearDown(db.close);

    final instances = await db.select(db.instances).get();
    expect(instances, hasLength(1));
    expect(instances.single.id, 1);
    expect(instances.single.instanceId, hasLength(36)); // UUID v4
    expect(await db.select(db.passSauvegardes).get(), isEmpty);
  });

  test('schéma antérieur à la version 6 : refusé, rien n\'est modifié', () async {
    final db = AppDatabase(NativeDatabase.memory(setup: (raw) {
      raw.execute('''
        CREATE TABLE patients_marqueur (x INTEGER);
        INSERT INTO patients_marqueur VALUES (1);
        PRAGMA user_version = 5;
      ''');
    }));
    addTearDown(db.close);

    await expectLater(
      db.customSelect('SELECT 1').get(),
      throwsA(isA<SchemaTropAncienException>()),
    );
  });
  test('deux installations ont des instanceId différents', () async {
    final a = AppDatabase(NativeDatabase.memory());
    final b = AppDatabase(NativeDatabase.memory());
    addTearDown(a.close);
    addTearDown(b.close);
    final ia = (await a.select(a.instances).getSingle()).instanceId;
    final ib = (await b.select(b.instances).getSingle()).instanceId;
    expect(ia, isNot(ib));
  });
}
