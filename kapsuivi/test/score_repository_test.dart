import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kapsuivi/core/database/app_database.dart';
import 'package:kapsuivi/features/bilan/data/models/score_definition.dart';
import 'package:kapsuivi/features/bilan/data/repositories/score_repository.dart';

void main() {
  late AppDatabase db;
  late ScoreRepository repo;

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
    repo = ScoreRepository(db);
  });

  tearDown(() => db.close());

  Future<Score?> lire(String uuid) => repo.watchByUuid(uuid).first;

  const def = ScoreDefinition(sousChamps: [
    SousChampScore(
        id: 'r1',
        libelle: 'Total',
        type: TypeSousChamp.resultat,
        formule: '1 + 1'),
  ]);

  test('création puis sauvegarde complète (nom + définition)', () async {
    final uuid = await repo.creer('  Constant  ');
    expect((await lire(uuid))!.nom, 'Constant');

    await repo.enregistrer(uuid, nom: 'Constant-Murley', definition: def);

    final s = (await lire(uuid))!;
    expect(s.nom, 'Constant-Murley');
    expect(ScoreDefinition.decode(s.definition).resultats.single.formule,
        '1 + 1');
  });

  test('duplication : nouvel uuid, définition copiée', () async {
    final uuid = await repo.creer('Score A');
    await repo.enregistrerDefinition(uuid, def);
    final copie = await repo.dupliquer((await lire(uuid))!);

    final s = (await lire(copie))!;
    expect(copie, isNot(uuid));
    expect(s.nom, 'Score A (copie)');
    expect(ScoreDefinition.decode(s.definition).encode(), def.encode());
  });

  test('suppression autorisée si aucun modèle ne l\'utilise', () async {
    final uuid = await repo.creer('Score B');
    await repo.supprimer(uuid);
    expect(await lire(uuid), isNull);
  });

  test('suppression refusée si un modèle utilise le score', () async {
    final uuid = await repo.creer('Score C');
    final now = DateTime.now();
    await db.into(db.templates).insert(TemplatesCompanion.insert(
          uuid: 'tpl-1',
          nom: 'Bilan épaule',
          structure: '{"sections":[{"champs":[{"type":"score",'
              '"scoreUuid":"$uuid"}]}]}',
          dateCreation: now,
          dateMiseAJour: now,
        ));

    expect(await repo.modelesUtilisant(uuid), ['Bilan épaule']);
    await expectLater(
      repo.supprimer(uuid),
      throwsA(isA<ScoreUtiliseException>()
          .having((e) => e.modeles, 'modeles', ['Bilan épaule'])),
    );
    expect(await lire(uuid), isNotNull);
  });
}
