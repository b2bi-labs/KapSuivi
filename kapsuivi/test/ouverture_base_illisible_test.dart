// Une clé qui ne convient pas, ou un fichier de base endommagé, sont détectés à
// l'ouverture (et non plus à la première requête d'un écran), sans rien modifier
// ni supprimer (spec securite-cles, tâche 1.7).
import 'dart:io';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kapsuivi/core/constants/app_constants.dart';
import 'package:kapsuivi/core/database/app_database.dart';
import 'package:kapsuivi/core/security/encryption_service.dart';
import 'helpers_pin.dart';
// ignore: depend_on_referenced_packages
import 'package:path/path.dart' as p;
// ignore: depend_on_referenced_packages
import 'package:path_provider_platform_interface/path_provider_platform_interface.dart';
// ignore: depend_on_referenced_packages
import 'package:plugin_platform_interface/plugin_platform_interface.dart';

class _CheminsFaux extends PathProviderPlatform with MockPlatformInterfaceMixin {
  _CheminsFaux(this.dossier);
  final String dossier;

  @override
  Future<String?> getApplicationSupportPath() async => dossier;

  @override
  Future<String?> getTemporaryPath() async => dossier;
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late Directory dossier;
  late File fichierBase;

  setUp(() async {
    dossier = await Directory.systemTemp.createTemp('base_illisible_');
    PathProviderPlatform.instance = _CheminsFaux(dossier.path);
    FlutterSecureStorage.setMockInitialValues({});
    fichierBase =
        File(p.join(dossier.path, '${AppConstants.dbName}.sqlite'));
  });

  tearDown(() async {
    if (await dossier.exists()) await dossier.delete(recursive: true);
  });

  Future<void> creerBase() async {
    final db = await openAppDatabase(serviceAvecCle(cleDeTest(1)));
    await db.close();
    expect(await fichierBase.exists(), isTrue);
  }

  test('base saine : s\'ouvre normalement (première installation puis relance)',
      () async {
    await creerBase();
    final db = await openAppDatabase(serviceAvecCle(cleDeTest(1)));
    expect(await db.customSelect('SELECT 1 AS x').getSingle(), isNotNull);
    await db.close();
  });

  test('clé qui ne convient pas : BaseIllisibleException, fichier intact',
      () async {
    await creerBase();
    final avant = await fichierBase.readAsBytes();

    // Une autre clé que celle qui a chiffré la base.
    await expectLater(
      openAppDatabase(serviceAvecCle(cleDeTest(9))),
      throwsA(isA<BaseIllisibleException>()),
    );
    expect(await fichierBase.readAsBytes(), avant,
        reason: 'la base ne doit pas être modifiée');
  });

  test('fichier endommagé avec la bonne clé : BaseIllisibleException, intact',
      () async {
    await creerBase();
    final abime = List<int>.generate(8192, (i) => (i * 31 + 7) % 251);
    await fichierBase.writeAsBytes(abime);

    await expectLater(
      openAppDatabase(serviceAvecCle(cleDeTest(1))),
      throwsA(isA<BaseIllisibleException>()),
    );
    expect(await fichierBase.readAsBytes(), abime);
  });

  test('PIN pas encore saisi : la base ne s\'ouvre pas (CleVerrouilleeException)',
      () async {
    await creerBase();
    final avant = await fichierBase.readAsBytes();

    await expectLater(
      openAppDatabase(serviceRapide()),
      throwsA(isA<CleVerrouilleeException>()),
    );
    expect(await fichierBase.readAsBytes(), avant);
  });
}