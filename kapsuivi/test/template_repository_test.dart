import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kapsuivi/core/database/app_database.dart';
import 'package:kapsuivi/features/bilan/data/models/template_definition.dart';
import 'package:kapsuivi/features/bilan/data/repositories/template_repository.dart';

void main() {
  late AppDatabase db;
  late TemplateRepository repo;

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
    repo = TemplateRepository(db);
  });

  tearDown(() => db.close());

  Future<Template?> lire(String uuid) => repo.watchByUuid(uuid).first;
  Future<List<String>> noms() async =>
      [for (final t in await repo.watchAll().first) t.nom];

  test('création : nom nettoyé, une section, non favori', () async {
    final uuid = await repo.creer('  Bilan épaule  ');
    final t = (await lire(uuid))!;
    expect(t.nom, 'Bilan épaule');
    expect(t.favori, isFalse);
    expect(TemplateDefinition.decode(t.structure).sections, hasLength(1));
  });

  test('sauvegarde complète : nom + structure', () async {
    final uuid = await repo.creer('A');
    final def = TemplateDefinition.nouveau().ajouterSection('Examen');
    await repo.enregistrer(uuid, nom: 'Bilan genou', definition: def);

    final t = (await lire(uuid))!;
    expect(t.nom, 'Bilan genou');
    expect(TemplateDefinition.decode(t.structure).sections.last.titre, 'Examen');
  });

  test('favoris en tête, puis ordre alphabétique (R1.13)', () async {
    await repo.creer('Cheville');
    final b = await repo.creer('Bassin');
    await repo.creer('Achille');
    final d = await repo.creer('Dos');

    expect(await noms(), ['Achille', 'Bassin', 'Cheville', 'Dos']);

    await repo.definirFavori(d, true);
    await repo.definirFavori(b, true);
    expect(await noms(), ['Bassin', 'Dos', 'Achille', 'Cheville']);

    await repo.definirFavori(b, false);
    expect(await noms(), ['Dos', 'Achille', 'Bassin', 'Cheville']);
  });

  test('basculer le favori ne touche pas à la structure et date la ligne',
      () async {
    final uuid = await repo.creer('A');
    final avant = (await lire(uuid))!;
    await Future<void>.delayed(const Duration(milliseconds: 5));
    await repo.definirFavori(uuid, true);

    final apres = (await lire(uuid))!;
    expect(apres.favori, isTrue);
    expect(apres.structure, avant.structure);
    expect(apres.dateMiseAJour.isAfter(avant.dateMiseAJour) ||
        apres.dateMiseAJour == avant.dateMiseAJour, isTrue);
  });

  test('duplication : nouvel uuid, structure copiée, favori remis à false',
      () async {
    final uuid = await repo.creer('Bilan lombaire');
    await repo.definirFavori(uuid, true);
    final copie = await repo.dupliquer((await lire(uuid))!);

    final source = (await lire(uuid))!;
    final c = (await lire(copie))!;
    expect(copie, isNot(uuid));
    expect(c.nom, 'Bilan lombaire (copie)');
    expect(c.structure, source.structure);
    expect(c.favori, isFalse);
    expect(c.preLivre, isFalse);
  });

  test('suppression', () async {
    final uuid = await repo.creer('A');
    await repo.supprimer(uuid);
    expect(await lire(uuid), isNull);
  });
}
