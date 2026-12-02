// Migration des fichiers `.enc` vers le format et la clé courants (spec
// sauvegarde-restauration, R16.4 et R16.5, design §14.4) : non destructive,
// idempotente, reprenable, refusée pendant une restauration.
import 'dart:io';
import 'dart:math';
import 'dart:typed_data';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kapsuivi/core/constants/app_constants.dart';
import 'package:kapsuivi/core/security/encryption_service.dart';
import 'package:kapsuivi/core/security/format_enc.dart';
import 'package:kapsuivi/core/security/gestionnaire_cles.dart';
import 'package:kapsuivi/core/utils/media_service.dart';
import 'package:kapsuivi/core/utils/migration_format_media.dart';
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

Uint8List _octets(int n, int graine) {
  final r = Random(graine);
  return Uint8List.fromList(List<int>.generate(n, (_) => r.nextInt(256)));
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late Directory support;
  late EncryptionService enc;
  late Uint8List cle;
  late MigrationFormatMedias migration;

  File fichier(String relatif) => File('${support.path}/media/$relatif');

  Future<void> ecrire(String relatif, Uint8List octets) async {
    final f = fichier(relatif);
    await f.parent.create(recursive: true);
    await f.writeAsBytes(octets);
  }

  setUp(() async {
    support = Directory.systemTemp.createTempSync('kapsuivi_migr_');
    PathProviderPlatform.instance = _FauxChemins(support.path);
    FlutterSecureStorage.setMockInitialValues({});
    enc = EncryptionService();
    cle = Uint8List.fromList(await enc.getOrCreateDbKey(baseExistante: false));
    migration = MigrationFormatMedias(
      racineSupport: support,
      cles: GestionnaireCles(enc),
    );
  });
  tearDown(() => support.deleteSync(recursive: true));

  final a = _octets(500, 1);
  final b = _octets(70000, 2);
  final c = _octets(10, 3);

  test('ancien format migré, contenu identique, lisible par MediaService',
      () async {
    await ecrire('avatars/a.enc', enc.encryptBytes(a, cle)); // version 0
    await ecrire('bilans/b.enc', enc.encryptBytes(b, cle)); // version 0
    await ecrire('bilans/c.enc', FormatEnc.chiffrer(enc, c, cle)); // déjà courant
    // Version 1 (AES-GCM versionné), à passer en version courante.
    await ecrire(
      'bilans/d.enc',
      Uint8List.fromList([1, ...enc.encryptBytes(a, cle, aad: Uint8List.fromList([1]))]),
    );

    final r = await migration.executer();
    expect(r.total, 4);
    expect(r.migres, 3);
    expect(r.dejaAJour, 1);
    expect(r.echecs, isEmpty);
    expect(r.terminee, isTrue);

    for (final (rel, clair) in [
      ('avatars/a.enc', a),
      ('bilans/b.enc', b),
      ('bilans/c.enc', c),
      ('bilans/d.enc', a),
    ]) {
      final brut = await fichier(rel).readAsBytes();
      expect(brut[0], FormatEnc.versionCourante, reason: rel);
      expect(FormatEnc.dechiffrer(enc, brut, [cle]).clair, clair, reason: rel);
    }
    final media = MediaService(enc);
    expect(await media.readDecrypted('avatars/a.enc'), a);
  });

  test('idempotente : une seconde passe ne change plus rien', () async {
    await ecrire('avatars/a.enc', enc.encryptBytes(a, cle));
    await migration.executer();
    final apres = await fichier('avatars/a.enc').readAsBytes();

    final r = await migration.executer();
    expect(r.migres, 0);
    expect(r.dejaAJour, 1);
    expect(await fichier('avatars/a.enc').readAsBytes(), apres);
  });

  test('reprise : un reste .migr d\'une passe interrompue est jeté, l\'original intact',
      () async {
    final original = enc.encryptBytes(a, cle);
    await ecrire('avatars/a.enc', original);
    await ecrire('avatars/a.enc.migr', Uint8List.fromList([1, 2, 3])); // partiel

    final r = await migration.executer();
    expect(r.migres, 1);
    expect(fichier('avatars/a.enc.migr').existsSync(), isFalse);
    expect(FormatEnc.dechiffrer(enc, await fichier('avatars/a.enc').readAsBytes(), [cle]).clair, a);
  });

  test('fichier illisible : signalé, laissé intact, les autres sont migrés',
      () async {
    final corrompu = enc.encryptBytes(a, cle)..[30] ^= 1;
    await ecrire('avatars/mauvais.enc', corrompu);
    await ecrire('avatars/bon.enc', enc.encryptBytes(b, cle));

    final r = await migration.executer();
    expect(r.echecs, ['avatars/mauvais.enc']);
    expect(r.migres, 1);
    expect(r.terminee, isFalse); // une ancienne clé ne doit pas être supprimée
    expect(await fichier('avatars/mauvais.enc').readAsBytes(), corrompu);
  });

  test('clé précédente : fichiers rechiffrés avec la clé courante', () async {
    final ancienne = _octets(32, 9);
    final cles = GestionnaireCles(enc, anciennesClesMedias: () async => [ancienne]);
    await ecrire('avatars/vieux.enc', FormatEnc.chiffrer(enc, a, ancienne)); // v1, ancienne clé
    await ecrire('avatars/vieux0.enc', enc.encryptBytes(b, ancienne)); // v0, ancienne clé
    await ecrire('avatars/neuf.enc', FormatEnc.chiffrer(enc, c, cle));

    final m = MigrationFormatMedias(racineSupport: support, cles: cles);
    final r = await m.executer();
    expect(r.migres, 2);
    expect(r.dejaAJour, 1);
    expect(r.terminee, isTrue);

    // Désormais lisibles avec la seule clé courante.
    for (final (rel, clair) in [('avatars/vieux.enc', a), ('avatars/vieux0.enc', b)]) {
      final res = FormatEnc.dechiffrer(enc, await fichier(rel).readAsBytes(), [cle]);
      expect(res.clair, clair);
      expect(res.version, FormatEnc.versionCourante);
    }
  });

  test('refusée pendant une restauration en attente (marqueur ou bak_*)',
      () async {
    final original = enc.encryptBytes(a, cle);
    await ecrire('avatars/a.enc', original);

    // Marqueur de restauration.
    final marqueur = File('${support.path}/${AppConstants.restaurationMarqueur}');
    await marqueur.writeAsString('{"etat":"reussie"}');
    var r = await migration.executer();
    expect(r.ignoreRestauration, isTrue);
    expect(r.terminee, isFalse);
    expect(await fichier('avatars/a.enc').readAsBytes(), original);
    marqueur.deleteSync();

    // Dossier mis de côté par la bascule.
    Directory('${support.path}/${AppConstants.prefixeBak}media').createSync();
    r = await migration.executer();
    expect(r.ignoreRestauration, isTrue);
    expect(await fichier('avatars/a.enc').readAsBytes(), original);
  });

  test('aucun dossier media : rien à faire', () async {
    final r = await migration.executer();
    expect(r.total, 0);
    expect(r.terminee, isTrue);
  });

  test('un nouvel enregistrement produit directement le format courant',
      () async {
    final media = MediaService(enc);
    final chemin = await media.saveEncrypted(a, 'avatars/direct');
    final brut = await fichier(chemin).readAsBytes();
    expect(brut[0], FormatEnc.versionCourante);
    expect(File('${fichier(chemin).path}.tmp').existsSync(), isFalse);
    expect(await media.readDecrypted(chemin), a);
  });
}
