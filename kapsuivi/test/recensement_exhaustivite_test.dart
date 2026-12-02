// Garde d'exhaustivité du Recensement (spec sauvegarde-restauration, R6.4) :
// toute colonne texte de la base dont le nom évoque un chemin, un média ou un
// JSON doit être classée dans `Recensement.colonnesClassees`. Ajouter une telle
// colonne sans la classer fait échouer ce test, pour qu'aucun média ne soit
// oublié par la sauvegarde.
import 'package:drift/drift.dart' show DriftSqlType;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kapsuivi/core/database/app_database.dart';
import 'package:kapsuivi/features/sauvegarde/data/recensement.dart';

/// Noms de colonnes susceptibles de porter une référence de fichier ou de
/// média, directement ou dans un JSON.
final _suspect = RegExp(
  r'(path|chemin|media|image|photo|signature|avatar|fichier|file|(^|_)(url|uri)(_|$)|data|'
  r'json|structure|definition|params|snapshot|agencement|annotation|contenu|'
  r'blob)',
);

void main() {
  late AppDatabase db;

  setUp(() => db = AppDatabase(NativeDatabase.memory()));
  tearDown(() => db.close());

  test('toute colonne suspecte est classée dans le Recensement', () {
    final nonClassees = <String>[];
    for (final table in db.allTables) {
      for (final colonne in table.$columns) {
        if (colonne.type != DriftSqlType.string) continue;
        final cle = '${table.actualTableName}.${colonne.name}';
        if (_suspect.hasMatch(colonne.name) &&
            !Recensement.colonnesClassees.containsKey(cle)) {
          nonClassees.add(cle);
        }
      }
    }
    expect(
      nonClassees,
      isEmpty,
      reason: 'Colonnes pouvant référencer un média : classez-les dans '
          'Recensement.colonnesClassees (et recensez-les si besoin) : '
          '$nonClassees',
    );
  });

  test('le classement ne contient aucune colonne disparue', () {
    final existantes = {
      for (final table in db.allTables)
        for (final colonne in table.$columns)
          '${table.actualTableName}.${colonne.name}',
    };
    final perimees = Recensement.colonnesClassees.keys
        .where((k) => !existantes.contains(k))
        .toList();
    expect(perimees, isEmpty, reason: 'Entrées périmées : $perimees');
  });

  test('chaque colonne de chemin ou de média classée est effectivement lue',
      () {
    // Les colonnes qui désignent un fichier ou des identifiants de médias
    // doivent avoir un type de référence actif (pas `aucune`).
    for (final e in Recensement.colonnesClassees.entries) {
      final lit = e.value != TypeReference.aucune;
      final attendu = !{
        'traitement_champs_bilan.definition_score_figee',
        'bilans.agencement_snapshot',
        'scores.definition',
      }.contains(e.key);
      expect(lit, attendu, reason: e.key);
    }
  });
}
