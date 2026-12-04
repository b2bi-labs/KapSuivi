// Aides de test pour le PIN et la clé maître : dérivation instantanée (1 000
// itérations au lieu de 250 000), PIN en octets comme dans l'application.
import 'dart:typed_data';

import 'package:kapsuivi/core/security/derivation_pin.dart';
import 'package:kapsuivi/core/security/encryption_service.dart';

/// Itérations utilisées par les tests (le plancher de production est de 250 000).
const iterationsTest = 1000;

/// PIN de test valide (8 chiffres).
const pinBon = '12345678';

/// PIN de test erroné (8 chiffres).
const pinMauvais = '00000000';

/// Clé maître de test (32 octets, déterministe).
Uint8List cleDeTest([int graine = 1]) =>
    Uint8List.fromList(List<int>.generate(32, (i) => (i * 31 + graine) & 0xFF));

/// Octets d'un PIN de test.
Uint8List pin(String chiffres) => Uint8List.fromList(chiffres.codeUnits);

/// Dérivation synchrone, sans isolate.
Future<Uint8List> derivationTest(Uint8List pin, Uint8List sel, int iterations) async =>
    derivationPinSynchrone(pin, sel, iterations);

/// Service de clé rapide pour les tests : même format d'enveloppe, 1 000
/// itérations. Plusieurs instances partagent le même coffre simulé.
EncryptionService serviceRapide() => EncryptionService(
      derivation: derivationTest,
      iterations: iterationsTest,
      iterationsMin: iterationsTest,
    );

/// Service dont la clé maître est déjà en mémoire (comme après la saisie du
/// PIN), sans toucher au coffre.
EncryptionService serviceAvecCle(Uint8List cle) =>
    serviceRapide()..definirCleMaitre(cle);

/// Comme [serviceRapide], en signalant chaque dérivation (pour vérifier qu'une
/// vérification à chaud ne dérive pas).
EncryptionService serviceCompteur(void Function() surDerivation) =>
    EncryptionService(
      derivation: (p, s, i) async {
        surDerivation();
        return derivationTest(p, s, i);
      },
      iterations: iterationsTest,
      iterationsMin: iterationsTest,
    );
