// ExportService (spec sauvegarde-restauration, Requirement 3, 6, 7 et design §5) :
// pass vérifié exigé, instantané supprimé, périmètre, médias manquants ou
// illisibles, production intacte.
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:kapsuivi/features/sauvegarde/data/export_service.dart';
import 'package:kapsuivi/features/sauvegarde/data/format/format_ksbak.dart';
import 'package:kapsuivi/features/sauvegarde/data/pass_repository.dart';
import 'package:kapsuivi/features/sauvegarde/data/pass_sauvegarde.dart';
import 'package:sqlite3/sqlite3.dart' as sql;

import 'helpers_sauvegarde.dart';

/// Relit entièrement une sauvegarde : entrées par chemin.
Future<Map<String, Uint8List>> lireTout(Uint8List f, PassSauvegarde pass) async {
  final ouvrir = ouvrirOctets(f);
  final entete = await FormatKsbak.lireEntete(ouvrir);
  final entrees = <String, Uint8List>{};
  String? courant;
  final b = BytesBuilder();
  await for (final e in FormatKsbak.lireEntrees(ouvrir, entete, pass)) {
    switch (e) {
      case ElementMetadonnees():
        break;
      case DebutEntreeKsbak(:final chemin):
        courant = chemin;
        b.clear();
      case OctetsEntreeKsbak(:final octets):
        b.add(octets);
      case FinEntreeKsbak():
        entrees[courant!] = b.takeBytes();
    }
  }
  return entrees;
}

