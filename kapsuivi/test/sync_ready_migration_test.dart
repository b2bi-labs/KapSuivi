// Dette sync-ready (liens par `uuid`, identité stable du praticien) : comportement
// des repositories sur le schéma courant. La migration v3 → v4 qui l'a soldée a
// été retirée avec les migrations de schéma 1 à 5 (spec securite-cles, 5.2).
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kapsuivi/core/database/app_database.dart';
import 'package:kapsuivi/features/settings/data/repositories/praticien_repository.dart';
import 'package:kapsuivi/features/traitements/data/repositories/traitement_repository.dart';

void main() {
  group('repositories sur schéma neuf', () {
    late AppDatabase db;

    setUp(() {
      db = AppDatabase(NativeDatabase.memory());
    });
    tearDown(() async => db.close());

    test('praticien : uuid et dateCreation conservés à la mise à jour',
        () async {
      final repo = PraticienRepository(db);
      await repo.save(nomPrenom: 'DURAND Paul', profession: 'Kiné');
      final avant = (await repo.get())!;
      await repo.save(
          nomPrenom: 'DURAND Paul', profession: 'Kiné', telephone: '0102');
      final apres = (await repo.get())!;
      expect(apres.uuid, avant.uuid);
      expect(apres.dateCreation, avant.dateCreation);
      expect(apres.telephone, '0102');
      expect(await db.select(db.praticiens).get(), hasLength(1));
    });

    test('traitement : création et remplacement des tags par uuid', () async {
      await db.customStatement(
          "INSERT INTO patients (uuid, nom, prenom, date_naissance, date_creation, date_mise_a_jour) "
          "VALUES ('p1', 'DUPONT', 'Jean', 0, 0, 0)");
      await db.customStatement(
          "INSERT INTO traitement_tags (uuid, nom, couleur, date_creation) "
          "VALUES ('ga', 'A', 1, 0), ('gb', 'B', 2, 0)");
      final repo = TraitementRepository(db);

      final id = await repo.create(
          patientUuid: 'p1', titre: 'Lombalgie', tagUuids: ['ga']);
      final t = (await db.select(db.traitements).get()).single;
      expect(t.id, id);
      expect(t.patientUuid, 'p1');
      expect((await repo.watchTagsForTraitement(t.uuid).first).map((g) => g.uuid),
          ['ga']);

      await repo.updateTraitement(t, tagUuids: ['gb']);
      expect((await repo.watchTagsForTraitement(t.uuid).first).map((g) => g.uuid),
          ['gb']);

      final liste = await repo.watchByPatient('p1').first;
      expect(liste.single.tags.map((g) => g.uuid), ['gb']);

      await repo.delete(t.id);
      expect(await db.select(db.traitementTagLiens).get(), isEmpty);
    });
  });
}
