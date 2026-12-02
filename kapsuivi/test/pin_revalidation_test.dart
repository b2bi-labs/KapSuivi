// Revalidation du PIN pour les opérations sensibles (spec sauvegarde-restauration,
// Requirement 4) : même compteur et même blocage que le déverrouillage, sans
// jamais modifier la session.
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kapsuivi/core/constants/app_constants.dart';
import 'package:kapsuivi/core/security/auth_service.dart';
import 'package:kapsuivi/core/security/encryption_service.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late AuthService auth;

  setUp(() async {
    FlutterSecureStorage.setMockInitialValues({});
    auth = AuthService(EncryptionService());
    await auth.setupPin('123456');
    expect(await auth.authenticateWithPin('123456'), isTrue);
    expect(auth.isAuthenticated, isTrue);
  });

  test('bon PIN : accepté, la session reste ouverte', () async {
    expect(await auth.revaliderPin('123456'), isTrue);
    expect(auth.isAuthenticated, isTrue);
    expect(auth.failedAttempts, 0);
  });

  test('mauvais PIN : refusé, compté, la session reste ouverte', () async {
    expect(await auth.revaliderPin('000000'), isFalse);
    expect(auth.failedAttempts, 1);
    expect(auth.tentativesRestantes, AppConstants.pinMaxAttempts - 1);
    expect(auth.isAuthenticated, isTrue);
    expect(auth.pinBloque, isFalse);
  });

  test('un succès remet le compteur à zéro', () async {
    await auth.revaliderPin('000000');
    await auth.revaliderPin('000000');
    expect(await auth.revaliderPin('123456'), isTrue);
    expect(auth.failedAttempts, 0);
    expect(auth.isAuthenticated, isTrue);
  });

  test('5 échecs : blocage ; même le bon PIN est refusé ; session intacte',
      () async {
    for (var i = 0; i < AppConstants.pinMaxAttempts; i++) {
      expect(await auth.revaliderPin('000000'), isFalse);
    }
    expect(auth.pinBloque, isTrue);
    expect(auth.tentativesRestantes, 0);
    expect(await auth.revaliderPin('123456'), isFalse);
    expect(auth.isAuthenticated, isTrue,
        reason: 'la revalidation ne doit pas fermer la session');
  });

  test('le compteur est partagé avec le déverrouillage', () async {
    for (var i = 0; i < AppConstants.pinMaxAttempts - 1; i++) {
      await auth.revaliderPin('000000');
    }
    // Un dernier échec par le déverrouillage atteint le seuil.
    expect(await auth.authenticateWithPin('000000'), isFalse);
    expect(auth.pinBloque, isTrue);
    expect(await auth.revaliderPin('123456'), isFalse);
  });

  test('l\'état est persistant : une nouvelle instance voit le blocage',
      () async {
    for (var i = 0; i < AppConstants.pinMaxAttempts; i++) {
      await auth.revaliderPin('000000');
    }
    final autre = AuthService(EncryptionService());
    expect(await autre.revaliderPin('123456'), isFalse);
  });
}
