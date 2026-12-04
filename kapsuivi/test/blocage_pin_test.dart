// Blocage temporaire du PIN : la durée restante est connue (message exact à
// l'écran de verrouillage) et le blocage prend fin de lui-même à l'échéance.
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
  });

  test('aucun blocage au départ', () async {
    expect(auth.blocageRestant, isNull);
    expect(auth.isLocked, isFalse);
  });

  test('après 5 échecs : blocage avec sa durée restante', () async {
    for (var i = 0; i < AppConstants.pinMaxAttempts; i++) {
      expect(await auth.authenticateWithPin(pin(pinMauvais)),
          ResultatConnexion.pinIncorrect);
    }

    expect(auth.isLocked, isTrue);
    final reste = auth.blocageRestant;
    expect(reste, isNotNull);
    expect(reste!, lessThanOrEqualTo(
        const Duration(minutes: AppConstants.pinLockoutMinutes)));
    expect(reste, greaterThan(
        const Duration(minutes: AppConstants.pinLockoutMinutes - 1)));

    // Le bon PIN lui-même est refusé pendant le blocage.
    expect(await auth.authenticateWithPin(pin(pinBon)), ResultatConnexion.bloque);
  });

  test('un blocage échu se débloque seul, sans nouvelle tentative', () async {
    // Blocage persistant dont l'échéance est déjà passée, lu au démarrage.
    final passe = DateTime.now().subtract(const Duration(seconds: 1));
    FlutterSecureStorage.setMockInitialValues({
      ...await const FlutterSecureStorage().readAll(),
      AppConstants.keyFailedPinAttempts: '${AppConstants.pinMaxAttempts}',
      AppConstants.keyPinLockoutUntil: passe.toIso8601String(),
    });
    final neuf = AuthService(serviceRapide());
    await neuf.initialize();

    expect(neuf.blocageRestant, isNull);
    expect(neuf.isLocked, isFalse);
    expect(await neuf.authenticateWithPin(pin(pinBon)), ResultatConnexion.ok);
  });
}
