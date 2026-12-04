// Revalidation du PIN pour les opérations sensibles (spec sauvegarde-restauration,
// Requirement 4) : même compteur et même blocage que le déverrouillage, sans
// jamais modifier la session.
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kapsuivi/core/constants/app_constants.dart';
import 'package:kapsuivi/core/security/auth_service.dart';
import 'helpers_pin.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late AuthService auth;

  setUp(() async {
    FlutterSecureStorage.setMockInitialValues({});
    auth = AuthService(serviceRapide());
    await auth.setupPin(pin(pinBon));
    expect(await auth.authenticateWithPin(pin(pinBon)), ResultatConnexion.ok);
    expect(auth.isAuthenticated, isTrue);
  });

  test('bon PIN : accepté, la session reste ouverte', () async {
    expect(await auth.revaliderPin(pin(pinBon)), isTrue);
    expect(auth.isAuthenticated, isTrue);
    expect(auth.failedAttempts, 0);
  });

  test('mauvais PIN : refusé, compté, la session reste ouverte', () async {
    expect(await auth.revaliderPin(pin(pinMauvais)), isFalse);
    expect(auth.failedAttempts, 1);
    expect(auth.tentativesRestantes, AppConstants.pinMaxAttempts - 1);
    expect(auth.isAuthenticated, isTrue);
    expect(auth.pinBloque, isFalse);
  });

  test('un succès remet le compteur à zéro', () async {
    await auth.revaliderPin(pin(pinMauvais));
    await auth.revaliderPin(pin(pinMauvais));
    expect(await auth.revaliderPin(pin(pinBon)), isTrue);
    expect(auth.failedAttempts, 0);
    expect(auth.isAuthenticated, isTrue);
  });

  test('5 échecs : blocage ; même le bon PIN est refusé ; session intacte',
      () async {
    for (var i = 0; i < AppConstants.pinMaxAttempts; i++) {
      expect(await auth.revaliderPin(pin(pinMauvais)), isFalse);
    }
    expect(auth.pinBloque, isTrue);
    expect(auth.tentativesRestantes, 0);
    expect(await auth.revaliderPin(pin(pinBon)), isFalse);
    expect(auth.isAuthenticated, isTrue,
        reason: 'la revalidation ne doit pas fermer la session');
  });

  test('le compteur est partagé avec le déverrouillage', () async {
    for (var i = 0; i < AppConstants.pinMaxAttempts - 1; i++) {
      await auth.revaliderPin(pin(pinMauvais));
    }
    // Un dernier échec par le déverrouillage atteint le seuil.
    expect(await auth.authenticateWithPin(pin(pinMauvais)), isNot(ResultatConnexion.ok));
    expect(auth.pinBloque, isTrue);
    expect(await auth.revaliderPin(pin(pinBon)), isFalse);
  });

  test('l\'état est persistant : une nouvelle instance voit le blocage',
      () async {
    for (var i = 0; i < AppConstants.pinMaxAttempts; i++) {
      await auth.revaliderPin(pin(pinMauvais));
    }
    final autre = AuthService(serviceRapide());
    expect(await autre.revaliderPin(pin(pinBon)), isFalse);
  });
}
