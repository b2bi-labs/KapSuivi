import 'dart:isolate';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:pointycastle/export.dart'
    show HMac, PBKDF2KeyDerivator, Pbkdf2Parameters, SHA256Digest;

/// Dérive une clé de 32 octets du PIN : PBKDF2-HMAC-SHA256.
typedef DerivationPin = Future<Uint8List> Function(
  Uint8List pin,
  Uint8List sel,
  int iterations,
);

const _canalKdf = MethodChannel('fr.kapsuivi/kdf');

/// Dérivation par défaut : **native sous Android** (`SecretKeyFactory`, canal
/// `fr.kapsuivi/kdf`, environ 1 s pour 250 000 itérations sur la Galaxy Tab S5e),
/// Dart pur dans un isolate ailleurs (Windows : environ 1 s pour 250 000
/// itérations ; une version native `BCrypt` reste possible, voir la spec
/// `securite-cles`). Repli sur le Dart pur si le canal n'existe pas (tests).
Future<Uint8List> derivationPinParDefaut(
  Uint8List pin,
  Uint8List sel,
  int iterations,
) async {
  if (!kIsWeb && defaultTargetPlatform == TargetPlatform.android) {
    try {
      final r = await _canalKdf.invokeMapMethod<String, Object?>('pbkdf2', {
        'pin': pin,
        'sel': sel,
        'iterations': iterations,
        'longueur': 32,
      });
      final cle = r?['cle'];
      if (cle is List && cle.length == 32) {
        return Uint8List.fromList(cle.cast<int>());
      }
    } on MissingPluginException {
      // Pas de canal natif : repli sur le Dart pur.
    }
  }
  return derivationPinDart(pin, sel, iterations);
}

/// PBKDF2-HMAC-SHA256 en Dart pur, dans un isolate (n'occupe pas l'interface).
Future<Uint8List> derivationPinDart(
  Uint8List pin,
  Uint8List sel,
  int iterations,
) =>
    Isolate.run(() => derivationPinSynchrone(pin, sel, iterations));

/// Version synchrone (tests et isolate).
Uint8List derivationPinSynchrone(Uint8List pin, Uint8List sel, int iterations) {
  final derivateur = PBKDF2KeyDerivator(HMac(SHA256Digest(), 64))
    ..init(Pbkdf2Parameters(sel, iterations, 32));
  return derivateur.process(pin);
}
