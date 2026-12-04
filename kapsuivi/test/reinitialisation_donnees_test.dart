// Réinitialisation des données (écran « Données illisibles », Windows) :
// supprime les données de l'application et elles seules, vide le coffre
// seulement si tout a été supprimé.
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:kapsuivi/core/utils/reinitialisation_donnees.dart';
import 'package:path/path.dart' as p;

void main() {
  late Directory racine;
  late Directory temp;

  bool existe(String chemin) =>
      FileSystemEntity.typeSync(chemin) != FileSystemEntityType.notFound;

  File ecrire(String rel, {Directory? dans}) {
    final f = File(p.join((dans ?? racine).path, rel));
    f.parent.createSync(recursive: true);
    f.writeAsStringSync('x');
    return f;
  }

  setUp(() {
    final base = Directory.systemTemp.createTempSync('reinit_');
    racine = Directory(p.join(base.path, 'support'))..createSync();
    temp = Directory(p.join(base.path, 'temp'))..createSync();
    addTearDown(() => base.deleteSync(recursive: true));

    for (final rel in [
      'kapsuivi_db.sqlite',
      'kapsuivi_db.sqlite-wal',
      'kapsuivi_db.sqlite-shm',
      'kapsuivi_db.sqlite-journal',
      'media/avatars/p1.enc',
      'media/bilans/m1.enc',
      'body_charts/f1.png',
      'restauration_en_cours.json',
      'restauration_resultat.json',
      'bak_media/x.enc',
      'bak_kapsuivi_db.sqlite',
      'in_media/y.enc',
      'in_clair.sqlite.tmp',
      'autre.tmp',
    ]) {
      ecrire(rel);
    }
    // Hors périmètre : ne doit jamais être touché.
    ecrire('notes_personnelles.txt');
    ecrire('dossier_inconnu/fichier.bin');
  });

  test('supprime les données de l\'application et elles seules', () async {
    var coffreVide = false;
    final r = await ReinitialisationDonnees(
      racineSupport: racine,
      viderCoffre: () async => coffreVide = true,
    ).executer();

    expect(r.complet, isTrue);
    expect(r.echecs, isEmpty);
    expect(coffreVide, isTrue);
    for (final rel in [
      'kapsuivi_db.sqlite',
      'kapsuivi_db.sqlite-wal',
      'kapsuivi_db.sqlite-shm',
      'kapsuivi_db.sqlite-journal',
      'media',
      'body_charts',
      'restauration_en_cours.json',
      'restauration_resultat.json',
      'bak_media',
      'bak_kapsuivi_db.sqlite',
      'in_media',
      'in_clair.sqlite.tmp',
      'autre.tmp',
    ]) {
      expect(existe(p.join(racine.path, rel)), isFalse, reason: rel);
    }
    expect(existe(p.join(racine.path, 'notes_personnelles.txt')), isTrue);
    expect(existe(p.join(racine.path, 'dossier_inconnu', 'fichier.bin')), isTrue);
    expect(racine.existsSync(), isTrue, reason: 'le dossier lui-même reste');
  });

  test('un élément qui résiste : signalé, le coffre n\'est PAS vidé', () async {
    var coffreVide = false;
    final r = await ReinitialisationDonnees(
      racineSupport: racine,
      viderCoffre: () async => coffreVide = true,
      supprimerEntree: (e) async {
        if (p.basename(e.path) == 'kapsuivi_db.sqlite') {
          throw const FileSystemException('fichier utilisé');
        }
        if (e is Directory) {
          await e.delete(recursive: true);
        } else {
          await e.delete();
        }
      },
    ).executer();

    expect(r.complet, isFalse);
    expect(r.echecs, ['kapsuivi_db.sqlite']);
    expect(coffreVide, isFalse,
        reason: 'ne jamais effacer la clé si la base est encore là');
  });

  test('échec du coffre : signalé', () async {
    final r = await ReinitialisationDonnees(
      racineSupport: racine,
      viderCoffre: () async => throw Exception('coffre indisponible'),
    ).executer();
    expect(r.complet, isFalse);
    expect(r.echecs.single, contains('coffre'));
  });

  test('copies temporaires supprimées (exports, médias déchiffrés)', () async {
    ecrire('exports/instantane_1.sqlite.tmp', dans: temp);
    ecrire('media_123.mp4', dans: temp);
    ecrire('autre_fichier.txt', dans: temp);

    await ReinitialisationDonnees(
      racineSupport: racine,
      dossierTemporaire: temp,
      viderCoffre: () async {},
    ).executer();

    expect(existe(p.join(temp.path, 'exports')), isFalse);
    expect(existe(p.join(temp.path, 'media_123.mp4')), isFalse);
    expect(existe(p.join(temp.path, 'autre_fichier.txt')), isTrue);
  });

  test('refuse un dossier invalide (racine d\'un disque)', () async {
    final disque = Directory(Directory.current.absolute.path.substring(0, 3));
    await expectLater(
      ReinitialisationDonnees(racineSupport: disque, viderCoffre: () async {})
          .executer(),
      throwsArgumentError,
    );
  });

  test('nomConcerne', () {
    for (final oui in [
      'kapsuivi_db.sqlite',
      'media',
      'body_charts',
      'bak_media',
      'in_media',
      'restauration_en_cours.json',
      'x.tmp',
    ]) {
      expect(ReinitialisationDonnees.nomConcerne(oui), isTrue, reason: oui);
    }
    for (final non in ['notes.txt', 'mediatheque', 'body_charts_perso', 'inbox']) {
      expect(ReinitialisationDonnees.nomConcerne(non), isFalse, reason: non);
    }
  });
}
