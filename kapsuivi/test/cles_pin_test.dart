// Clé maître enveloppée par le PIN (spec securite-cles, tâches 3.1 à 3.3 et 3.6) :
// création, démarrage à froid, vérificateur à chaud, états d'échec et changement
// de PIN interrompu à chaque étape.
import 'dart:typed_data';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kapsuivi/core/constants/app_constants.dart';
import 'package:kapsuivi/core/security/encryption_service.dart';
import 'package:kapsuivi/core/security/enveloppe_cle.dart';

import 'helpers_pin.dart';

class _Arret implements Exception {}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  const stockage = FlutterSecureStorage();
  final ancien = pin(pinBon);
  const autrePin = '87654321';

  setUp(() => FlutterSecureStorage.setMockInitialValues({}));

  Future<EncryptionService> installe() async {
    final s = serviceRapide();
    await s.creerCle(ancien);
    return s;
  }

  group('création et démarrage à froid', () {
    test('sans enveloppe : aucun PIN, clé indisponible', () async {
      final s = serviceRapide();
      expect(await s.hasEnveloppe(), isFalse);
      expect(await s.hasPinSet(), isFalse);
      expect(s.deverrouille, isFalse);
      expect(() => s.cleMaitre, throwsA(isA<CleVerrouilleeException>()));
    });

    test('création : clé de 32 octets en mémoire, enveloppe rangée', () async {
      final s = await installe();
      expect(s.deverrouille, isTrue);
      expect(s.cleMaitre, hasLength(32));
      expect(await s.hasEnveloppe(), isTrue);
      final valeur = await stockage.read(key: AppConstants.keyCleEnveloppe);
      expect(EnveloppeCle.depuisValeurStockee(valeur!), hasLength(98));
    });

    test('le coffre ne contient ni la clé ni le PIN en clair', () async {
      final s = await installe();
      final tout = (await stockage.readAll()).values.join('|');
      expect(tout.contains(pinBon), isFalse);
      // Aucune ancienne entrée de PIN ni de clé.
      final cles = (await stockage.readAll()).keys;
      expect(cles, isNot(contains('pin_hash')));
      expect(cles, isNot(contains('pin_salt')));
      expect(cles, isNot(contains('db_encryption_key')));
      expect(s.cleMaitre, isNotEmpty);
    });

    test('une enveloppe existante n\'est jamais remplacée', () async {
      await installe();
      await expectLater(
          serviceRapide().creerCle(pin(autrePin)), throwsA(isA<StateError>()));
      expect(await serviceRapide().deverrouiller(ancien),
          ResultatDeverrouillage.ok);
    });

    test('redémarrage à froid : le bon PIN restitue la même clé', () async {
      final premier = await installe();
      final cle = Uint8List.fromList(premier.cleMaitre);

      final froid = serviceRapide();
      expect(froid.deverrouille, isFalse);
      expect(await froid.deverrouiller(ancien), ResultatDeverrouillage.ok);
      expect(froid.cleMaitre, cle);
    });

    test('redémarrage à froid : un mauvais PIN ne donne pas la clé', () async {
      await installe();
      final froid = serviceRapide();
      expect(await froid.deverrouiller(pin(pinMauvais)),
          ResultatDeverrouillage.pinIncorrect);
      expect(froid.deverrouille, isFalse);
      expect(() => froid.cleMaitre, throwsA(isA<CleVerrouilleeException>()));
    });
  });

  group('vérificateur à chaud', () {
    test('avant déverrouillage : toujours faux', () async {
      await installe();
      expect(serviceRapide().verifierPinAChaud(ancien), isFalse);
    });

    test('après déverrouillage : bon PIN accepté, autre refusé, sans dériver',
        () async {
      await installe();
      var derivations = 0;
      final s = EncryptionService(
        derivation: (p, sel, i) async {
          derivations++;
          return derivationTest(p, sel, i);
        },
        iterations: iterationsTest,
        iterationsMin: iterationsTest,
      );
      await s.deverrouiller(ancien);
      final apres = derivations;
      expect(s.verifierPinAChaud(ancien), isTrue);
      expect(s.verifierPinAChaud(pin(pinMauvais)), isFalse);
      expect(s.verifierPinAChaud(pin('1234567')), isFalse);
      expect(derivations, apres, reason: 'aucune dérivation à chaud');
    });

    test('le vérificateur n\'est jamais écrit dans le coffre', () async {
      await installe();
      final cles = (await stockage.readAll()).keys.toSet();
      expect(cles, {AppConstants.keyCleEnveloppe});
    });
  });

  group('états d\'échec (rien n\'est supprimé ni remplacé)', () {
    Future<void> attendre(
      Map<String, String> coffre,
      ResultatDeverrouillage attendu,
    ) async {
      FlutterSecureStorage.setMockInitialValues(coffre);
      final s = serviceRapide();
      expect(await s.deverrouiller(ancien), attendu);
      expect(s.deverrouille, isFalse);
      expect(await stockage.readAll(), coffre,
          reason: 'le coffre ne doit pas être modifié');
    }

    Future<String> valeurSaine() async {
      await installe();
      return (await stockage.read(key: AppConstants.keyCleEnveloppe))!;
    }

    test('coffre vide : clé inutilisable', () async {
      await attendre({}, ResultatDeverrouillage.cleInutilisable);
    });

    test('valeur tronquée : clé inutilisable', () async {
      final v = await valeurSaine();
      await attendre({AppConstants.keyCleEnveloppe: v.substring(0, 40)},
          ResultatDeverrouillage.cleInutilisable);
    });

    test('somme de contrôle fausse : clé inutilisable, pas « PIN erroné »',
        () async {
      final v = await valeurSaine();
      final parties = v.split(':');
      final fausse = '${parties[0]}:${'0' * 64}';
      await attendre({AppConstants.keyCleEnveloppe: fausse},
          ResultatDeverrouillage.cleInutilisable);
    });

    test('version inconnue (somme recalculée) : clé inutilisable', () async {
      final v = await valeurSaine();
      final e = EnveloppeCle.depuisValeurStockee(v);
      e[0] = 7;
      await attendre(
        {AppConstants.keyCleEnveloppe: EnveloppeCle.versValeurStockee(e)},
        ResultatDeverrouillage.cleInutilisable,
      );
    });

    test('itérations sous le plancher (somme recalculée) : clé inutilisable',
        () async {
      await installe();
      FlutterSecureStorage.setMockInitialValues(
          await stockage.readAll()); // enveloppe à 1 000 itérations
      final plusExigeant = EncryptionService(
        derivation: derivationTest,
        iterations: 5000,
        iterationsMin: 5000,
      );
      expect(await plusExigeant.deverrouiller(ancien),
          ResultatDeverrouillage.cleInutilisable);
    });

    test('enveloppe saine mais mauvais PIN : seul cas « PIN erroné »',
        () async {
      final v = await valeurSaine();
      FlutterSecureStorage.setMockInitialValues(
          {AppConstants.keyCleEnveloppe: v});
      final s = serviceRapide();
      expect(await s.deverrouiller(pin(pinMauvais)),
          ResultatDeverrouillage.pinIncorrect);
      expect(await stockage.read(key: AppConstants.keyCleEnveloppe), v);
    });
  });

  group('changement de PIN', () {
    test('nominal : nouveau PIN accepté après redémarrage, ancien refusé',
        () async {
      final s = await installe();
      final cle = Uint8List.fromList(s.cleMaitre);
      expect(
        await s.changerPin(ancien: ancien, nouveau: pin(autrePin)),
        ResultatDeverrouillage.ok,
      );
      // À chaud : le vérificateur suit le nouveau PIN.
      expect(s.verifierPinAChaud(pin(autrePin)), isTrue);
      expect(s.verifierPinAChaud(ancien), isFalse);
      // La clé ne change pas : les données restent lisibles.
      expect(s.cleMaitre, cle);

      final froid = serviceRapide();
      expect(await froid.deverrouiller(ancien),
          ResultatDeverrouillage.pinIncorrect);
      expect(await froid.deverrouiller(pin(autrePin)),
          ResultatDeverrouillage.ok);
      expect(froid.cleMaitre, cle);
      expect((await stockage.readAll()).keys.toSet(),
          {AppConstants.keyCleEnveloppe},
          reason: 'aucune enveloppe provisoire ne doit rester');
    });

    test('mauvais ancien PIN : refusé, rien ne change', () async {
      final s = await installe();
      final avant = await stockage.readAll();
      expect(
        await s.changerPin(ancien: pin(pinMauvais), nouveau: pin(autrePin)),
        ResultatDeverrouillage.pinIncorrect,
      );
      expect(await stockage.readAll(), avant);
    });

    for (final etape in EtapeChangementPin.values) {
      group('interrompu : ${etape.name}', () {
        late Uint8List cle;

        setUp(() async {
          FlutterSecureStorage.setMockInitialValues({});
          final s = await installe();
          cle = Uint8List.fromList(s.cleMaitre);
          s.interruption = (e) async {
            if (e == etape) throw _Arret();
          };
          await expectLater(
            s.changerPin(ancien: ancien, nouveau: pin(autrePin)),
            throwsA(isA<_Arret>()),
          );
        });

        // Avant le remplacement : l'ancien PIN reste valable. Après : le
        // nouveau. Entre les deux (enveloppe suivante écrite) : les deux.
        final ancienValable = etape != EtapeChangementPin.apresRemplacement;
        final nouveauValable = etape != EtapeChangementPin.apresVerificationAncien;

        test('l\'ancien PIN ${ancienValable ? "ouvre" : "n\'ouvre plus"}',
            () async {
          final froid = serviceRapide();
          expect(
            await froid.deverrouiller(ancien),
            ancienValable
                ? ResultatDeverrouillage.ok
                : ResultatDeverrouillage.pinIncorrect,
          );
          if (ancienValable) expect(froid.cleMaitre, cle);
        });

        test('le nouveau PIN ${nouveauValable ? "ouvre" : "n\'ouvre pas"}',
            () async {
          final froid = serviceRapide();
          expect(
            await froid.deverrouiller(pin(autrePin)),
            nouveauValable
                ? ResultatDeverrouillage.ok
                : ResultatDeverrouillage.pinIncorrect,
          );
          if (nouveauValable) expect(froid.cleMaitre, cle);
        });

        test('après un déverrouillage, l\'état est cohérent (un seul PIN, '
            'aucune enveloppe provisoire)', () async {
          // L'utilisateur essaie d'abord le PIN qu'il croit valable.
          final choisi = nouveauValable ? pin(autrePin) : ancien;
          expect(await serviceRapide().deverrouiller(choisi),
              ResultatDeverrouillage.ok);
          expect((await stockage.readAll()).keys.toSet(),
              {AppConstants.keyCleEnveloppe});
          // Un nouveau démarrage ouvre toujours avec ce PIN.
          expect(await serviceRapide().deverrouiller(choisi),
              ResultatDeverrouillage.ok);
        });
      });
    }
  });
}
