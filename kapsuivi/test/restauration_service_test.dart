// RestaurationService (spec sauvegarde-restauration, Requirement 8 à 10, 16 et
// design §6, §7) : de bout en bout d'un appareil A vers un appareil B de clé
// différente, annulation, retour arrière, reprise après coupure, refus.
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:kapsuivi/core/database/app_database.dart';
import 'package:kapsuivi/core/security/format_enc.dart';
import 'package:kapsuivi/features/sauvegarde/data/format/format_ksbak.dart';
import 'package:kapsuivi/features/sauvegarde/data/format/metadonnees_ksbak.dart';
import 'package:kapsuivi/features/sauvegarde/data/marqueur.dart';
import 'package:kapsuivi/features/sauvegarde/data/pass_sauvegarde.dart';
import 'package:kapsuivi/features/sauvegarde/data/recensement.dart';
import 'package:kapsuivi/features/sauvegarde/data/restauration_service.dart';

import 'helpers_sauvegarde.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late Appareil a; // source de la sauvegarde
  late Appareil b; // appareil qui restaure (clé différente, données propres)
  late Uint8List fichier;
  late PassSauvegarde pass;
  late CompteursSauvegarde compteursA;
  late String instanceA;
  late String instanceBAvant;
  late RestaurationService service;

  File dans(String rel) => File('${b.dossier.path}/$rel');
  bool existe(String rel) => FileSystemEntity.typeSync('${b.dossier.path}/$rel') !=
      FileSystemEntityType.notFound;

  Future<void> preparer({PassSauvegarde? avec}) => service.preparer(
        ouvrir: ouvrirOctets(fichier),
        pass: avec ?? pass,
        cleBase: b.cle,
        cleMedias: b.cle,
      );

  Future<void> basculer({Future<void> Function()? cleNeuve}) => service.basculer(
        fermerBase: () => b.db.close(),
        installerCleNeuve: cleNeuve,
      );

  Future<List<String>> patients(AppDatabase db) async =>
      [for (final p in await db.select(db.patients).get()) p.uuid];

  /// Ouvre la base de B, lit les patients, la referme (Windows verrouille les fichiers).
  Future<List<String>> patientsDeB() async {
    final db = b.rouvrir();
    try {
      return await patients(db);
    } finally {
      await db.close();
    }
  }

  setUp(() async {
    a = Appareil.creer(21);
    await a.seed(uuidPatient: 'p1');
    final passes = await a.passVerifie();
    final r = await exporterEnMemoire(a.export(passes));
    fichier = r.octets;
    compteursA = r.resultat.compteurs;
    pass = PassSauvegarde.depuisSecret((await passes.lire())!.secret);
    instanceA = (await a.db.select(a.db.instances).getSingle()).instanceId;

    b = Appareil.creer(22);
    await b.seed(uuidPatient: 'pB');
    instanceBAvant = (await b.db.select(b.db.instances).getSingle()).instanceId;
    service = RestaurationService(
      racineSupport: b.dossier,
      chiffreur: b.enc,
      schemaVersionCourant: b.db.schemaVersion,
    );
  });
  tearDown(() async {
    await a.fermer();
    await b.fermer();
    a.supprimer();
    b.supprimer();
  });

  test('restauration complète A → B : données, médias rechiffrés, nouvelle instance',
      () async {
    final meta = await service.examiner(ouvrirOctets(fichier), pass);
    expect(meta.compteurs, compteursA);

    await preparer();
    // Pendant la préparation la production est intacte.
    expect(await patients(b.db), ['pB']);
    expect(existe('in_kapsuivi_db.sqlite'), isTrue);

    await basculer();
    expect((await service.marqueur.lire())!.etat, EtatMarqueur.reussie);
    expect(existe('bak_media'), isTrue);
    expect(existe('bak_kapsuivi_db.sqlite'), isTrue);
    expect(existe('in_media'), isFalse);

    final db = b.rouvrir();
    addTearDown(db.close);
    expect(await patients(db), ['p1']); // les données de B ont été remplacées
    expect((await db.select(db.templates).get()).single.uuid, 'tpl1');

    // Contrôles de l'écran de confirmation : mêmes compteurs que l'export.
    final v = await service.verifier(db);
    expect(v.saine, isTrue);
    expect(v.compteurs, compteursA);

    // Médias lisibles avec la clé de B, et plus avec celle de A.
    b.db = db;
    expect(await b.lireMedia('avatars/p1.enc'), Appareil.avatar);
    expect(await b.lireMedia('bilans/m1.enc'), Appareil.photo1);
    expect(await b.lireMedia('bilans/m2.enc'), Appareil.photo2);
    final brut = await dans('media/bilans/m1.enc').readAsBytes();
    expect(() => FormatEnc.dechiffrer(b.enc, brut, [a.cle]),
        throwsA(isA<FormatEncInvalideException>()));
    expect(await dans('body_charts/f1.png').readAsBytes(), Appareil.fondImage);

    // Nouvel instance_id : ni celui de A, ni l'ancien de B.
    final instance = (await db.select(db.instances).getSingle()).instanceId;
    expect(instance, isNot(instanceA));
    expect(instance, isNot(instanceBAvant));
    // Le pass de la sauvegarde remplace celui de B, et reste à revérifier.
    expect((await db.select(db.passSauvegardes).getSingle()).secret, pass.secret);

    // Décision : au lancement, seule la confirmation est proposée.
    expect(await service.reprendreAuLancement(), LancementRestauration.confirmationRequise);
    await service.confirmer();
    expect(existe('bak_media'), isFalse);
    expect(existe('bak_kapsuivi_db.sqlite'), isFalse);
    expect(await service.marqueur.lire(), isNull);
    expect((await service.marqueur.lireResultat())!.resultat, 'reussie');
  });

  /// Restaure en relevant, à chaque morceau lu du fichier, les copies de base en
  /// clair présentes sur le disque de B.
  Future<List<String>> copiesPendantLaRestauration(
      RestaurationService s) async {
    final vues = <String>[];
    var releves = 0;
    await s.preparer(
      ouvrir: ouvrirOctets(fichier),
      pass: pass,
      cleBase: b.cle,
      cleMedias: b.cle,
      // Appelée à chaque morceau décodé : on relève alors le disque.
      progression: (_, _) {
        releves++;
        for (final e in b.dossier.listSync(recursive: true)) {
          if (e is File && e.path.contains('clair')) vues.add(e.path);
        }
      },
    );
    expect(releves, greaterThan(0), reason: 'aucun relevé : test sans valeur');
    return vues;
  }

  test('base en clair en mémoire : aucun fichier en clair pendant la restauration',
      () async {
    final vues = await copiesPendantLaRestauration(service);
    expect(vues, isEmpty, reason: 'une base en clair est apparue sur le disque');
    expect(existe('in_clair.sqlite.tmp'), isFalse);

    await basculer();
    final db = b.rouvrir();
    addTearDown(db.close);
    expect(await patients(db), ['p1']);
    expect((await service.verifier(db)).compteurs, compteursA);
    expect((await service.verifier(db)).saine, isTrue);
  });

  test('base au-delà du seuil : repli sur un fichier, supprimé, même résultat',
      () async {
    final petit = RestaurationService(
      racineSupport: b.dossier,
      chiffreur: b.enc,
      schemaVersionCourant: b.db.schemaVersion,
      seuilMemoire: 1024, // la base de test dépasse ce seuil
    );
    final vues = await copiesPendantLaRestauration(petit);
    expect(vues, isNotEmpty, reason: 'le repli devrait passer par un fichier');
    expect(existe('in_clair.sqlite.tmp'), isFalse, reason: 'fichier non supprimé');

    await petit.basculer(fermerBase: () => b.db.close());
    final db = b.rouvrir();
    addTearDown(db.close);
    expect(await patients(db), ['p1']);
    expect((await petit.verifier(db)).compteurs, compteursA);
  });

  test('échec pendant la restauration : aucune base en clair ne subsiste',
      () async {
    // Flux interrompu après le début de la base (erreur de lecture).
    Stream<List<int>> Function() coupe(Stream<List<int>> Function() src) =>
        () async* {
          var n = 0;
          await for (final m in src()) {
            if (++n == 6) throw const FileSystemException('lecture interrompue');
            yield m;
          }
        };
    await expectLater(
      service.preparer(
        ouvrir: coupe(ouvrirOctets(fichier, morceau: 512)),
        pass: pass,
        cleBase: b.cle,
        cleMedias: b.cle,
      ),
      throwsA(anything),
    );
    expect(existe('in_clair.sqlite.tmp'), isFalse);
    expect(existe('in_kapsuivi_db.sqlite'), isFalse);
    expect(await patients(b.db), ['pB'], reason: 'production intacte');
  });

  test('annulation : l\'état précédent de B revient intact', () async {
    await preparer();
    await basculer();
    await service.annuler();

    final db = b.rouvrir();
    addTearDown(db.close);
    expect(await patients(db), ['pB']);
    expect((await db.select(db.instances).getSingle()).instanceId, instanceBAvant);
    b.db = db;
    expect(await b.lireMedia('avatars/pB.enc'), Appareil.avatar);
    for (final n in ['in_media', 'bak_media', 'in_kapsuivi_db.sqlite', 'bak_kapsuivi_db.sqlite']) {
      expect(existe(n), isFalse, reason: n);
    }
    expect(await service.marqueur.lire(), isNull);
    expect((await service.marqueur.lireResultat())!.resultat, 'annulee');
  });

  test('échec en cours de bascule : retour arrière complet', () async {
    await preparer();
    // La bascule échouera après avoir mis la production de côté.
    await Directory('${b.dossier.path}/in_body_charts').delete(recursive: true);
    await expectLater(basculer(), throwsA(isA<FileSystemException>()));

    final db = b.rouvrir();
    addTearDown(db.close);
    expect(await patients(db), ['pB']);
    b.db = db;
    expect(await b.lireMedia('avatars/pB.enc'), Appareil.avatar);
    expect(existe('body_charts/f1.png'), isTrue);
    for (final n in ['in_media', 'bak_media', 'bak_kapsuivi_db.sqlite', 'bak_body_charts']) {
      expect(existe(n), isFalse, reason: n);
    }
    expect(await service.marqueur.lire(), isNull);
    expect((await service.marqueur.lireResultat())!.resultat, 'echec');
  });

  test('un bak_ préexistant bloque la bascule sans rien toucher', () async {
    await preparer();
    await Directory('${b.dossier.path}/bak_media').create();
    await expectLater(basculer(), throwsA(isA<FileSystemException>()));
    expect(await patientsDeB(), ['pB']);
    expect(existe('media/avatars/pB.enc'), isTrue);
    expect(existe('bak_media'), isTrue); // laissé tel quel
  });

  test('mauvais pass : rien n\'est créé ni modifié', () async {
    final autre = PassSauvegarde.generer();
    await expectLater(preparer(avec: autre), throwsA(isA<KsbakAltereException>()));
    expect(existe('restauration_en_cours.json'), isFalse);
    expect(existe('in_media'), isFalse);
    expect(await patients(b.db), ['pB']);
  });

  test('schéma plus récent que l\'application : refusé avant toute modification',
      () async {
    final sel = octetsDe(16, 9);
    final b2 = BytesBuilder();
    await for (final m in FormatKsbak.ecrire(
      pass: pass,
      passUuid: 'u',
      sel: sel,
      metadonnees: MetadonneesKsbak(
        schemaVersion: 99,
        appVersion: '9.9',
        dateCreation: DateTime.now(),
        nomPraticien: 'X',
        nomAppareil: 'Y',
        tailleDonnees: 0,
        compteurs: compteursA,
      ),
      entrees: const [],
    )) {
      b2.add(m);
    }
    await expectLater(
      service.preparer(
        ouvrir: ouvrirOctets(b2.takeBytes()),
        pass: pass,
        cleBase: b.cle,
        cleMedias: b.cle,
      ),
      throwsA(isA<SchemaPlusRecentException>()),
    );
    expect(existe('restauration_en_cours.json'), isFalse);
    expect(existe('in_kapsuivi_db.sqlite'), isFalse);
  });

  test('espace insuffisant : refusé avant toute modification', () async {
    final petit = RestaurationService(
      racineSupport: b.dossier,
      chiffreur: b.enc,
      schemaVersionCourant: b.db.schemaVersion,
      espaceLibre: () async => 10,
    );
    await expectLater(
      petit.preparer(
        ouvrir: ouvrirOctets(fichier),
        pass: pass,
        cleBase: b.cle,
        cleMedias: b.cle,
      ),
      throwsA(isA<EspaceInsuffisantException>()),
    );
    expect(existe('in_media'), isFalse);
  });

  test('sauvegarde sans base : échec nettoyé, production intacte', () async {
    final sel = octetsDe(16, 9);
    final octets = BytesBuilder();
    await for (final m in FormatKsbak.ecrire(
      pass: pass,
      passUuid: 'u',
      sel: sel,
      metadonnees: MetadonneesKsbak(
        schemaVersion: 6,
        appVersion: '0',
        dateCreation: DateTime.now(),
        nomPraticien: 'X',
        nomAppareil: 'Y',
        tailleDonnees: 0,
        compteurs: compteursA,
      ),
      entrees: [
        EntreeAEcrire(
          chemin: 'media/a.enc',
          tailleMax: 3,
          contenu: () => Stream.value(Uint8List.fromList([1, 2, 3])),
        ),
      ],
    )) {
      octets.add(m);
    }
    await expectLater(
      service.preparer(
        ouvrir: ouvrirOctets(octets.takeBytes()),
        pass: pass,
        cleBase: b.cle,
        cleMedias: b.cle,
      ),
      throwsA(isA<KsbakInvalideException>()),
    );
    expect(existe('in_media'), isFalse);
    expect(await service.marqueur.lire(), isNull);
    expect((await service.marqueur.lireResultat())!.resultat, 'echec');
    expect(await patients(b.db), ['pB']);
  });

  test('média illisible à l\'export : ignoré, les autres restaurés', () async {
    final passes = await a.passVerifie();
    final corrompu = await a.fichierMedia('bilans/m1.enc').readAsBytes();
    corrompu[40] ^= 1;
    await a.fichierMedia('bilans/m1.enc').writeAsBytes(corrompu);
    final r = await exporterEnMemoire(a.export(passes));
    expect(r.resultat.illisibles, ['media/bilans/m1.enc']);

    await service.preparer(
      ouvrir: ouvrirOctets(r.octets),
      pass: PassSauvegarde.depuisSecret((await passes.lire())!.secret),
      cleBase: b.cle,
      cleMedias: b.cle,
    );
    await basculer();
    expect(existe('media/bilans/m1.enc'), isFalse);
    expect(existe('media/bilans/m2.enc'), isTrue);
    expect(existe('media/avatars/p1.enc'), isTrue);
  });

  test('clé neuve (base locale illisible) : installée juste avant la base',
      () async {
    await preparer();
    var appels = 0;
    var baseDejaEnPlace = true;
    await basculer(cleNeuve: () async {
      appels++;
      baseDejaEnPlace = existe('in_kapsuivi_db.sqlite') == false;
    });
    expect(appels, 1);
    expect(baseDejaEnPlace, isFalse, reason: 'la clé doit précéder la base');
  });

  group('reprise au lancement (machine d\'états, design §7)', () {
    test('aucun marqueur : un reste in_ est supprimé, anomalie bak_ conservée',
        () async {
      await Directory('${b.dossier.path}/in_media').create();
      await Directory('${b.dossier.path}/bak_media').create();
      expect(await service.reprendreAuLancement(), LancementRestauration.aucune);
      expect(existe('in_media'), isFalse);
      expect(existe('bak_media'), isTrue);
    });

    test('préparation interrompue : in_ et .tmp supprimés, résultat échec',
        () async {
      await service.marqueur.ecrire(const Marqueur(etat: EtatMarqueur.preparation));
      await Directory('${b.dossier.path}/in_media').create();
      await File('${b.dossier.path}/in_clair.sqlite.tmp').writeAsBytes([1]);
      await File('${b.dossier.path}/media/avatars/x.enc.tmp').writeAsBytes([1]);

      expect(await service.reprendreAuLancement(), LancementRestauration.aucune);
      expect(existe('in_media'), isFalse);
      expect(existe('in_clair.sqlite.tmp'), isFalse);
      expect(existe('media/avatars/x.enc.tmp'), isFalse);
      expect(await service.marqueur.lire(), isNull);
      expect((await service.marqueur.lireResultat())!.resultat, 'echec');
      expect(await patientsDeB(), ['pB']);
    });

    test('coupure pendant la bascule : retour arrière', () async {
      await preparer();
      // Bascule interrompue après la mise de côté de `media` seulement.
      await service.marqueur.ecrire(const Marqueur(
        etat: EtatMarqueur.bascule,
        existaitAvant: {
          'media': true,
          'body_charts': true,
          'kapsuivi_db.sqlite': true,
          'kapsuivi_db.sqlite-wal': false,
          'kapsuivi_db.sqlite-shm': false,
          'kapsuivi_db.sqlite-journal': false,
        },
      ));
      await Directory('${b.dossier.path}/media')
          .rename('${b.dossier.path}/bak_media');
      await Directory('${b.dossier.path}/in_media')
          .rename('${b.dossier.path}/media');

      expect(await service.reprendreAuLancement(), LancementRestauration.aucune);
      expect(await patientsDeB(), ['pB']);
      expect(existe('media/avatars/pB.enc'), isTrue);
      expect(existe('media/avatars/p1.enc'), isFalse);
      expect(existe('bak_media'), isFalse);
      expect(existe('in_kapsuivi_db.sqlite'), isFalse);
      expect((await service.marqueur.lireResultat())!.resultat, 'echec');
    });

    test('annulation interrompue : reprise jusqu\'au bout', () async {
      await preparer();
      await basculer();
      // Annulation commencée : marqueur écrit, restauré mis de côté en in_media.
      final m = (await service.marqueur.lire())!;
      await service.marqueur
          .ecrire(Marqueur(etat: EtatMarqueur.annulation, existaitAvant: m.existaitAvant));
      await Directory('${b.dossier.path}/media')
          .rename('${b.dossier.path}/in_media');

      expect(await service.reprendreAuLancement(), LancementRestauration.aucune);
      expect(await patientsDeB(), ['pB']);
      expect(existe('media/avatars/pB.enc'), isTrue);
      expect(existe('in_media'), isFalse);
      expect(existe('bak_media'), isFalse);
      expect((await service.marqueur.lireResultat())!.resultat, 'annulee');
    });

    test('résultat acquitté une fois lu', () async {
      await service.marqueur.ecrireResultat('echec', 'x');
      expect((await service.marqueur.lireResultat())!.message, 'x');
      await service.marqueur.acquitterResultat();
      expect(await service.marqueur.lireResultat(), isNull);
    });
  });
}
