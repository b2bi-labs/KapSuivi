// Les instantanés en clair de la base, laissés par un export interrompu, sont
// supprimés au lancement et avant chaque export (spec securite-cles, 1.3).
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:kapsuivi/features/sauvegarde/data/export_service.dart';
import 'package:path/path.dart' as p;

void main() {
  late Directory dossier;

  setUp(() async {
    dossier = await Directory.systemTemp.createTemp('instantanes_');
  });

  tearDown(() async {
    if (await dossier.exists()) await dossier.delete(recursive: true);
  });

  Future<File> creer(String nom) async {
    final f = File(p.join(dossier.path, nom));
    await f.writeAsString('contenu');
    return f;
  }

  test('supprime les instantanés et leurs annexes SQLite, rien d\'autre',
      () async {
    final aSupprimer = [
      await creer('instantane_1767225600000000.sqlite.tmp'),
      await creer('instantane_1767225600000000.sqlite.tmp-journal'),
      await creer('instantane_1767225600000000.sqlite.tmp-wal'),
      await creer('instantane_1767225600000000.sqlite.tmp-shm'),
    ];
    final aGarder = [
      await creer('autre.sqlite.tmp'),
      await creer('instantane_abc.sqlite.tmp'),
      await creer('instantane_1.sqlite'),
      await creer('notes.txt'),
    ];

    expect(await ExportService.nettoyerInstantanes(dossier), 4);

    for (final f in aSupprimer) {
      expect(await f.exists(), isFalse, reason: p.basename(f.path));
    }
    for (final f in aGarder) {
      expect(await f.exists(), isTrue, reason: p.basename(f.path));
    }
  });

  test('un dossier absent ou vide ne pose aucun problème', () async {
    expect(await ExportService.nettoyerInstantanes(dossier), 0);
    await dossier.delete(recursive: true);
    expect(await ExportService.nettoyerInstantanes(dossier), 0);
  });

  test('le dossier par défaut est « exports » sous le dossier temporaire', () {
    final d = ExportService.dossierTemporaireParDefaut(Directory('/tmp/x'));
    expect(p.basename(d.path), 'exports');
  });
}
