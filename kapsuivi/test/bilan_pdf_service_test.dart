// Service d'export PDF (tâche #9, R10.6, R11.3) : fichier local temporaire,
// nom, polices Roboto et purge des anciens exports.
import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kapsuivi/core/database/app_database.dart';
import 'package:kapsuivi/core/utils/media_service.dart';
import 'package:kapsuivi/features/bilan/data/export/bilan_pdf_service.dart';
import 'package:kapsuivi/features/bilan/data/models/template_definition.dart';
import 'package:kapsuivi/features/bilan/data/models/valeur_champ.dart';
import 'package:kapsuivi/features/bilan/data/repositories/bilan_repository.dart';
import 'package:kapsuivi/features/bilan/data/repositories/template_repository.dart';
import 'package:kapsuivi/features/settings/data/repositories/praticien_repository.dart';

class _MediaFaux extends Fake implements MediaService {
  @override
  Future<Uint8List?> loadSignature(String? signaturePath) async => null;

  @override
  Future<Uint8List?> readRelative(String relativePath) async => null;
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late Directory temp;
  late AppDatabase db;
  late BilanRepository repo;
  late String bilan;
  late BilanPdfService service;

  setUp(() async {
    temp = Directory.systemTemp.createTempSync('kapsuivi_pdf_');
    // Le plugin path_provider n'existe pas en test : on répond à sa place.
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
      const MethodChannel('plugins.flutter.io/path_provider'),
      (call) async => call.method == 'getTemporaryDirectory' ? temp.path : null,
    );

    db = AppDatabase(NativeDatabase.memory());
    repo = BilanRepository(db);
    await db.customStatement(
        "INSERT INTO patients (uuid, nom, prenom, date_naissance, date_creation, date_mise_a_jour) "
        "VALUES ('p1', 'DUPONT', 'Hélène', 0, 0, 0)");
    await db.into(db.traitements).insert(TraitementsCompanion.insert(
          uuid: 't1',
          patientUuid: 'p1',
          titre: 'Lombalgie',
          dateDebut: DateTime(2026, 1, 1),
          dateCreation: DateTime(2026, 1, 1),
          dateMiseAJour: DateTime(2026, 1, 1),
        ));
    final modeles = TemplateRepository(db);
    final tpl = await modeles.creer('Épaule');
    await modeles.enregistrer(
      tpl,
      nom: 'Épaule',
      definition: const TemplateDefinition(sections: [
        SectionModele(uuid: 's1', titre: 'Examen', elements: [
          ChampModele(uuid: 'c1', type: TypeChamp.texteCourt, libelle: 'Note'),
        ]),
      ]),
    );
    bilan =
        await repo.creerDepuisModele(traitementUuid: 't1', templateUuid: tpl);
    final lignee = (await repo.charger(bilan))!.definitions.keys.single;
    await repo.appliquer(
        bilan,
        LotBilan(
            valeurs: {lignee: const ValeurTexte('Douleur à l\'élévation')}));

    service = BilanPdfService(
      db: db,
      media: _MediaFaux(),
      bilans: repo,
      praticiens: PraticienRepository(db),
    );
  });

  tearDown(() async {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
            const MethodChannel('plugins.flutter.io/path_provider'), null);
    await db.close();
    temp.deleteSync(recursive: true);
  });

  testWidgets('écrit un PDF dans le dossier temporaire, avec un nom sûr',
      (tester) async {
    final fichier = await tester.runAsync(
        () => service.exporter(bilan, texteLibre: 'Compte rendu')) as File;

    expect(fichier.existsSync(), isTrue);
    expect(fichier.path, startsWith(temp.path)); // jamais dans Documents
    final nom = fichier.uri.pathSegments.last;
    expect(nom, matches(RegExp(r'^Bilan_DUPONT_H_l_ne_\d{4}-\d{2}-\d{2}\.pdf$')));
    final octets = fichier.readAsBytesSync();
    expect(String.fromCharCodes(octets.take(5)), '%PDF-');
    expect(String.fromCharCodes(octets), contains('/FontFile2')); // Roboto
  });

  testWidgets('purge les exports de plus de 24 h, garde les récents',
      (tester) async {
    final dossier = Directory('${temp.path}/kapsuivi_exports')..createSync();
    final ancien = File('${dossier.path}/ancien.pdf')..writeAsStringSync('x');
    ancien.setLastModifiedSync(
        DateTime.now().subtract(const Duration(hours: 30)));
    final recent = File('${dossier.path}/recent.pdf')..writeAsStringSync('x');

    await tester.runAsync(() => service.exporter(bilan));

    expect(ancien.existsSync(), isFalse);
    expect(recent.existsSync(), isTrue);
  });

  testWidgets('bilan introuvable : erreur explicite', (tester) async {
    final erreur = await tester.runAsync(() async {
      try {
        await service.exporter('inconnu');
        return null;
      } catch (e) {
        return e;
      }
    });
    expect(erreur, isA<StateError>());
  });
}
