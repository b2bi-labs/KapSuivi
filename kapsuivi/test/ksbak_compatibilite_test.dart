// Compatibilité des sauvegardes (spec sauvegarde-restauration, tâche T15) :
// un `.ksbak` de référence par `formatVersion`, avec son pass, doit rester
// restaurable à chaque évolution du code.
//
// Ajouter une version du format : régénérer sa fixture à l'ancien code n'est
// plus possible, donc NE JAMAIS réécrire une fixture existante. Pour une
// nouvelle version, générer la fixture avec le code de cette version :
//   $env:GENERER_FIXTURE = '2'; flutter test test/ksbak_compatibilite_test.dart
// puis ajouter la version à [versionsConnues].
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:kapsuivi/features/sauvegarde/data/format/format_ksbak.dart';
import 'package:kapsuivi/features/sauvegarde/data/pass_sauvegarde.dart';
import 'package:kapsuivi/features/sauvegarde/data/restauration_service.dart';

import 'helpers_sauvegarde.dart';

/// Versions du format pour lesquelles une fixture est commitée.
const versionsConnues = [1];

File fixtureKsbak(int v) => File('test/fixtures/ksbak/v$v.ksbak');
File fixturePass(int v) => File('test/fixtures/ksbak/v$v.pass');

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('une fixture existe pour chaque version du format', () {
    expect(versionsConnues, contains(FormatKsbak.versionFormat),
        reason: 'la version courante doit avoir sa fixture');
    for (var v = 1; v <= FormatKsbak.versionFormat; v++) {
      expect(versionsConnues, contains(v), reason: 'fixture v$v manquante');
      expect(fixtureKsbak(v).existsSync(), isTrue, reason: 'v$v.ksbak');
      expect(fixturePass(v).existsSync(), isTrue, reason: 'v$v.pass');
    }
  });

  final genere = Platform.environment['GENERER_FIXTURE'];
  test('génération de la fixture (GENERER_FIXTURE=<version>)', () async {
    final version = int.parse(genere!);
    expect(version, FormatKsbak.versionFormat,
        reason: 'à générer avec le code de cette version du format');
    expect(fixtureKsbak(version).existsSync(), isFalse,
        reason: 'une fixture existante ne se réécrit jamais');
    final a = Appareil.creer(21);
    try {
      await a.seed(uuidPatient: 'p1');
      final passes = await a.passVerifie();
      final r = await exporterEnMemoire(a.export(passes));
      final pass = PassSauvegarde.depuisSecret((await passes.lire())!.secret);
      await fixtureKsbak(version).parent.create(recursive: true);
      await fixtureKsbak(version).writeAsBytes(r.octets);
      await fixturePass(version).writeAsString(pass.affichage);
    } finally {
      await a.fermer();
      a.supprimer();
    }
  }, skip: genere == null ? 'fixture déjà générée' : false);

  for (final v in versionsConnues) {
    test('la fixture v$v se restaure avec son pass', () async {
      final octets = await fixtureKsbak(v).readAsBytes();
      final pass = PassSauvegarde.decoder(await fixturePass(v).readAsString());
      expect(octets[4], v, reason: 'octet de version de l\'en-tête');

      final b = Appareil.creer(22);
      addTearDown(() async {
        await b.fermer();
        b.supprimer();
      });
      await b.seed(uuidPatient: 'pB');
      final service = RestaurationService(
        racineSupport: b.dossier,
        chiffreur: b.enc,
        schemaVersionCourant: b.db.schemaVersion,
      );

      final meta = await service.examiner(ouvrirOctets(octets), pass);

      await service.preparer(
        ouvrir: ouvrirOctets(octets),
        pass: pass,
        cleBase: b.cle,
        cleMedias: b.cle,
      );
      await service.basculer(fermerBase: () => b.db.close());

      final db = b.rouvrir();
      addTearDown(db.close);
      expect([for (final p in await db.select(db.patients).get()) p.uuid], ['p1']);
      expect((await db.select(db.templates).get()).single.uuid, 'tpl1');
      final verif = await service.verifier(db);
      expect(verif.saine, isTrue);
      expect(verif.compteurs, meta.compteurs);

      b.db = db;
      expect(await b.lireMedia('avatars/p1.enc'), Appareil.avatar);
      expect(await b.lireMedia('bilans/m1.enc'), Appareil.photo1);
      expect(await b.lireMedia('bilans/m2.enc'), Appareil.photo2);
      expect(await File('${b.dossier.path}/body_charts/f1.png').readAsBytes(),
          Appareil.fondImage);
    });

    test('la fixture v$v refuse un mauvais pass', () async {
      final octets = await fixtureKsbak(v).readAsBytes();
      final b = Appareil.creer(23);
      addTearDown(() async {
        await b.fermer();
        b.supprimer();
      });
      final service = RestaurationService(
        racineSupport: b.dossier,
        chiffreur: b.enc,
        schemaVersionCourant: b.db.schemaVersion,
      );
      await expectLater(
        service.examiner(ouvrirOctets(Uint8List.fromList(octets)), PassSauvegarde.generer()),
        throwsA(isA<Exception>()),
      );
    });
  }
}
