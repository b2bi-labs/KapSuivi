// Chemins de médias relatifs (spec sauvegarde-restauration, R15.2 et R15.3) :
// conversion des chemins absolus des anciennes bases, idempotence, et
// résolution par `MediaService` (relatif ou absolu).
import 'dart:io';
import 'dart:typed_data';

import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kapsuivi/core/database/app_database.dart';
import 'package:kapsuivi/core/security/encryption_service.dart';
import 'package:kapsuivi/core/utils/media_service.dart';
import 'package:kapsuivi/core/utils/migration_chemins_medias.dart';
// ignore: depend_on_referenced_packages
import 'package:path_provider_platform_interface/path_provider_platform_interface.dart';
// ignore: depend_on_referenced_packages
import 'package:plugin_platform_interface/plugin_platform_interface.dart';

class _FauxChemins extends PathProviderPlatform with MockPlatformInterfaceMixin {
  _FauxChemins(this.dossier);
  final String dossier;

  @override
  Future<String?> getApplicationSupportPath() async => dossier;

  @override
  Future<String?> getTemporaryPath() async => dossier;
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('versRelatif', () {
    String? v(String c, RacineMedia r, {String? support}) =>
        MigrationCheminsMedias.versRelatif(c, r, racineSupport: support);

    test('Android : racine d\'application connue', () {
      const support = '/data/user/0/fr.kapsuivi.app/files';
      expect(v('$support/media/avatars/u1.enc', RacineMedia.chiffre, support: support),
          'avatars/u1.enc');
      expect(v('$support/body_charts/f1.png', RacineMedia.clair, support: support),
          'body_charts/f1.png');
    });

    test('Windows : séparateurs inversés et lettre de lecteur', () {
      const support = r'C:\Users\kine\AppData\Roaming\fr.kapsuivi\KapSuivi';
      expect(
        v(r'C:\Users\kine\AppData\Roaming\fr.kapsuivi\KapSuivi\media\signatures\praticien.enc',
            RacineMedia.chiffre, support: support),
        'signatures/praticien.enc',
      );
      expect(
        v(r'C:\Users\kine\AppData\Roaming\fr.kapsuivi\KapSuivi\body_charts\f.jpg',
            RacineMedia.clair, support: support),
        'body_charts/f.jpg',
      );
    });

    test('racine différente de l\'actuelle : repérage par dossier connu', () {
      expect(
        v(r'D:\Ancien profil\KapSuivi\media\avatars\u2.enc', RacineMedia.chiffre,
            support: '/autre/racine'),
        'avatars/u2.enc',
      );
      expect(
        v('/ancien/chemin/body_charts/f2.png', RacineMedia.clair),
        'body_charts/f2.png',
      );
      expect(v('/x/y/avatars/u3.enc', RacineMedia.chiffre), 'avatars/u3.enc');
    });

    test('déjà relatif ou racine introuvable : rien à faire', () {
      expect(v('avatars/u1.enc', RacineMedia.chiffre), isNull);
      expect(v('body_charts/f.png', RacineMedia.clair), isNull);
      expect(v('/chemin/sans/dossier/connu.enc', RacineMedia.chiffre), isNull);
    });
  });

