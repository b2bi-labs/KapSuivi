// Authentification par PIN avec clé enveloppée (spec securite-cles, tâches 3.2 à
// 3.4 et 3.6) : PIN de 8 chiffres, trois états d'échec, biométrie seulement à
// chaud, et ouverture de la base seulement après le déverrouillage.
import 'dart:typed_data';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kapsuivi/core/constants/app_constants.dart';
import 'package:kapsuivi/core/database/app_database.dart';
import 'package:kapsuivi/core/security/auth_service.dart';
import 'package:kapsuivi/features/auth/presentation/providers/auth_provider.dart';

import 'helpers_pin.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  const stockage = FlutterSecureStorage();

  setUp(() => FlutterSecureStorage.setMockInitialValues({}));

  /// Installe un PIN puis retourne un service **à froid** (nouveau lancement).
  Future<AuthService> froid() async {
    await AuthService(serviceRapide()).setupPin(pin(pinBon));
    return AuthService(serviceRapide());
  }

  group('PIN de 8 chiffres', () {
    test('la longueur est de 8', () {
      expect(AppConstants.pinLength, 8);
    });

    test('accepte 8 chiffres, refuse le reste', () async {
      expect(AuthService.pinValide(pin('12345678')), isTrue);
      expect(AuthService.pinValide(pin('123456')), isFalse);
      expect(AuthService.pinValide(pin('1234567')), isFalse);
      expect(AuthService.pinValide(pin('123456789')), isFalse);
      expect(AuthService.pinValide(pin('1234567a')), isFalse);
      expect(AuthService.pinValide(pin('1234 678')), isFalse);
      expect(AuthService.pinValide(Uint8List(0)), isFalse);
    });

    test('setupPin refuse un PIN de 6 chiffres et ne crée rien', () async {
      final auth = AuthService(serviceRapide());
      await expectLater(
        auth.setupPin(pin('123456')),
        throwsA(isA<FormatException>()),
      );
      expect(await auth.hasPinConfigured, isFalse);
      expect(await stockage.readAll(), isEmpty);
    });
  });

  group('trois états d\'échec', () {
    test('PIN erroné : compte comme un essai', () async {
      final auth = await froid();
      expect(await auth.authenticateWithPin(pin(pinMauvais)),
          ResultatConnexion.pinIncorrect);
      expect(auth.failedAttempts, 1);
      expect(auth.isAuthenticated, isFalse);
    });

    test('clé inutilisable : ne compte pas, ne bloque jamais', () async {
      final auth = await froid();
      // Somme de contrôle fausse.
      final v = (await stockage.read(key: AppConstants.keyCleEnveloppe))!;
      await stockage.write(
        key: AppConstants.keyCleEnveloppe,
        value: '${v.split(':')[0]}:${'0' * 64}',
      );
      for (var i = 0; i < AppConstants.pinMaxAttempts + 2; i++) {
        expect(await auth.authenticateWithPin(pin(pinBon)),
            ResultatConnexion.cleInutilisable);
      }
      expect(auth.failedAttempts, 0);
      expect(auth.isLocked, isFalse);
      expect(await auth.revaliderPin(pin(pinBon)), isFalse);
      expect(auth.failedAttempts, 0);
    });

    test('coffre vide : clé inutilisable, aucun essai compté', () async {
      final auth = await froid();
      FlutterSecureStorage.setMockInitialValues({});
      expect(await auth.authenticateWithPin(pin(pinBon)),
          ResultatConnexion.cleInutilisable);
      expect(auth.failedAttempts, 0);
    });
  });

  group('déverrouillage à chaud', () {
    test('après le PIN, la revalidation ne dérive pas', () async {
      await AuthService(serviceRapide()).setupPin(pin(pinBon));
      var derivations = 0;
      final enc = serviceCompteur(() => derivations++);
      final auth = AuthService(enc);
      expect(await auth.authenticateWithPin(pin(pinBon)), ResultatConnexion.ok);
      final apresFroid = derivations;
      expect(apresFroid, greaterThan(0));

      expect(await auth.revaliderPin(pin(pinBon)), isTrue);
      expect(await auth.revaliderPin(pin(pinMauvais)), isFalse);
      expect(await auth.authenticateWithPin(pin(pinBon)), ResultatConnexion.ok);
      expect(derivations, apresFroid);
    });
  });

  group('biométrie', () {
    test('refusée au démarrage à froid (clé pas en mémoire)', () async {
      final auth = await froid();
      expect(auth.cleEnMemoire, isFalse);
      expect(await auth.authenticateWithBiometrics(), isFalse);
      expect(auth.isAuthenticated, isFalse);
    });

    test('la clé n\'est en mémoire qu\'après le PIN', () async {
      final auth = await froid();
      expect(auth.cleEnMemoire, isFalse);
      await auth.authenticateWithPin(pin(pinBon));
      expect(auth.cleEnMemoire, isTrue);
    });
  });

  group('ouverture de la base seulement après le déverrouillage', () {
    late List<String> evenements;
    late List<ErreurDemarrage> erreurs;

    AuthNotifier notifier(
      AuthService auth, {
      Future<void> Function()? ouvrir,
    }) {
      final n = AuthNotifier(
        auth,
        ouvrirBase: ouvrir ?? () async => evenements.add('ouverture'),
        surErreur: erreurs.add,
      );
      addTearDown(n.dispose);
      return n;
    }

    setUp(() {
      evenements = [];
      erreurs = [];
    });

    test('mauvais PIN : la base n\'est pas ouverte', () async {
      final n = notifier(await froid());
      expect(await n.loginWithPin(pin(pinMauvais)), isFalse);
      expect(evenements, isEmpty);
      expect(erreurs, isEmpty);
      expect(n.isAuthenticated, isFalse);
    });

    test('bon PIN : la base s\'ouvre, la session est ouverte', () async {
      final n = notifier(await froid());
      expect(await n.loginWithPin(pin(pinBon)), isTrue);
      expect(evenements, ['ouverture']);
      expect(n.isAuthenticated, isTrue);
    });

    test('clé inutilisable : écran « Données illisibles », base non ouverte',
        () async {
      final auth = await froid();
      FlutterSecureStorage.setMockInitialValues({});
      final n = notifier(auth);
      expect(await n.loginWithPin(pin(pinBon)), isFalse);
      expect(evenements, isEmpty);
      expect(erreurs, hasLength(1));
      expect(erreurs.single.baseIllisible, isFalse);
      expect(n.isAuthenticated, isFalse);
      expect(n.failedAttempts, 0);
    });

    test('base illisible avec le bon PIN : « Base endommagée », pas un essai',
        () async {
      final n = notifier(
        await froid(),
        ouvrir: () async => throw const BaseIllisibleException('NOTADB'),
      );
      expect(await n.loginWithPin(pin(pinBon)), isFalse);
      expect(erreurs, hasLength(1));
      expect(erreurs.single.baseIllisible, isTrue);
      expect(erreurs.single.detail, 'NOTADB');
      expect(n.isAuthenticated, isFalse);
      expect(n.failedAttempts, 0);
    });

    test('première installation : le PIN créé ouvre la base', () async {
      final n = notifier(AuthService(serviceRapide()));
      expect(await n.setupPin(pin(pinBon)), isTrue);
      expect(evenements, ['ouverture']);
      expect(n.isAuthenticated, isTrue);
    });
  });

  group('changement de PIN', () {
    final nouveau = pin('87654321');

    test('ok : l\'ancien PIN est refusé, le nouveau ouvre à froid', () async {
      final auth = await froid();
      await auth.authenticateWithPin(pin(pinBon));
      expect(await auth.changerPin(ancien: pin(pinBon), nouveau: nouveau),
          ResultatConnexion.ok);
      expect(auth.isAuthenticated, isTrue, reason: 'session inchangée');

      final apres = AuthService(serviceRapide());
      expect(await apres.authenticateWithPin(pin(pinBon)),
          ResultatConnexion.pinIncorrect);
      expect(await apres.authenticateWithPin(nouveau), ResultatConnexion.ok);
    });

    test('mauvais ancien PIN : compté, rien ne change', () async {
      final auth = await froid();
      await auth.authenticateWithPin(pin(pinBon));
      final avant = await stockage.readAll();
      expect(await auth.changerPin(ancien: pin(pinMauvais), nouveau: nouveau),
          ResultatConnexion.pinIncorrect);
      expect(auth.failedAttempts, 1);
      expect(await stockage.read(key: AppConstants.keyCleEnveloppe),
          avant[AppConstants.keyCleEnveloppe]);
    });

    test('blocage après 5 essais, même avec le bon PIN', () async {
      final auth = await froid();
      await auth.authenticateWithPin(pin(pinBon));
      for (var i = 0; i < AppConstants.pinMaxAttempts; i++) {
        await auth.changerPin(ancien: pin(pinMauvais), nouveau: nouveau);
      }
      expect(await auth.changerPin(ancien: pin(pinBon), nouveau: nouveau),
          ResultatConnexion.bloque);
    });

    test('nouveau PIN invalide ou identique : refusé', () async {
      final auth = await froid();
      await auth.authenticateWithPin(pin(pinBon));
      await expectLater(
          auth.changerPin(ancien: pin(pinBon), nouveau: pin('123456')),
          throwsA(isA<FormatException>()));
      await expectLater(
          auth.changerPin(ancien: pin(pinBon), nouveau: pin(pinBon)),
          throwsA(isA<FormatException>()));
    });
  });}
