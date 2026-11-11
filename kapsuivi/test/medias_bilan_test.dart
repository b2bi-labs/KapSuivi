// Médias de bilan partagés (tâche 7.4, design §10.9, §10.14) : une copie de
// bilan garde les mêmes fichiers, et un fichier n'est supprimé que lorsque plus
// aucune valeur ne le cite.
import 'dart:typed_data';

import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kapsuivi/core/database/app_database.dart';
import 'package:kapsuivi/core/utils/media_service.dart';
import 'package:kapsuivi/features/bilan/data/models/template_definition.dart';
import 'package:kapsuivi/features/bilan/data/models/valeur_champ.dart';
import 'package:kapsuivi/features/bilan/data/repositories/bilan_repository.dart';
import 'package:kapsuivi/features/bilan/data/repositories/template_repository.dart';
import 'package:kapsuivi/features/bilan/presentation/screens/bilan_detail_screen.dart';

/// Service média en mémoire : seuls les fichiers présents sont suivis.
class _MediaFaux extends Fake implements MediaService {
  final Set<String> fichiers = {};

  @override
  Future<Uint8List?> readRelative(String relativePath) async => null;

  @override
  Future<void> deleteRelative(String relativePath) async =>
      fichiers.remove(relativePath);
}

void main() {
  late AppDatabase db;
  late _MediaFaux media;
  late BilanRepository repo;
  late String bilanA;
  late String lignee;

  setUp(() async {
    db = AppDatabase(NativeDatabase.memory());
    media = _MediaFaux();
    repo = BilanRepository(db, media: media);
    await db.customStatement(
        "INSERT INTO patients (uuid, nom, prenom, date_naissance, date_creation, date_mise_a_jour) "
        "VALUES ('p1', 'DUPONT', 'Jean', 0, 0, 0)");
    await db.into(db.traitements).insert(TraitementsCompanion.insert(
          uuid: 't1',
          patientUuid: 'p1',
          titre: 'Lombalgie',
          dateDebut: DateTime(2026, 1, 1),
          dateCreation: DateTime(2026, 1, 1),
          dateMiseAJour: DateTime(2026, 1, 1),
        ));
    final modeles = TemplateRepository(db);
    final tpl = await modeles.creer('Posture');
    await modeles.enregistrer(
      tpl,
      nom: 'Posture',
      definition: const TemplateDefinition(sections: [
        SectionModele(uuid: 's1', titre: 'Photos', elements: [
          ChampModele(uuid: 'c1', type: TypeChamp.photo, libelle: 'Face'),
        ]),
      ]),
    );
    bilanA =
        await repo.creerDepuisModele(traitementUuid: 't1', templateUuid: tpl);
    lignee = (await repo.charger(bilanA))!.definitions.keys.single;
    media.fichiers.addAll(['bilans/m1', 'bilans/m2']);
    await repo.appliquer(
      bilanA,
      LotBilan(valeurs: {
        lignee: ValeurMedias(const [MediaRef('m1', 'jpg'), MediaRef('m2', 'png')]),
      }),
    );
  });

  tearDown(() => db.close());

  test('la copie partage les fichiers, sans les dupliquer', () async {
    final copie = await repo.copierBilan(sourceBilanUuid: bilanA);
    expect(await repo.idsMedias(copie), {'m1', 'm2'});
    expect(media.fichiers, {'bilans/m1', 'bilans/m2'});
  });

  test('retirer une photo d\'une copie conserve le fichier encore cité',
      () async {
    final copie = await repo.copierBilan(sourceBilanUuid: bilanA);
    await repo.appliquer(
      copie,
      LotBilan(valeurs: {
        lignee: ValeurMedias(const [MediaRef('m2', 'png')]),
      }),
    );
    await repo.supprimerMediasOrphelins(['m1']);
    // m1 est toujours cité par le bilan source.
    expect(media.fichiers, contains('bilans/m1'));

    // Retiré du bilan source aussi : plus aucune référence, fichier supprimé.
    await repo.appliquer(
      bilanA,
      LotBilan(valeurs: {
        lignee: ValeurMedias(const [MediaRef('m2', 'png')]),
      }),
    );
    await repo.supprimerMediasOrphelins(['m1']);
    expect(media.fichiers, {'bilans/m2'});
  });

  test('supprimer un bilan ne supprime que les fichiers orphelins', () async {
    final copie = await repo.copierBilan(sourceBilanUuid: bilanA);
    await repo.appliquer(
      copie,
      LotBilan(valeurs: {
        lignee: ValeurMedias(const [MediaRef('m2', 'png'), MediaRef('m3', 'jpg')]),
      }),
    );
    media.fichiers.add('bilans/m3');

    // La source cite m1 et m2 ; la copie cite m2 et m3.
    expect(await repo.supprimer(bilanA), isTrue);
    expect(media.fichiers, {'bilans/m2', 'bilans/m3'}); // m1 orphelin supprimé

    expect(await repo.supprimer(copie), isTrue);
    expect(media.fichiers, isEmpty);
  });

  testWidgets('visionneuse : passer d\'une photo à l\'autre par bouton et balayage',
      (tester) async {
    tester.view.physicalSize = const Size(900, 1000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          appDatabaseProvider.overrideWithValue(db),
          mediaServiceProvider.overrideWithValue(media),
        ],
        child: MaterialApp(
          home: BilanDetailScreen(
              patientId: '1', traitementId: '1', bilanUuid: bilanA),
        ),
      ),
    );
    await tester.pump();
    await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 250)));
    await tester.pumpAndSettle();

    // Ouvre la deuxième photo.
    await tester.tap(find.byKey(const ValueKey('photo-m2')));
    await tester.pumpAndSettle();
    expect(find.text('2 / 2'), findsOneWidget);
    expect(find.byTooltip('Photo suivante').hitTestable(), findsOneWidget);
    // Dernière photo : « suivante » est inactif.
    final suivante = tester.widget<IconButton>(find.ancestor(
        of: find.byIcon(Icons.chevron_right), matching: find.byType(IconButton)));
    expect(suivante.onPressed, isNull);

    await tester.tap(find.byTooltip('Photo précédente'));
    await tester.pumpAndSettle();
    expect(find.text('1 / 2'), findsOneWidget);

    // Balayage vers la gauche : photo suivante.
    await tester.fling(find.byType(PageView), const Offset(-400, 0), 1000);
    await tester.pumpAndSettle();
    expect(find.text('2 / 2'), findsOneWidget);

    // Balayage vers la droite : photo précédente.
    await tester.fling(find.byType(PageView), const Offset(400, 0), 1000);
    await tester.pumpAndSettle();
    expect(find.text('1 / 2'), findsOneWidget);

    await tester.tap(find.byTooltip('Fermer'));
    await tester.pumpAndSettle();
    await tester.pumpWidget(const SizedBox());
    await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 250)));
    await tester.pumpAndSettle();
  });

  testWidgets('retirer une photo : confirmation, valeur écrite, fichier supprimé',
      (tester) async {
    tester.view.physicalSize = const Size(900, 1000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          appDatabaseProvider.overrideWithValue(db),
          mediaServiceProvider.overrideWithValue(media),
        ],
        child: MaterialApp(
          home: BilanDetailScreen(
              patientId: '1', traitementId: '1', bilanUuid: bilanA),
        ),
      ),
    );
    await tester.pump();
    await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 250)));
    await tester.pumpAndSettle();

    expect(find.byTooltip('Retirer la photo'), findsNWidgets(2));
    await tester.tap(find.byTooltip('Retirer la photo').first);
    await tester.pumpAndSettle();
    expect(find.text('Retirer cette photo ?'), findsOneWidget);
    await tester.tap(find.text('Retirer'));
    await tester.pump(const Duration(seconds: 1));
    await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 300)));
    await tester.pump();

    final charge = (await tester.runAsync(() => repo.charger(bilanA)))!;
    final medias = (charge.valeurs[lignee] as ValeurMedias).medias;
    expect([for (final m in medias) m.id], ['m2']);
    expect(media.fichiers, {'bilans/m2'});

    await tester.pumpWidget(const SizedBox());
    await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 250)));
    await tester.pumpAndSettle();
  });

  test('mediaEstReference ne confond pas deux identifiants', () async {
    expect(await repo.mediaEstReference('m1'), isTrue);
    expect(await repo.mediaEstReference('m'), isFalse);
    expect(await repo.mediaEstReference('m3'), isFalse);
  });
}
