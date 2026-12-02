// PassRepository : génération au premier besoin, régénération, remplacement
// par un pass restauré et état « vérifié » local.
import 'package:drift/native.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kapsuivi/core/database/app_database.dart';
import 'package:kapsuivi/features/sauvegarde/data/pass_repository.dart';
import 'package:kapsuivi/features/sauvegarde/data/pass_sauvegarde.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late AppDatabase db;
  late PassRepository repo;

  setUp(() {
    FlutterSecureStorage.setMockInitialValues({});
    db = AppDatabase(NativeDatabase.memory());
    repo = PassRepository(db);
  });
  tearDown(() async => db.close());

  test('aucun pass créé tant qu\'il n\'est pas nécessaire (R15.4)', () async {
    expect(await repo.lire(), isNull);
    expect(await repo.estVerifie(), isFalse);
  });

  test('premier besoin : pass généré, valide, puis stable', () async {
    final a = await repo.obtenirOuGenerer();
    expect(a.id, 1);
    expect(a.uuid, isNotEmpty);
    expect(PassSauvegarde.depuisSecret(a.secret).secret, a.secret);

    final b = await repo.obtenirOuGenerer();
    expect(b.uuid, a.uuid);
    expect(b.secret, a.secret);
    expect(await db.select(db.passSauvegardes).get(), hasLength(1));
  });

  test('vérification : locale, liée à l\'uuid du pass', () async {
    final a = await repo.obtenirOuGenerer();
    expect(await repo.estVerifie(), isFalse);

    await repo.marquerVerifie();
    expect(await repo.estVerifie(), isTrue);

    // La régénération change l'uuid : le nouveau pass est non vérifié.
    final b = await repo.regenerer();
    expect(b.uuid, isNot(a.uuid));
    expect(b.secret, isNot(a.secret));
    expect(b.dateCreation, a.dateCreation);
    expect(await repo.estVerifie(), isFalse);
    expect(await db.select(db.passSauvegardes).get(), hasLength(1));
  });

  test('pass restauré : remplace la ligne, reste non vérifié', () async {
    await repo.obtenirOuGenerer();
    await repo.marquerVerifie();

    final restaure = PassSauvegarde.generer();
    await repo.remplacer(uuid: 'uuid-sauvegarde', secret: restaure.secret);

    final ligne = (await repo.lire())!;
    expect(ligne.uuid, 'uuid-sauvegarde');
    expect(ligne.secret, restaure.secret);
    expect(await repo.estVerifie(), isFalse);
    expect(await db.select(db.passSauvegardes).get(), hasLength(1));
  });

  test('un secret mal formé est refusé', () async {
    await expectLater(
      repo.remplacer(uuid: 'x', secret: 'pas-un-secret'),
      throwsA(isA<PassInvalideException>()),
    );
    expect(await repo.lire(), isNull);
  });
}
