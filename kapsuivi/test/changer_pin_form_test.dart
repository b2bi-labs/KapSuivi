// Formulaire de changement de PIN : trois saisies, échecs comptés, succès.
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kapsuivi/core/security/auth_service.dart';
import 'package:kapsuivi/features/auth/presentation/providers/auth_provider.dart';
import 'package:kapsuivi/features/auth/presentation/widgets/changer_pin_form.dart';

import 'helpers_pin.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  Future<void> saisir(WidgetTester t, String chiffres) async {
    for (final c in chiffres.split('')) {
      await t.tap(find.text(c).first);
      await t.pump();
    }
    await t.pump(const Duration(milliseconds: 50));
  }

  Future<AuthService> installe() async {
    FlutterSecureStorage.setMockInitialValues({});
    final auth = AuthService(serviceRapide());
    await auth.setupPin(pin(pinBon));
    await auth.authenticateWithPin(pin(pinBon));
    return auth;
  }

  Future<void> monter(WidgetTester t, AuthService auth, ValueChanged<bool?> fin) async {
    await t.pumpWidget(ProviderScope(
      overrides: [
        authNotifierProvider.overrideWith((ref) => AuthNotifier(auth)),
      ],
      child: MaterialApp(
        home: Builder(
          builder: (context) => Scaffold(
            body: TextButton(
              onPressed: () async => fin(await changerPinModal(context)),
              child: const Text('ouvrir'),
            ),
          ),
        ),
      ),
    ));
    await t.tap(find.text('ouvrir'));
    await t.pumpAndSettle();
  }

  testWidgets('parcours complet : le PIN est changé', (t) async {
    final auth = await installe();
    bool? resultat;
    await monter(t, auth, (v) => resultat = v);

    await saisir(t, pinBon);
    expect(find.textContaining('nouveau code'), findsOneWidget);
    await saisir(t, '87654321');
    expect(find.textContaining('Confirmez'), findsOneWidget);
    await saisir(t, '87654321');
    await t.pumpAndSettle();

    expect(resultat, isTrue);
    expect(await AuthService(serviceRapide()).authenticateWithPin(pin('87654321')),
        ResultatConnexion.ok);
  });

  testWidgets('confirmation différente : on recommence le nouveau code', (t) async {
    final auth = await installe();
    bool? resultat;
    await monter(t, auth, (v) => resultat = v);

    await saisir(t, pinBon);
    await saisir(t, '87654321');
    await saisir(t, '87654322');

    expect(find.textContaining('ne correspondent pas'), findsOneWidget);
    expect(find.textContaining('nouveau code'), findsOneWidget);
    expect(resultat, isNull);
  });

  testWidgets('mauvais code actuel : message, retour à la première saisie',
      (t) async {
    final auth = await installe();
    await monter(t, auth, (_) {});

    await saisir(t, pinMauvais);
    await saisir(t, '87654321');
    await saisir(t, '87654321');
    await t.pumpAndSettle();

    expect(find.textContaining('Code actuel incorrect'), findsOneWidget);
    expect(find.textContaining('Saisissez votre code actuel'), findsOneWidget);
    expect(auth.failedAttempts, 1);
  });
}