  group('migration en base', () {
    late AppDatabase db;
    final ancien = DateTime(2024, 1, 2);

    setUp(() async {
      db = AppDatabase(NativeDatabase.memory());
      await db.customStatement(
        "INSERT INTO patients (uuid, nom, prenom, date_naissance, avatar_path, "
        "date_creation, date_mise_a_jour) VALUES "
        "('p1', 'A', 'B', 0, '/data/x/files/media/avatars/p1.enc', 0, 0), "
        "('p2', 'C', 'D', 0, NULL, 0, 0), "
        "('p3', 'E', 'F', 0, 'avatars/p3.enc', 0, 0)",
      );
      await db.into(db.praticiens).insert(PraticiensCompanion.insert(
            uuid: 'pr',
            nomPrenom: 'DUPONT Jean',
            profession: 'Kiné',
            signaturePath: const Value('/data/x/files/media/signatures/praticien.enc'),
            dateCreation: ancien,
            dateMiseAJour: ancien,
          ));
      for (final (uuid, origine, chemin) in [
        ('f1', 'importe', '/data/x/files/body_charts/f1.png'),
        ('f2', 'predefini', 'assets/body_charts/dos.png'),
      ]) {
        await db.into(db.fondsBodyChart).insert(FondsBodyChartCompanion.insert(
              uuid: uuid,
              nom: uuid,
              origine: origine,
              imagePath: chemin,
              dateCreation: ancien,
              dateMiseAJour: ancien,
            ));
      }
    });
    tearDown(() => db.close());

    test('convertit avatar, signature et fonds importés ; le reste est intact',
        () async {
      final n = await MigrationCheminsMedias(db)
          .executer(racineSupport: '/data/x/files');
      expect(n, 3);

      final patients = await db.select(db.patients).get();
      expect(patients.firstWhere((p) => p.uuid == 'p1').avatarPath, 'avatars/p1.enc');
      expect(patients.firstWhere((p) => p.uuid == 'p2').avatarPath, isNull);
      expect(patients.firstWhere((p) => p.uuid == 'p3').avatarPath, 'avatars/p3.enc');

      final praticien = await db.select(db.praticiens).getSingle();
      expect(praticien.signaturePath, 'signatures/praticien.enc');
      expect(praticien.dateMiseAJour, ancien); // normalisation technique

      final fonds = await db.select(db.fondsBodyChart).get();
      expect(fonds.firstWhere((f) => f.uuid == 'f1').imagePath, 'body_charts/f1.png');
      expect(fonds.firstWhere((f) => f.uuid == 'f2').imagePath,
          'assets/body_charts/dos.png'); // prédéfini : asset, non touché
    });

    test('idempotente : une seconde exécution ne change rien', () async {
      final m = MigrationCheminsMedias(db);
      await m.executer(racineSupport: '/data/x/files');
      expect(await m.executer(racineSupport: '/data/x/files'), 0);
    });
  });

  group('MediaService : chemins relatifs', () {
    late Directory dossier;
    late MediaService media;

    setUp(() async {
      dossier = Directory.systemTemp.createTempSync('kapsuivi_chemins_');
      PathProviderPlatform.instance = _FauxChemins(dossier.path);
      FlutterSecureStorage.setMockInitialValues({});
      final enc = EncryptionService();
      await enc.getOrCreateDbKey(baseExistante: false);
      media = MediaService(enc);
    });
    tearDown(() => dossier.deleteSync(recursive: true));

    test('média chiffré : chemin relatif stocké, lisible en relatif et en absolu',
        () async {
      final octets = Uint8List.fromList([1, 2, 3, 4]);
      final chemin = await media.saveEncrypted(octets, 'avatars/u1');
      expect(chemin, 'avatars/u1.enc');
      expect(File('${dossier.path}/media/avatars/u1.enc').existsSync(), isTrue);

      expect(await media.readDecrypted(chemin), octets);
      // Ancien chemin absolu : toujours lisible (base non encore migrée).
      expect(await media.readDecrypted('${dossier.path}/media/avatars/u1.enc'), octets);

      await media.deleteMedia(chemin);
      expect(File('${dossier.path}/media/avatars/u1.enc').existsSync(), isFalse);
      expect(await media.readDecrypted(chemin), isNull);
    });

    test('séparateur Windows normalisé en /', () async {
      final chemin = await media.saveEncrypted(Uint8List.fromList([9]), r'avatars\u9');
      expect(chemin, 'avatars/u9.enc');
    });

    test('fichier non chiffré : chemin relatif à Application Support', () async {
      final octets = Uint8List.fromList([5, 6]);
      final chemin = await media.saveUnencryptedBytes(
        octets,
        subDir: 'body_charts',
        fileBaseName: 'f1',
        ext: '.png',
      );
      expect(chemin, 'body_charts/f1.png');
      expect(File('${dossier.path}/body_charts/f1.png').existsSync(), isTrue);
      expect(await media.readUnencrypted(chemin), octets);

      await media.deleteUnencrypted(chemin);
      expect(await media.readUnencrypted(chemin), isNull);
    });
  });
}
