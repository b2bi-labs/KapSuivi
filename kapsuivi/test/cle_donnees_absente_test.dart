// La clé de la base n'est jamais régénérée si une base existe déjà (sinon la
// base chiffrée deviendrait définitivement illisible).
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kapsuivi/core/constants/app_constants.dart';
import 'package:kapsuivi/core/security/encryption_service.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('base existante + clé absente : exception, aucune clé écrite', () async {
    FlutterSecureStorage.setMockInitialValues({});
    final service = EncryptionService();

    await expectLater(
      service.getOrCreateDbKey(baseExistante: true),
      throwsA(isA<CleDonneesAbsenteException>()),
    );
    await expectLater(
      service.lireDbKeyExistante(),
      throwsA(isA<CleDonneesAbsenteException>()),
    );

    const storage = FlutterSecureStorage();
    expect(await storage.read(key: AppConstants.keyDbEncryptionKey), isNull);
  });

  test('première installation (aucune base) : la clé est créée puis relue',
      () async {
    FlutterSecureStorage.setMockInitialValues({});
    final service = EncryptionService();

    final cle = await service.getOrCreateDbKey(baseExistante: false);
    expect(cle, hasLength(AppConstants.aesKeyLength));
    expect(await service.getOrCreateDbKey(baseExistante: true), cle);
    expect(await service.lireDbKeyExistante(), cle);
  });
}
