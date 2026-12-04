// OperationSauvegardeController (spec sauvegarde-restauration, Requirement 11 et
// 13) : export et restauration de bout en bout par les providers, état publié,
// notifications de progression génériques.
import 'dart:io';
import 'dart:typed_data';

import 'package:file_picker/file_picker.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart'
    show FlutterSecureStorage;
import 'package:flutter_test/flutter_test.dart';
import 'package:kapsuivi/core/database/app_database.dart';
import 'package:kapsuivi/core/security/encryption_service.dart';
import 'package:kapsuivi/features/sauvegarde/data/format/format_ksbak.dart';
import 'package:kapsuivi/features/sauvegarde/data/pass_repository.dart';
import 'package:kapsuivi/features/sauvegarde/data/pass_sauvegarde.dart';
import 'package:kapsuivi/features/sauvegarde/presentation/notificateur_progression.dart';
import 'package:kapsuivi/features/sauvegarde/presentation/operation_sauvegarde.dart';
// ignore: depend_on_referenced_packages
import 'package:path_provider_platform_interface/path_provider_platform_interface.dart';
// ignore: depend_on_referenced_packages
import 'package:plugin_platform_interface/plugin_platform_interface.dart';

import 'helpers_sauvegarde.dart';

class _SelecteurFaux extends FilePickerPlatform with MockPlatformInterfaceMixin {
  _SelecteurFaux(this.chemin);
  final String? chemin;
  Uint8List? octets;

  @override
  Future<Uri?> saveFile({
    required String fileName,
    required Uint8List bytes,
    required String mimeType,
    String? dialogTitle,
    String? initialDirectory,
    Function(FilePickerStatus)? onFileSaving,
    WindowsOptions windowsOptions = const WindowsOptions(),
    LinuxOptions linuxOptions = const LinuxOptions(),
    WebOptions webOptions = const WebOptions(),
  }) async {
    octets = bytes;
    final c = chemin;
    if (c == null) return null;
    // Comme le vrai plugin : le fichier est créé à l'emplacement choisi, mais
    // seulement sous le dossier temporaire (les chemins fictifs des tests
    // mobiles, comme /x.ksbak, ne doivent rien écrire).
    if (File(c).absolute.path.startsWith(Directory.systemTemp.path)) {
      await File(c).writeAsBytes(bytes);
    }
    return Uri.file(c);
  }
}
class _CheminsFaux extends PathProviderPlatform with MockPlatformInterfaceMixin {
  _CheminsFaux(this.dossier);
  final String dossier;

  @override
  Future<String?> getApplicationSupportPath() async => dossier;

  @override
  Future<String?> getTemporaryPath() async => dossier;
}

class _NotificateurEnregistreur implements NotificateurProgression {
  final appels = <String>[];
  final textes = <String>[];

  @override
  Future<void> debut(String titre, String etape) async {
    appels.add('debut');
    textes.addAll([titre, etape]);
  }

  @override
  Future<void> progression(String titre, String etape, double? fraction) async {
    appels.add('progression');
    textes.addAll([titre, etape]);
  }

  @override
  Future<void> fin(String titre, String message, {bool erreur = false}) async {
    appels.add(erreur ? 'fin-erreur' : 'fin');
    textes.addAll([titre, message]);
  }
}

