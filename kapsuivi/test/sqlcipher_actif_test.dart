// Vérifie que le moteur SQLite embarqué est bien SQLCipher (hooks, pubspec) :
// une base créée avec une clé n'est lisible qu'avec cette clé.
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:sqlite3/sqlite3.dart';

void main() {
  test('SQLCipher actif : base chiffrée illisible sans la bonne clé', () {
    final dossier = Directory.systemTemp.createTempSync('kapsuivi_cipher_');
    final fichier = '${dossier.path}/test.sqlite';
    addTearDown(() => dossier.deleteSync(recursive: true));
    final cle = "PRAGMA key = \"x'${'ab' * 32}'\";";

    final db = sqlite3.open(fichier);
    db.execute(cle);
    final version = db.select('PRAGMA cipher_version;');
    expect(version, isNotEmpty, reason: 'cipher_version vide : SQLCipher absent');
    db.execute('CREATE TABLE t(v TEXT); INSERT INTO t VALUES (\'secret\');');
    db.close();

    // Sans clé : illisible.
    final sansCle = sqlite3.open(fichier);
    expect(() => sansCle.select('SELECT * FROM t;'), throwsA(isA<SqliteException>()));
    sansCle.close();

    // Mauvaise clé : illisible.
    final mauvaise = sqlite3.open(fichier);
    mauvaise.execute("PRAGMA key = \"x'${'cd' * 32}'\";");
    expect(() => mauvaise.select('SELECT * FROM t;'), throwsA(isA<SqliteException>()));
    mauvaise.close();

    // Bonne clé : lisible.
    final bonne = sqlite3.open(fichier);
    bonne.execute(cle);
    expect(bonne.select('SELECT v FROM t;').single['v'], 'secret');
    bonne.close();

    // Le contenu n'apparaît pas en clair sur le disque.
    expect(String.fromCharCodes(File(fichier).readAsBytesSync()).contains('secret'), isFalse);
  });
}
