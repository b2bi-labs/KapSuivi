// Prototype P2 : débit et mémoire du flux chiffré sur un gros fichier.
// Désactivé par défaut (long). Pour l'exécuter :
//   $env:KS_P2_MO = "200"; flutter test test/p2_flux_benchmark_test.dart
// (JIT : les chiffres sont une borne basse, une release AOT est plus rapide).
import 'dart:async';
import 'dart:io';
import 'dart:math';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:kapsuivi/features/sauvegarde/data/format/flux_chiffre.dart';

void main() {
  final mo = int.tryParse(Platform.environment['KS_P2_MO'] ?? '');

  test('P2 : débit et mémoire bornée sur un fichier de $mo Mo', () async {
    final dir = Directory.systemTemp.createTempSync('kapsuivi_p2_');
    addTearDown(() => dir.deleteSync(recursive: true));
    final chiffre = File('${dir.path}/gros.ksbk');

    final r = Random(5);
    final bloc = Uint8List.fromList(List<int>.generate(1 << 20, (_) => r.nextInt(256)));
    final cle = FluxChiffre.deriverCle(Uint8List(16), Uint8List(16));
    final aad = Uint8List.fromList('en-tete'.codeUnits);

    Stream<List<int>> clair() async* {
      for (var i = 0; i < mo!; i++) {
        // Léger changement par bloc pour ne pas chiffrer 200 fois le même clair.
        bloc[0] = i & 0xFF;
        yield Uint8List.fromList(bloc);
      }
    }

    var pic = ProcessInfo.currentRss;
    final echant = Timer.periodic(const Duration(milliseconds: 100), (_) {
      pic = max(pic, ProcessInfo.currentRss);
    });
    final base = ProcessInfo.currentRss;

    final t0 = Stopwatch()..start();
    final sortie = chiffre.openWrite();
    await sortie.addStream(FluxChiffre.chiffrer(clair(), cle: cle, aad: aad));
    await sortie.close();
    final tChiffre = t0.elapsedMilliseconds;

    var octets = 0;
    var somme = 0;
    final t1 = Stopwatch()..start();
    await for (final m in FluxChiffre.dechiffrer(chiffre.openRead(), cle: cle, aad: aad)) {
      octets += m.length;
      somme = (somme + m[0] + m[m.length - 1]) & 0xFFFFFFFF;
    }
    final tDechiffre = t1.elapsedMilliseconds;
    echant.cancel();

    // Attendu : mêmes octets et mêmes premiers / derniers octets par message.
    var attendu = 0;
    for (var i = 0; i < mo!; i++) {
      bloc[0] = i & 0xFF;
      attendu = (attendu + bloc[0] + bloc[bloc.length - 1]) & 0xFFFFFFFF;
    }
    expect(octets, mo * (1 << 20));
    expect(somme, attendu);

    // ignore: avoid_print
    print('P2 $mo Mo : chiffrer ${(mo * 1000 / tChiffre).toStringAsFixed(1)} Mo/s '
        '($tChiffre ms), déchiffrer ${(mo * 1000 / tDechiffre).toStringAsFixed(1)} Mo/s '
        '($tDechiffre ms), RSS de base ${base >> 20} Mo, pic ${pic >> 20} Mo '
        '(+${(pic - base) >> 20} Mo)');
    // Mémoire bornée : bien en dessous de la taille du fichier.
    expect(pic - base, lessThan(mo * (1 << 20) ~/ 2));
  }, skip: mo == null ? 'définir KS_P2_MO (taille en Mo) pour l\'exécuter' : false,
      timeout: const Timeout(Duration(minutes: 30)));
}