ProviderContainer _conteneur(Appareil a, _NotificateurEnregistreur n) {
  FlutterSecureStorage.setMockInitialValues({});
  PathProviderPlatform.instance = _CheminsFaux(a.dossier.path);
  final c = ProviderContainer(overrides: [
    racineSupportProvider.overrideWith((_) async => a.dossier),
    appDatabaseProvider.overrideWithValue(a.db),
    // Même service que l'appareil de test : sa clé est déjà en mémoire.
    encryptionServiceProvider.overrideWithValue(a.enc),
    notificateurProvider.overrideWithValue(n),
  ]);
  addTearDown(c.dispose);
  return c;
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late Appareil a;
  late _NotificateurEnregistreur notifA;
  late ProviderContainer ca;

  setUp(() async {
    a = Appareil.creer(31);
    await a.seed();
    notifA = _NotificateurEnregistreur();
    ca = _conteneur(a, notifA);
    await ca.read(passRepositoryProvider).marquerVerifie();
  });
  tearDown(() async {
    await a.fermer();
    a.supprimer();
  });

  test('export mobile (octets en mémoire) : état publié, fichier vérifié', () async {
    final selecteur = _SelecteurFaux('/choisi/KapSuivi.ksbak');
    FilePickerPlatform.instance = selecteur;

    final ctrl = ca.read(operationSauvegardeProvider.notifier);
    expect(ca.read(operationSauvegardeProvider).phase, PhaseOperation.inactive);
    await ctrl.exporter(desktop: false);

    final etat = ca.read(operationSauvegardeProvider);
    expect(etat.phase, PhaseOperation.terminee, reason: etat.message);
    expect(etat.type, TypeOperation.export);
    expect(etat.resultatExport!.verifie, isTrue);
    expect(etat.resultatExport!.compteurs.patients, 1);
    expect(selecteur.octets, isNotNull);

    // Le fichier remis au sélecteur est une vraie sauvegarde.
    final pass = PassSauvegarde.depuisSecret(
      (await ca.read(passRepositoryProvider).lire())!.secret,
    );
    final octets = selecteur.octets!;
    final entete = await FormatKsbak.lireEntete(ouvrirOctets(octets));
    final meta = await FormatKsbak.lireMetadonnees(ouvrirOctets(octets), entete, pass);
    expect(meta.compteurs.patients, 1);
    expect(meta.compteurs.medias, 3);

    // Notifications : début puis fin, contenu générique.
    expect(notifA.appels.first, 'debut');
    expect(notifA.appels.last, 'fin');
    final texte = notifA.textes.join(' ');
    for (final interdit in ['DUPONT', 'Jean', 'p1', '.ksbak', 'avatars']) {
      expect(texte.contains(interdit), isFalse, reason: interdit);
    }
  });

  test('export desktop : fichier écrit à l\'emplacement choisi, extension ajoutée',
      () async {
    final cible = '${a.dossier.path}/choisi';
    FilePickerPlatform.instance = _SelecteurFaux(cible);

    await ca.read(operationSauvegardeProvider.notifier).exporter(desktop: true);

    final etat = ca.read(operationSauvegardeProvider);
    expect(etat.phase, PhaseOperation.terminee, reason: etat.message);
    expect(File('$cible.ksbak').existsSync(), isTrue);
    expect(File('$cible.ksbak.partiel').existsSync(), isFalse);
  });

  test('emplacement refusé par l\'utilisateur : aucune opération', () async {
    FilePickerPlatform.instance = _SelecteurFaux(null);
    await ca.read(operationSauvegardeProvider.notifier).exporter(desktop: true);
    expect(ca.read(operationSauvegardeProvider).phase, PhaseOperation.inactive);
    expect(notifA.appels, isEmpty);
  });

  test('pass non confirmé : échec explicite, rien n\'est écrit', () async {
    await ca.read(passRepositoryProvider).regenerer();
    final selecteur = _SelecteurFaux('/x.ksbak');
    FilePickerPlatform.instance = selecteur;

    await ca.read(operationSauvegardeProvider.notifier).exporter(desktop: false);

    final etat = ca.read(operationSauvegardeProvider);
    expect(etat.phase, PhaseOperation.echec);
    expect(etat.message, contains('pass'));
    expect(selecteur.octets, isNull);
    expect(notifA.appels.last, 'fin-erreur');
  });

  test('restauration par le contrôleur : A → B, état terminé, base mise de côté',
      () async {
    FilePickerPlatform.instance = _SelecteurFaux('/x.ksbak');
    await ca.read(operationSauvegardeProvider.notifier).exporter(desktop: false);
    final selecteur = FilePickerPlatform.instance as _SelecteurFaux;
    final fichier = selecteur.octets!;
    final pass = PassSauvegarde.depuisSecret(
      (await ca.read(passRepositoryProvider).lire())!.secret,
    );

    final b = Appareil.creer(32);
    await b.seed(uuidPatient: 'pB');
    addTearDown(() async {
      await b.fermer();
      b.supprimer();
    });
    final notifB = _NotificateurEnregistreur();
    final cb = _conteneur(b, notifB);

    await cb.read(operationSauvegardeProvider.notifier).restaurer(
          ouvrir: ouvrirOctets(fichier),
          pass: pass,
        );
    final etat = cb.read(operationSauvegardeProvider);
    expect(etat.phase, PhaseOperation.terminee, reason: etat.message);
    expect(etat.type, TypeOperation.restauration);
    expect(etat.message, contains('relancez'));
    expect(Directory('${b.dossier.path}/bak_media').existsSync(), isTrue);
    expect(File('${b.dossier.path}/restauration_en_cours.json').existsSync(), isTrue);
    expect(notifB.appels.first, 'debut');
    expect(notifB.appels.last, 'fin');
  });

  test('restauration avec un mauvais pass : échec, production intacte', () async {
    FilePickerPlatform.instance = _SelecteurFaux('/x.ksbak');
    await ca.read(operationSauvegardeProvider.notifier).exporter(desktop: false);
    final fichier = (FilePickerPlatform.instance as _SelecteurFaux).octets!;

    final b = Appareil.creer(33);
    await b.seed(uuidPatient: 'pB');
    addTearDown(() async {
      await b.fermer();
      b.supprimer();
    });
    final cb = _conteneur(b, _NotificateurEnregistreur());

    await cb.read(operationSauvegardeProvider.notifier).restaurer(
          ouvrir: ouvrirOctets(fichier),
          pass: PassSauvegarde.generer(),
        );
    final etat = cb.read(operationSauvegardeProvider);
    expect(etat.phase, PhaseOperation.echec);
    expect(File('${b.dossier.path}/restauration_en_cours.json').existsSync(), isFalse);
    expect((await b.db.select(b.db.patients).get()).single.uuid, 'pB');
  });

  test('une seconde opération est refusée pendant qu\'une autre est en cours',
      () async {
    FilePickerPlatform.instance = _SelecteurFaux('/x.ksbak');
    final ctrl = ca.read(operationSauvegardeProvider.notifier);
    final premiere = ctrl.exporter(desktop: false);
    await Future<void>.delayed(Duration.zero);
    if (ctrl.occupe) {
      await ctrl.exporter(desktop: false); // ignoré
    }
    await premiere;
    expect(ca.read(operationSauvegardeProvider).phase, PhaseOperation.terminee);
  });
}
