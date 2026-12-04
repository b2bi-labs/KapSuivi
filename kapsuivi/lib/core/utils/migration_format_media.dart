import 'dart:io';
import 'dart:isolate';
import 'dart:typed_data';

import 'package:path/path.dart' as p;

import '../constants/app_constants.dart';
import '../security/encryption_service.dart';
import '../security/format_enc.dart';
import '../security/gestionnaire_cles.dart';

/// Bilan d'une passe de migration des fichiers `.enc`.
class RapportMigrationMedias {
  const RapportMigrationMedias({
    this.total = 0,
    this.migres = 0,
    this.dejaAJour = 0,
    this.modifiesPendantMigration = 0,
    this.echecs = const [],
    this.ignoreRestauration = false,
  });

  /// Fichiers `.enc` examinés.
  final int total;

  /// Fichiers réécrits au format et à la clé courants.
  final int migres;

  /// Fichiers déjà au format et à la clé courants.
  final int dejaAJour;

  /// Fichiers modifiés par l'application pendant la passe : laissés tels
  /// quels, repris à la passe suivante.
  final int modifiesPendantMigration;

  /// Chemins (relatifs à `media/`) illisibles ou dont la réécriture a échoué.
  /// Ils restent intacts.
  final List<String> echecs;

  /// La passe n'a pas eu lieu : une restauration est en cours ou à confirmer.
  final bool ignoreRestauration;

  /// Vrai quand tous les fichiers sont au format et à la clé courants : seul
  /// moment où une ancienne clé pourrait être supprimée (migration de clés
  /// abandonnée, voir `.kiro/specs/securite-cles/tasks.md`).
  bool get terminee =>
      !ignoreRestauration && echecs.isEmpty && modifiesPendantMigration == 0;
}

/// Réécrit les fichiers `.enc` d'un ancien format (versions 0 et 1, AES-GCM) ou
/// chiffrés avec une clé précédente vers le format et la clé **courants**
/// (version 2, ChaCha20-Poly1305). Spec `sauvegarde-restauration`, Requirement
/// 16.4 et 16.5, design §14.4.
///
/// - **Non destructive** : le nouveau fichier est écrit à côté (`.migr`), relu et
///   comparé au clair d'origine, puis renommé par-dessus l'ancien. L'ancien n'est
///   jamais supprimé avant cette vérification.
/// - **Reprenable et idempotente** : l'état se déduit des fichiers eux-mêmes
///   (version + clé qui les déchiffre), sans fichier d'état. Interrompue, la
///   passe reprend au lancement suivant ; un fichier déjà migré est ignoré.
/// - **Refusée pendant une restauration** : si le marqueur de restauration ou un
///   dossier `bak_*` existe, rien n'est touché (R16.4).
/// - **Hors du fil de l'interface** : le travail se fait dans un isolate (le
///   déchiffrement AES-GCM de `pointycastle` est lent : environ 0,8 Mo/s mesuré
///   en JIT, soit près d'une demi-seconde par photo de 300 Kio).
class MigrationFormatMedias {
  MigrationFormatMedias({
    required this.racineSupport,
    required this.cles,
  });

  /// Dossier Application Support (contient `media/`).
  final Directory racineSupport;

  final GestionnaireCles cles;

  static bool _enCours = false;

  /// Vrai si une restauration est en cours ou à confirmer.
  Future<bool> restaurationEnAttente() async {
    if (await File(p.join(racineSupport.path, AppConstants.restaurationMarqueur))
        .exists()) {
      return true;
    }
    if (!await racineSupport.exists()) return false;
    await for (final e in racineSupport.list(followLinks: false)) {
      if (p.basename(e.path).startsWith(AppConstants.prefixeBak)) return true;
    }
    return false;
  }

  /// Lance une passe. [isolate] à `false` exécute le travail dans l'isolate
  /// courant (utile au débogage).
  Future<RapportMigrationMedias> executer({bool isolate = true}) async {
    if (_enCours) return const RapportMigrationMedias();
    _enCours = true;
    try {
      if (await restaurationEnAttente()) {
        return const RapportMigrationMedias(ignoreRestauration: true);
      }
      final dossier = Directory(p.join(racineSupport.path, AppConstants.mediaDir));
      if (!await dossier.exists()) return const RapportMigrationMedias();

      final lecture = await cles.clesPourLectureMedias();
      return isolate
          ? await _lancerIsolate(dossier.path, lecture)
          : await migrerDossier(dossier.path, lecture);
    } finally {
      _enCours = false;
    }
  }

  static Future<RapportMigrationMedias> _lancerIsolate(
    String dossier,
    List<Uint8List> lecture,
  ) =>
      Isolate.run(() => migrerDossier(dossier, lecture));

  /// Travail d'une passe, sans dépendance à la plateforme (utilisable dans un
  /// isolate). [lecture] : clé courante en premier, puis les précédentes.
  static Future<RapportMigrationMedias> migrerDossier(
    String dossierMedia,
    List<Uint8List> lecture,
  ) async {
    final chiffreur = EncryptionService();
    final dossier = Directory(dossierMedia);
    final courante = lecture.first;

    var total = 0, migres = 0, aJour = 0, modifies = 0;
    final echecs = <String>[];

    await for (final e in dossier.list(recursive: true, followLinks: false)) {
      if (e is! File) continue;
      // Reste d'une passe interrompue : l'original est intact, on le jette.
      if (e.path.endsWith(_suffixeMigr)) {
        await _supprimerSilencieusement(e);
        continue;
      }
      if (!e.path.endsWith('.enc')) continue;
      total++;
      final relatif = p.relative(e.path, from: dossier.path).replaceAll('\\', '/');
      final tmp = File('${e.path}$_suffixeMigr');
      try {
        final avant = await e.stat();
        final octets = await e.readAsBytes();
        final res = FormatEnc.dechiffrer(chiffreur, octets, lecture);
        if (res.version == FormatEnc.versionCourante && res.indexCle == 0) {
          aJour++;
          continue;
        }

        final nouveau = FormatEnc.chiffrer(chiffreur, res.clair, courante);
        await tmp.writeAsBytes(nouveau, flush: true);

        // Relecture : le nouveau fichier doit redonner exactement le clair.
        final relu = FormatEnc.dechiffrer(
          chiffreur,
          await tmp.readAsBytes(),
          [courante],
        );
        if (!_egal(relu.clair, res.clair)) {
          throw const FormatEncInvalideException('relecture différente');
        }

        // L'application a pu réécrire ce média entre-temps : on ne l'écrase pas.
        final apres = await e.stat();
        if (apres.modified != avant.modified || apres.size != avant.size) {
          await _supprimerSilencieusement(tmp);
          modifies++;
          continue;
        }

        await tmp.rename(e.path);
        migres++;
      } catch (_) {
        await _supprimerSilencieusement(tmp);
        echecs.add(relatif);
      }
    }

    return RapportMigrationMedias(
      total: total,
      migres: migres,
      dejaAJour: aJour,
      modifiesPendantMigration: modifies,
      echecs: echecs,
    );
  }

  static const _suffixeMigr = '.migr';

  static bool _egal(Uint8List a, Uint8List b) {
    if (a.length != b.length) return false;
    for (var i = 0; i < a.length; i++) {
      if (a[i] != b[i]) return false;
    }
    return true;
  }

  static Future<void> _supprimerSilencieusement(File f) async {
    try {
      if (await f.exists()) await f.delete();
    } catch (_) {}
  }
}
