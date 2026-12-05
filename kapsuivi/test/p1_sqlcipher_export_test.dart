// Prototype P1 (spec sauvegarde-restauration, design §11) : copie en clair d'une
// base SQLCipher par `ATTACH` + `sqlcipher_export`, puis réécriture chiffrée
// avec une AUTRE clé (celle de l'appareil restauré), avec le paquet `sqlite3`
// SQLCipher du projet.
//
// Critères : copie lisible sans clé ; réouverture avec la nouvelle clé ; comptes
// identiques ; `user_version`, vue SQL et intégrité conservés.
import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kapsuivi/core/database/app_database.dart';
import 'package:kapsuivi/features/sauvegarde/data/pass_repository.dart';
import 'package:sqlite3/sqlite3.dart' as sql;

String _pragmaCle(String hex) => "PRAGMA key = \"x'$hex'\";";

void main() {
  late Directory dir;
  final cle1 = 'ab' * 32;
  final cle2 = 'cd' * 32;

  setUp(() => dir = Directory.systemTemp.createTempSync('kapsuivi_p1_'));
  tearDown(() => dir.deleteSync(recursive: true));

  test('P1 : export en clair puis réécriture chiffrée avec une autre clé',
      () async {
    final prod = File('${dir.path}/prod.sqlite');
    final clair = File('${dir.path}/clair.sqlite');
    final restaure = File('${dir.path}/in_restaure.sqlite');

    // 1. Base « de production » chiffrée avec cle1 (schéma complet).
    var db = AppDatabase(
      NativeDatabase(prod, setup: (raw) => raw.execute(_pragmaCle(cle1))),
    );
    final pass = await PassRepository(db).obtenirOuGenerer();
    final instance = (await db.select(db.instances).getSingle()).instanceId;
    await db.close();

    // 2. Instantané en clair : ATTACH avec clé vide + sqlcipher_export.
    final src = sql.sqlite3.open(prod.path)..execute(_pragmaCle(cle1));
    final versionSource =
        src.select('PRAGMA user_version;').single.values.single as int;
    src.execute("ATTACH DATABASE '${clair.path}' AS plaintext KEY '';");
    src.select("SELECT sqlcipher_export('plaintext');");
    src.execute('DETACH DATABASE plaintext;');
    src.close();
    expect(versionSource, AppDatabase.versionSchema);

    // 3. La copie est lisible SANS clé, et réellement en clair sur le disque.
    final lecture = sql.sqlite3.open(clair.path);
    expect(
      lecture.select('SELECT secret FROM pass_sauvegarde;').single['secret'],
      pass.secret,
    );
    final versionClair =
        lecture.select('PRAGMA user_version;').single.values.single as int;
    lecture.close();
    expect(
      String.fromCharCodes(clair.readAsBytesSync()).contains(pass.secret),
      isTrue,
    );

    // 4. Réécriture chiffrée avec cle2 vers un nouveau fichier.
    final neuf = sql.sqlite3.open(restaure.path)..execute(_pragmaCle(cle2));
    neuf.execute("ATTACH DATABASE '${clair.path}' AS plaintext KEY '';");
    neuf.select("SELECT sqlcipher_export('main', 'plaintext');");
    // `user_version` pilote les migrations Drift : à recopier si non exporté.
    final versionApres =
        neuf.select('PRAGMA main.user_version;').single.values.single as int;
    if (versionApres != versionSource) {
      neuf.execute('PRAGMA main.user_version = $versionClair;');
    }
    neuf.execute('DETACH DATABASE plaintext;');
    neuf.close();

    // Illisible avec l'ancienne clé, sans clé ; le secret n'est plus en clair.
    expect(
      String.fromCharCodes(restaure.readAsBytesSync()).contains(pass.secret),
      isFalse,
    );
    final mauvaise = sql.sqlite3.open(restaure.path)..execute(_pragmaCle(cle1));
    expect(() => mauvaise.select('SELECT 1 FROM pass_sauvegarde;'),
        throwsA(isA<sql.SqliteException>()));
    mauvaise.close();

    // 5. Réouverture par l'application avec cle2 : mêmes données, pas de
    //    migration (user_version conservé), vue présente, base saine.
    db = AppDatabase(
      NativeDatabase(restaure, setup: (raw) => raw.execute(_pragmaCle(cle2))),
    );
    addTearDown(db.close);
    final rouvert = await PassRepository(db).lire();
    expect(rouvert!.uuid, pass.uuid);
    expect(rouvert.secret, pass.secret);
    expect((await db.select(db.instances).getSingle()).instanceId, instance);

    final version =
        (await db.customSelect('PRAGMA user_version;').getSingle()).data.values.single;
    expect(version, AppDatabase.versionSchema);

    final vues = await db
        .customSelect("SELECT name FROM sqlite_master WHERE type = 'view';")
        .get();
    expect(vues.map((v) => v.read<String>('name')), contains('v_valeurs_indicateur'));

    final integrite = await db.customSelect('PRAGMA integrity_check;').get();
    expect(integrite.single.data.values.single, 'ok');
    expect(await db.customSelect('PRAGMA foreign_key_check;').get(), isEmpty);
  });
}
