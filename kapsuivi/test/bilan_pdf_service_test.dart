// Service d'export PDF (tâche #9, R10.6, R11.3) : génération en mémoire, nom
// de fichier sûr et polices Roboto. Aucun fichier n'est écrit par le service.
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

  late AppDatabase db;
  late BilanRepository repo;
  late String bilan;
  late BilanPdfService service;

  setUp(() async {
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

  tearDown(() => db.close());

  testWidgets('génère un PDF en mémoire, avec un nom de fichier sûr',
      (tester) async {
    final pdf = (await tester.runAsync(
        () => service.generer(bilan, texteLibre: 'Compte rendu')))!;

    // NOM_Prénom_TitreDuBilan_date.pdf : accents conservés, espaces en « _ ».
    final titre = (await tester.runAsync(() => repo.charger(bilan)))!.bilan.titre;
    final attendu = titre.replaceAll(RegExp(r'\s+'), '_');
    expect(titre, isNotEmpty);
    expect(pdf.nomFichier,
        matches(RegExp('^DUPONT_Hélène_${RegExp.escape(attendu)}'
            r'_\d{4}-\d{2}-\d{2}\.pdf$')));
    expect(pdf.nomFichier, isNot(contains(' ')));
    expect(String.fromCharCodes(pdf.octets.take(5)), '%PDF-');
    expect(String.fromCharCodes(pdf.octets), contains('/FontFile2')); // Roboto
  });

  testWidgets('bilan introuvable : erreur explicite', (tester) async {
    final erreur = await tester.runAsync(() async {
      try {
        await service.generer('inconnu');
        return null;
      } catch (e) {
        return e;
      }
    });
    expect(erreur, isA<StateError>());
  });
}
