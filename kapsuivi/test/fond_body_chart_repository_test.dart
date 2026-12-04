import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kapsuivi/core/database/app_database.dart';
import 'package:kapsuivi/core/security/encryption_service.dart';
import 'package:kapsuivi/core/utils/media_service.dart';
import 'package:kapsuivi/features/bilan/data/repositories/fond_body_chart_repository.dart';
// ignore: depend_on_referenced_packages
import 'package:path_provider_platform_interface/path_provider_platform_interface.dart';
// ignore: depend_on_referenced_packages
import 'package:plugin_platform_interface/plugin_platform_interface.dart';

class _CheminsFaux extends PathProviderPlatform with MockPlatformInterfaceMixin {
  _CheminsFaux(this.dossier);
  final String dossier;

  @override
  Future<String?> getApplicationSupportPath() async => dossier;
}

/// Comptage de références et suppression d'un fond (design §9.3).
void main() {
  late AppDatabase db;
  late FondBodyChartRepository repo;

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
    // Seul `deleteUnencrypted` (dart:io) est utilisé ici : aucun plugin requis.
    repo = FondBodyChartRepository(db, MediaService(EncryptionService()));
  });

  tearDown(() => db.close());

  Future<FondBodyChart?> lire(String uuid) =>
      (db.select(db.fondsBodyChart)..where((f) => f.uuid.equals(uuid)))
          .getSingleOrNull();

  Future<void> insererFond(String uuid,
      {String origine = 'predefini', String imagePath = 'assets/x.png'}) {
    final now = DateTime.now();
    return db.into(db.fondsBodyChart).insert(FondsBodyChartCompanion.insert(
          uuid: uuid,
          nom: 'Fond $uuid',
          origine: origine,
          imagePath: imagePath,
          dateCreation: now,
          dateMiseAJour: now,
        ));
  }

  Future<void> insererModeleUtilisant(String fondUuid) {
    final now = DateTime.now();
    return db.into(db.templates).insert(TemplatesCompanion.insert(
          uuid: 'tpl-$fondUuid',
          nom: 'Bilan',
          structure: '{"version":1,"sections":[{"uuid":"s","titre":"S",'
              '"elements":[{"kind":"champ","uuid":"c","type":"bodyChart",'
              '"params":{"fondUuid":"$fondUuid"}}]}]}',
          dateCreation: now,
          dateMiseAJour: now,
        ));
  }

  test('fond référencé par un modèle : masqué, pas supprimé', () async {
    await insererFond('fd-1');
    await insererModeleUtilisant('fd-1');

    expect(await repo.nombreReferences('fd-1'), 1);
    expect(await repo.supprimer('fd-1'), isFalse);

    final f = await lire('fd-1');
    expect(f, isNotNull);
    expect(f!.masque, isTrue);
  });

  test('fond sans référence : supprimé physiquement (ligne)', () async {
    await insererFond('fd-2');
    expect(await repo.nombreReferences('fd-2'), 0);
    expect(await repo.supprimer('fd-2'), isTrue);
    expect(await lire('fd-2'), isNull);
  });

  test('fond importé sans référence : le fichier est supprimé aussi',
      () async {
    final dir = await Directory.systemTemp.createTemp('fond_test');
    PathProviderPlatform.instance = _CheminsFaux(dir.path);
    // Les chemins de fonds importés sont relatifs à Application Support.
    final fichier = File('${dir.path}/body_charts/fd-3.png');
    await fichier.parent.create(recursive: true);
    await fichier.writeAsBytes([1, 2, 3]);
    await insererFond('fd-3', origine: 'importe', imagePath: 'body_charts/fd-3.png');

    expect(await repo.supprimer('fd-3'), isTrue);
    expect(await fichier.exists(), isFalse);
    await dir.delete(recursive: true);
  });

  test('fond prédéfini sans référence : l\'asset n\'est jamais supprimé',
      () async {
    final dir = await Directory.systemTemp.createTemp('fond_test');
    final asset = File('${dir.path}/predefini.png');
    await asset.writeAsBytes([1]);
    await insererFond('fd-4', imagePath: asset.path);

    expect(await repo.supprimer('fd-4'), isTrue);
    expect(await asset.exists(), isTrue);
    await dir.delete(recursive: true);
  });
}