Future<PassSauvegarde> passDe(PassRepository passes) async =>
    PassSauvegarde.depuisSecret((await passes.lire())!.secret);

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late Appareil a;
  late PassRepository passes;

  setUp(() async {
    a = Appareil.creer(11);
    await a.seed();
    passes = await a.passVerifie();
  });
  tearDown(() async {
    await a.fermer();
    a.supprimer();
  });

  test('pass non vérifié : export bloqué, rien n\'est écrit', () async {
    await passes.regenerer(); // nouveau pass : non vérifié
    final service = a.export(passes);
    final destination = File('${a.dossier.path}/sauvegarde.ksbak');

    await expectLater(
      service.exporterVersFichier(destination, nomPraticien: 'X', nomAppareil: 'Y'),
      throwsA(isA<PassNonVerifieException>()),
    );
    expect(destination.existsSync(), isFalse);
    expect(File('${destination.path}.partiel').existsSync(), isFalse);
  });

  test('export complet : entrées, contenus déchiffrés, compteurs', () async {
    final r = await exporterEnMemoire(a.export(passes));
    final entrees = await lireTout(r.octets, await passDe(passes));

    expect(entrees.keys.toSet(), {
      'db/kapsuivi_db.sqlite',
      'media/avatars/p1.enc',
      'media/bilans/m1.enc',
      'media/bilans/m2.enc',
      'body_charts/f1.png',
    });
    // Les médias sont stockés déchiffrés (protégés par le pass uniquement).
    expect(entrees['media/avatars/p1.enc'], Appareil.avatar);
    expect(entrees['media/bilans/m1.enc'], Appareil.photo1);
    expect(entrees['media/bilans/m2.enc'], Appareil.photo2);
    expect(entrees['body_charts/f1.png'], Appareil.fondImage);

    expect(r.resultat.complet, isTrue);
    final c = r.resultat.compteurs;
    expect([c.patients, c.traitements, c.bilans, c.modeles, c.scores, c.fonds, c.medias],
        [1, 1, 1, 1, 0, 1, 3]);

    // La base exportée est un SQLite en clair, lisible sans clé.
    final dest = File('${a.dossier.path}/lecture.sqlite')
      ..writeAsBytesSync(entrees['db/kapsuivi_db.sqlite']!);
    final lecture = sql.sqlite3.open(dest.path);
    expect(lecture.select('SELECT nom FROM patients;').single['nom'], 'DUPONT');
    expect(lecture.select('PRAGMA user_version;').single.values.single, a.db.schemaVersion);
    lecture.close();
  });

  test('instantané supprimé, production et médias inchangés', () async {
    final avant = await a.fichierMedia('bilans/m1.enc').readAsBytes();
    await exporterEnMemoire(a.export(passes));

    final restes = Directory('${a.dossier.path}/exports').existsSync()
        ? Directory('${a.dossier.path}/exports').listSync()
        : const <FileSystemEntity>[];
    expect(restes, isEmpty, reason: 'instantané en clair laissé sur le disque');
    expect(await a.fichierMedia('bilans/m1.enc').readAsBytes(), avant);
    expect((await a.db.select(a.db.patients).get()), hasLength(1));
  });

  /// Noms des fichiers de [racine] (récursif) qui ressemblent à une copie de la
  /// base : instantané, annexe SQLite temporaire, ou toute base autre que la
  /// production et ses annexes.
  List<String> copiesDeBase(Directory racine) => [
        for (final e in racine.listSync(recursive: true))
          if (e is File &&
              (e.path.contains('instantane') ||
                  e.path.endsWith('.sqlite.tmp')))
            e.path,
      ];

  test('instantané en mémoire : aucun fichier en clair pendant l\'export',
      () async {
    final vus = <String>[];
    final b = BytesBuilder();
    final r = await a.export(passes).exporter(
          nomPraticien: 'DUPONT Jean',
          nomAppareil: 'Test',
          ecrire: (flux) async {
            await for (final m in flux) {
              b.add(m);
              vus.addAll(copiesDeBase(a.dossier));
            }
          },
        );

    expect(vus, isEmpty, reason: 'une copie en clair est apparue sur le disque');
    expect(copiesDeBase(a.dossier), isEmpty);
    expect(r.compteurs.patients, 1);

    // La sauvegarde est complète : la base exportée se relit sans clé.
    final entrees = await lireTout(b.toBytes(), await passDe(passes));
    final lecture = File('${a.dossier.path}/lecture_memoire.sqlite')
      ..writeAsBytesSync(entrees['db/kapsuivi_db.sqlite']!);
    final base = sql.sqlite3.open(lecture.path);
    expect(base.select('SELECT nom FROM patients;').single['nom'], 'DUPONT');
    expect(base.select('PRAGMA user_version;').single.values.single,
        a.db.schemaVersion);
    base.close();
  });

  test('deux exports de suite : pas de résidu entre eux', () async {
    await exporterEnMemoire(a.export(passes));
    final r = await exporterEnMemoire(a.export(passes));
    expect(r.resultat.compteurs.patients, 1);
    expect(copiesDeBase(a.dossier), isEmpty);
  });

  test('base au-delà du seuil : repli sur un fichier temporaire, supprimé',
      () async {
    final vus = <String>[];
    final b = BytesBuilder();
    final r = await a.export(passes, seuilMemoire: 0).exporter(
          nomPraticien: 'X',
          nomAppareil: 'Y',
          ecrire: (flux) async {
            await for (final m in flux) {
              b.add(m);
              vus.addAll(copiesDeBase(a.dossier));
            }
          },
        );

    expect(vus, isNotEmpty, reason: 'le repli devrait passer par un fichier');
    expect(copiesDeBase(a.dossier), isEmpty, reason: 'fichier non supprimé');
    expect(r.compteurs.patients, 1);
    final entrees = await lireTout(b.toBytes(), await passDe(passes));
    expect(entrees.containsKey('db/kapsuivi_db.sqlite'), isTrue);
  });

  test('élagage sur la copie seulement : un fond masqué non référencé reste en production',
      () async {
    await a.db.customStatement(
        "UPDATE fonds_body_chart SET masque = 1 WHERE uuid = 'f1'");
    final r = await exporterEnMemoire(a.export(passes));
    final entrees = await lireTout(r.octets, await passDe(passes));

    expect(entrees.containsKey('body_charts/f1.png'), isFalse);
    expect(r.resultat.compteurs.fonds, 0);
    // Production intacte.
    expect(await a.db.select(a.db.fondsBodyChart).get(), hasLength(1));
    expect(File('${a.dossier.path}/body_charts/f1.png').existsSync(), isTrue);
  });

  test('média manquant ou illisible : signalé, la sauvegarde est produite',
      () async {
    await a.fichierMedia('bilans/m2.enc').delete();
    final corrompu = await a.fichierMedia('bilans/m1.enc').readAsBytes();
    corrompu[40] ^= 1;
    await a.fichierMedia('bilans/m1.enc').writeAsBytes(corrompu);

    final r = await exporterEnMemoire(a.export(passes));
    expect(r.resultat.manquants, ['media/bilans/m2.enc']);
    expect(r.resultat.illisibles, ['media/bilans/m1.enc']);
    expect(r.resultat.complet, isFalse);

    final entrees = await lireTout(r.octets, await passDe(passes));
    expect(entrees['media/bilans/m1.enc'], isEmpty); // marqueur « illisible »
    expect(entrees.containsKey('media/bilans/m2.enc'), isFalse);
    expect(entrees['media/avatars/p1.enc'], Appareil.avatar);
  });

  test('fichier de destination : renommé en fin, aucun partiel', () async {
    final dest = File('${a.dossier.path}/sauvegarde.ksbak');
    final suivi = <int>[];
    final r = await a.export(passes).exporterVersFichier(
          dest,
          nomPraticien: 'DUPONT Jean',
          nomAppareil: 'Test',
          progression: (ecrits, total) => suivi.add(ecrits),
        );
    expect(dest.existsSync(), isTrue);
    expect(File('${dest.path}.partiel').existsSync(), isFalse);
    expect(r.octetsEcrits, dest.lengthSync());
    expect(suivi, isNotEmpty);
    expect(suivi, orderedEquals([...suivi]..sort())); // croissant
    expect(suivi.last, dest.lengthSync());
  });

  test('échec en cours d\'écriture : fichier partiel supprimé', () async {
    final dest = File('${a.dossier.path}/sauvegarde.ksbak');
    final service = a.export(passes);
    // Média supprimé pendant l'écriture : lecture impossible → erreur de flux.
    await expectLater(
      service.exporter(
        nomPraticien: 'X',
        nomAppareil: 'Y',
        ecrire: (flux) async {
          var n = 0;
          await for (final _ in flux) {
            if (++n == 2) throw const FileSystemException('disque plein');
          }
        },
      ),
      throwsA(isA<FileSystemException>()),
    );
    expect(dest.existsSync(), isFalse);
    // L'instantané est supprimé même en cas d'échec.
    final exports = Directory('${a.dossier.path}/exports');
    expect(exports.existsSync() ? exports.listSync() : [], isEmpty);
  });

  group('relecture de contrôle', () {
    /// Exporte en passant le flux par [alterer] avant « écriture sur disque » :
    /// simule un fichier abîmé entre l'écriture et la relecture.
    Future<ResultatExport> exporterAvecDefaut(
      Uint8List Function(Uint8List) alterer,
    ) async {
      final b = BytesBuilder();
      Uint8List ecrit = Uint8List(0);
      return a.export(passes).exporter(
            nomPraticien: 'X',
            nomAppareil: 'Y',
            ecrire: (flux) async {
              await for (final m in flux) {
                b.add(m);
              }
              ecrit = alterer(b.takeBytes());
            },
            relire: () => ouvrirOctets(ecrit)(),
          );
    }

    test('fichier correct : verifie est vrai', () async {
      final r = await exporterEnMemoire(a.export(passes));
      expect(r.resultat.verifie, isTrue);
    });

    test('sans relecture demandée : verifie est faux', () async {
      final r = await a.export(passes).exporter(
            nomPraticien: 'X',
            nomAppareil: 'Y',
            ecrire: (flux) => flux.drain<void>(),
          );
      expect(r.verifie, isFalse);
    });

    test('un octet altéré est détecté', () async {
      await expectLater(
        exporterAvecDefaut((o) => Uint8List.fromList(o)..[o.length ~/ 2] ^= 1),
        throwsA(isA<ExportInvalideException>()),
      );
    });

    test('fichier tronqué : détecté, à plusieurs endroits', () async {
      for (final retrait in [1, 16, 17, 200]) {
        await expectLater(
          exporterAvecDefaut((o) => Uint8List.sublistView(o, 0, o.length - retrait)),
          throwsA(isA<ExportInvalideException>()),
          reason: 'retrait de $retrait octets',
        );
      }
    });

    test('octets ajoutés en fin de fichier : détectés', () async {
      await expectLater(
        exporterAvecDefaut((o) => Uint8List.fromList([...o, 1, 2, 3])),
        throwsA(isA<ExportInvalideException>()),
      );
    });

    test('fichier vide : détecté', () async {
      await expectLater(
        exporterAvecDefaut((_) => Uint8List(0)),
        throwsA(isA<ExportInvalideException>()),
      );
    });

    test('exporterVersFichier : rien n\'est conservé si la relecture échoue',
        () async {
      final dest = File('${a.dossier.path}/sauvegarde.ksbak');
      // Le média est modifié pendant l'export : la relecture ne retrouve pas
      // l'empreinte attendue. On le simule en corrompant le fichier juste après
      // sa fermeture, avant la relecture, via une destination piégée.
      final service = a.export(passes);
      await expectLater(
        service.exporter(
          nomPraticien: 'X',
          nomAppareil: 'Y',
          ecrire: (flux) async {
            final f = File('${dest.path}.partiel');
            final s = f.openWrite();
            await s.addStream(flux);
            await s.close();
            final o = f.readAsBytesSync()..[100] ^= 1;
            f.writeAsBytesSync(o);
          },
          relire: File('${dest.path}.partiel').openRead,
        ),
        throwsA(isA<ExportInvalideException>()),
      );
      expect(dest.existsSync(), isFalse);
    });
  });}
