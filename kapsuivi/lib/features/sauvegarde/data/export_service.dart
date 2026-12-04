import 'dart:async';
import 'dart:io';
import 'dart:typed_data';

import 'package:path/path.dart' as p;
import 'package:sqlite3/common.dart' show InMemoryFileSystem;
import 'package:sqlite3/sqlite3.dart' as sql;
import 'package:drift/native.dart';
import 'package:pointycastle/export.dart' show SHA256Digest;

import '../../../core/constants/app_constants.dart';
import '../../../core/database/app_database.dart';
import '../../../core/security/encryption_service.dart';
import '../../../core/security/format_enc.dart';
import 'format/format_ksbak.dart';
import 'format/metadonnees_ksbak.dart';
import 'pass_repository.dart';
import 'pass_sauvegarde.dart';
import 'recensement.dart';

/// Le pass actif n'a pas été confirmé sur cet appareil : l'export est bloqué
/// (spec sauvegarde-restauration, Requirement 3.1).
class PassNonVerifieException implements Exception {
  const PassNonVerifieException();

  @override
  String toString() =>
      'Le pass de sauvegarde n\'a pas été confirmé (noté ou imprimé).';
}

/// La relecture de contrôle a trouvé un défaut : le fichier produit n'est pas
/// une sauvegarde fiable. Il n'est jamais conservé.
class ExportInvalideException implements Exception {
  const ExportInvalideException(this.message);
  final String message;

  @override
  String toString() => 'Sauvegarde non valide après relecture : $message';
}

/// Bilan d'un export.
class ResultatExport {
  const ResultatExport({
    required this.compteurs,
    required this.manquants,
    required this.illisibles,
    required this.anomalies,
    required this.octetsEcrits,
    required this.verifie,
  });

  final CompteursSauvegarde compteurs;

  /// Fichiers référencés par la base mais absents du disque (non exportés).
  final List<String> manquants;

  /// Médias présents mais illisibles (clé inconnue, fichier altéré) : exportés
  /// vides, et ignorés à la restauration.
  final List<String> illisibles;

  /// Références inexploitables remontées par le recensement.
  final List<String> anomalies;

  final int octetsEcrits;

  /// Le fichier a été relu et contrôlé (authentification de tous les messages,
  /// chemins, empreintes de chaque entrée, métadonnées) après son écriture.
  final bool verifie;

  bool get complet =>
      manquants.isEmpty && illisibles.isEmpty && anomalies.isEmpty;
}

/// Crée une sauvegarde `.ksbak` de l'instance. Spec `sauvegarde-restauration`,
/// Requirement 6 et 7, design §5. La base de production n'est **jamais**
/// modifiée : on travaille sur un instantané en clair (fichier temporaire
/// supprimé dans tous les cas).
class ExportService {
  ExportService({
    required this.racineSupport,
    required this.dossierTemporaire,
    required this.passes,
    required this.chiffreur,
    required this.cleBase,
    required this.clesMedias,
    this.appVersion = AppConstants.appVersion,
    this.seuilMemoire = seuilMemoireDefaut,
  });

  /// Taille de la base (en octets) jusqu'à laquelle l'instantané en clair vit
  /// **uniquement en mémoire** : 256 Mio. Au-delà, il passe par un fichier
  /// temporaire, supprimé dans tous les cas et nettoyé au lancement
  /// ([nettoyerInstantanes]).
  static const seuilMemoireDefaut = 256 << 20;

  /// Seuil effectif (injectable pour les tests).
  final int seuilMemoire;

  /// Application Support : contient `kapsuivi_db.sqlite`, `media/`, `body_charts/`.
  final Directory racineSupport;

  /// Dossier de l'instantané en clair (jamais synchronisé ni partagé).
  final Directory dossierTemporaire;

  final PassRepository passes;
  final EncryptionService chiffreur;
  final Future<Uint8List> Function() cleBase;

  /// Clé courante d'abord, puis les précédentes pendant une migration.
  final Future<List<Uint8List>> Function() clesMedias;
  final String appVersion;

  File get _fichierBase =>
      File(p.join(racineSupport.path, '${AppConstants.dbName}.sqlite'));

  /// Dossier des instantanés : `<dossier temporaire du système>/exports`.
  static Directory dossierTemporaireParDefaut(Directory temporaire) =>
      Directory(p.join(temporaire.path, AppConstants.exportDir));

  static final _motifInstantane =
      RegExp(r'^instantane_\d+\.sqlite\.tmp(-journal|-wal|-shm)?$');

  /// Supprime les instantanés **en clair** de la base laissés dans [dossier] par
  /// un arrêt brutal pendant un export. À appeler au lancement et avant chaque
  /// export (une seule opération de sauvegarde à la fois). Retourne le nombre de
  /// fichiers supprimés ; ne lève jamais d'exception.
  static Future<int> nettoyerInstantanes(Directory dossier) async {
    var supprimes = 0;
    try {
      if (!await dossier.exists()) return 0;
      await for (final e in dossier.list(followLinks: false)) {
        if (e is! File || !_motifInstantane.hasMatch(p.basename(e.path))) {
          continue;
        }
        try {
          await e.delete();
          supprimes++;
        } catch (_) {
          // Fichier en cours d'utilisation : repris au prochain passage.
        }
      }
    } catch (_) {
      // Le nettoyage ne doit jamais empêcher le démarrage ni un export.
    }
    return supprimes;
  }

  /// Écrit la sauvegarde par [ecrire], qui reçoit le flux d'octets du fichier.
  /// [progression] reçoit (octets écrits, majorant du total).
  ///
  /// [relire], s'il est fourni, ouvre le fichier **tel qu'il a été écrit** : il est
  /// alors relu en entier et contrôlé avant de rendre la main (voir
  /// [ExportInvalideException]). Sans lui, le résultat n'est pas [ResultatExport.verifie].
  Future<ResultatExport> exporter({
    required String nomPraticien,
    required String nomAppareil,
    required Future<void> Function(Stream<Uint8List> flux) ecrire,
    Stream<List<int>> Function()? relire,
    void Function(int ecrits, int total)? progression,
  }) async {
    final ligne = await passes.obtenirOuGenerer();
    if (!await passes.estVerifie()) throw const PassNonVerifieException();
    final pass = PassSauvegarde.depuisSecret(ligne.secret);

    // Instantanés en clair laissés par un ancien export interrompu (repli
    // fichier seulement : l'instantané en mémoire ne laisse rien sur le disque).
    await nettoyerInstantanes(dossierTemporaire);
    final instantane = await _creerInstantane(await cleBase());
    try {
      final base = instantane.ouvrirBase();
      final ResultatRecensement recense;
      final int schema;
      try {
        final rec = Recensement(base, racineSupport: racineSupport.path);
        await rec.elaguer();
        await base.customStatement('VACUUM');
        recense = await rec.calculer();
        schema = base.schemaVersion;
      } finally {
        await base.close();
      }

      final manquants = <String>[];
      final illisibles = <String>[];
      final anomalies = [...recense.anomalies];
      final cles = await clesMedias();

      // Empreinte SHA-256 de chaque entrée, calculée pendant l'écriture.
      final empreintes = <String, String>{};
      final entrees = <EntreeAEcrire>[
        EntreeAEcrire(
          chemin: CheminKsbak.base,
          tailleMax: instantane.taille(),
          contenu: _empreinter(CheminKsbak.base, instantane.contenu, empreintes),
        ),
      ];
      for (final rel in recense.cheminsMedias) {
        final f = File(p.join(racineSupport.path, AppConstants.mediaDir, rel));
        if (!await f.exists()) {
          manquants.add('media/$rel');
          continue;
        }
        entrees.add(EntreeAEcrire(
          chemin: 'media/$rel',
          tailleMax: await f.length(),
          contenu: _empreinter(
            'media/$rel',
            () => _clair(f, 'media/$rel', cles, illisibles),
            empreintes,
          ),
        ));
      }
      for (final rel in recense.cheminsFonds) {
        final refus = CheminKsbak.erreur(rel);
        if (refus != null) {
          anomalies.add('fond « $rel » ignoré : $refus');
          continue;
        }
        final f = File(p.join(racineSupport.path, rel));
        if (!await f.exists()) {
          manquants.add(rel);
          continue;
        }
        entrees.add(EntreeAEcrire(
          chemin: rel,
          tailleMax: await f.length(),
          contenu: _empreinter(rel, f.openRead, empreintes),
        ));
      }

      final total = entrees.fold<int>(0, (s, e) => s + e.tailleMax);
      final metadonnees = MetadonneesKsbak(
        schemaVersion: schema,
        appVersion: appVersion,
        dateCreation: DateTime.now(),
        nomPraticien: nomPraticien,
        nomAppareil: nomAppareil,
        tailleDonnees: total,
        compteurs: recense.compteurs,
      );
      var ecrits = 0;
      final flux = FormatKsbak.ecrire(
        pass: pass,
        passUuid: ligne.uuid,
        metadonnees: metadonnees,
        entrees: entrees,
      ).map((m) {
        ecrits += m.length;
        progression?.call(ecrits, total);
        return m;
      });
      await ecrire(flux);
      if (relire != null) {
        await _verifier(relire, pass, ligne.uuid, empreintes, recense.compteurs, schema);
      }

      return ResultatExport(
        compteurs: recense.compteurs,
        manquants: manquants,
        illisibles: illisibles,
        anomalies: anomalies,
        octetsEcrits: ecrits,
        verifie: relire != null,
      );
    } finally {
      await instantane.liberer();
    }
  }

  /// Écrit la sauvegarde dans [destination] : fichier partiel puis renommage,
  /// supprimé en cas d'échec (Requirement 7.9).
  Future<ResultatExport> exporterVersFichier(
    File destination, {
    required String nomPraticien,
    required String nomAppareil,
    void Function(int ecrits, int total)? progression,
  }) async {
    final partiel = File('${destination.path}.partiel');
    try {
      final r = await exporter(
        nomPraticien: nomPraticien,
        nomAppareil: nomAppareil,
        progression: progression,
        relire: partiel.openRead,
        ecrire: (flux) async {
          final sortie = partiel.openWrite();
          try {
            await sortie.addStream(flux);
          } finally {
            await sortie.close();
          }
        },
      );
      await partiel.rename(destination.path);
      return r;
    } catch (_) {
      try {
        if (await partiel.exists()) await partiel.delete();
      } catch (_) {}
      rethrow;
    }
  }

  // ── Internes ─────────────────────────────────────────────────────────────

  /// Enveloppe [source] pour calculer le SHA-256 du contenu écrit.
  static Stream<List<int>> Function() _empreinter(
    String chemin,
    Stream<List<int>> Function() source,
    Map<String, String> sortie,
  ) =>
      () async* {
        final d = SHA256Digest();
        await for (final m in source()) {
          final b = m is Uint8List ? m : Uint8List.fromList(m);
          d.update(b, 0, b.length);
          yield b;
        }
        sortie[chemin] = _hexEmpreinte(d);
      };

  static String _hexEmpreinte(SHA256Digest d) {
    final sortie = Uint8List(32);
    d.doFinal(sortie, 0);
    return _hex(sortie);
  }

  /// Relit le fichier écrit et le compare à ce qui devait l'être : en-tête et
  /// pass, authentification de **tous** les messages (donc fin de flux présente),
  /// métadonnées, ensemble des chemins, empreinte de chaque entrée.
  Future<void> _verifier(
    Stream<List<int>> Function() relire,
    PassSauvegarde pass,
    String passUuid,
    Map<String, String> attendues,
    CompteursSauvegarde compteurs,
    int schema,
  ) async {
    try {
      final entete = await FormatKsbak.lireEntete(relire);
      if (entete.passUuid != passUuid) {
        throw const ExportInvalideException('uuid du pass différent dans l\'en-tête');
      }
      final relues = <String, String>{};
      SHA256Digest? courant;
      String? chemin;
      var meta = false;
      await for (final e in FormatKsbak.lireEntrees(relire, entete, pass)) {
        switch (e) {
          case ElementMetadonnees(:final metadonnees):
            meta = true;
            if (metadonnees.compteurs != compteurs || metadonnees.schemaVersion != schema) {
              throw const ExportInvalideException('métadonnées différentes de l\'export');
            }
          case DebutEntreeKsbak(chemin: final c):
            chemin = c;
            courant = SHA256Digest();
          case OctetsEntreeKsbak(:final octets):
            courant!.update(octets, 0, octets.length);
          case FinEntreeKsbak():
            relues[chemin!] = _hexEmpreinte(courant!);
        }
      }
      if (!meta) throw const ExportInvalideException('métadonnées absentes');
      final manquantes = attendues.keys.toSet().difference(relues.keys.toSet());
      final inattendues = relues.keys.toSet().difference(attendues.keys.toSet());
      if (manquantes.isNotEmpty || inattendues.isNotEmpty) {
        throw ExportInvalideException(
          'entrées différentes (manquantes : $manquantes, en trop : $inattendues)',
        );
      }
      for (final e in attendues.entries) {
        if (relues[e.key] != e.value) {
          throw ExportInvalideException('contenu différent pour « ${e.key} »');
        }
      }
    } on ExportInvalideException {
      rethrow;
    } on KsbakInvalideException catch (e) {
      throw ExportInvalideException(e.message);
    }
  }

  /// Crée l'instantané en clair de la base : **en mémoire** si la base ne
  /// dépasse pas [seuilMemoire], sinon dans un fichier temporaire.
  Future<_Instantane> _creerInstantane(Uint8List cle) async {
    final taille = await _fichierBase.exists() ? await _fichierBase.length() : 0;
    return taille <= seuilMemoire
        ? _instantaneMemoire(cle)
        : _instantaneFichier(cle);
  }

  /// Instantané **uniquement en mémoire** (spec securite-cles, tâche 1.8) : un
  /// système de fichiers virtuel de `sqlite3` (`InMemoryFileSystem`, nom propre
  /// à cet export) reçoit la copie en clair ; rien n'est écrit sur le disque, et
  /// un plantage ne laisse donc aucune copie de la base. À la libération, le
  /// contenu est écrasé de zéros puis le système de fichiers est retiré.
  Future<_Instantane> _instantaneMemoire(Uint8List cle) async {
    final nomVfs = 'ksbak-mem-${DateTime.now().microsecondsSinceEpoch}';
    const fichier = '/instantane.sqlite';
    final vfs = InMemoryFileSystem(name: nomVfs);
    sql.sqlite3.registerVirtualFileSystem(vfs);

    Future<void> liberer() async {
      try {
        sql.sqlite3.unregisterVirtualFileSystem(vfs);
      } catch (_) {}
      for (final tampon in vfs.fileData.values) {
        tampon?.fillRange(0, tampon.length, 0);
      }
      vfs.fileData.clear();
    }

    try {
      // `uri: true` : l'ATTACH ci-dessous désigne le système de fichiers en
      // mémoire par une URI (`vfs=`). Un chemin ordinaire reste un chemin.
      final src = sql.sqlite3.open(_fichierBase.path, uri: true);
      try {
        src.execute("PRAGMA key = \"x'${_hex(cle)}'\";");
        src.execute('PRAGMA busy_timeout = 5000;');
        // Fichiers temporaires de SQLite en mémoire : rien ne passe par le disque.
        src.execute('PRAGMA temp_store = MEMORY;');
        final version =
            src.select('PRAGMA user_version;').single.values.single as int;
        src.execute(
            "ATTACH DATABASE 'file:$fichier?vfs=$nomVfs' AS plaintext KEY '';");
        src.select("SELECT sqlcipher_export('plaintext');");
        src.execute('PRAGMA plaintext.user_version = $version;');
        src.execute('DETACH DATABASE plaintext;');
      } finally {
        src.close();
      }
    } catch (_) {
      await liberer();
      rethrow;
    }

    return _Instantane(
      ouvrirBase: () => AppDatabase(NativeDatabase.opened(
        sql.sqlite3.open(fichier, vfs: nomVfs),
        setup: (raw) => raw.execute('PRAGMA temp_store = MEMORY;'),
      )),
      taille: () => vfs.fileData[fichier]?.length ?? 0,
      contenu: () => _morceaux(vfs.fileData[fichier]),
      liberer: liberer,
    );
  }

  /// Repli pour une base volumineuse : instantané dans un fichier temporaire.
  Future<_Instantane> _instantaneFichier(Uint8List cle) async {
    await dossierTemporaire.create(recursive: true);
    final fichier = File(p.join(
      dossierTemporaire.path,
      'instantane_${DateTime.now().microsecondsSinceEpoch}.sqlite.tmp',
    ));
    try {
      await _instantane(fichier, cle);
    } catch (_) {
      await _supprimerInstantane(fichier);
      rethrow;
    }
    return _Instantane(
      ouvrirBase: () => AppDatabase(NativeDatabase(fichier)),
      taille: fichier.lengthSync,
      contenu: fichier.openRead,
      liberer: () => _supprimerInstantane(fichier),
    );
  }

  /// Le contenu d'un fichier en mémoire, par morceaux de 1 Mio.
  static Stream<List<int>> _morceaux(List<int>? contenu) async* {
    if (contenu == null) return;
    const morceau = 1 << 20;
    for (var i = 0; i < contenu.length; i += morceau) {
      final fin = i + morceau < contenu.length ? i + morceau : contenu.length;
      yield contenu.sublist(i, fin);
    }
  }

  /// Copie en clair de la base de production : `ATTACH` avec clé vide puis
  /// `sqlcipher_export` (prototype P1). La base de production est ouverte en
  /// lecture seule en pratique (aucune écriture sur elle), par une connexion
  /// distincte de celle de l'application. Le mode lecture seule SQLite est
  /// impossible : ATTACH créerait la copie avec les mêmes droits.
  Future<void> _instantane(File dest, Uint8List cle) async {
    final src = sql.sqlite3.open(_fichierBase.path);
    try {
      src.execute("PRAGMA key = \"x'${_hex(cle)}'\";");
      src.execute('PRAGMA busy_timeout = 5000;');
      final version = src.select('PRAGMA user_version;').single.values.single as int;
      src.execute("ATTACH DATABASE '${_sqlTexte(dest.path)}' AS plaintext KEY '';");
      src.select("SELECT sqlcipher_export('plaintext');");
      // `user_version` pilote les migrations Drift : garanti dans la copie.
      src.execute('PRAGMA plaintext.user_version = $version;');
      src.execute('DETACH DATABASE plaintext;');
    } finally {
      src.close();
    }
  }

  Stream<List<int>> _clair(
    File f,
    String chemin,
    List<Uint8List> cles,
    List<String> illisibles,
  ) async* {
    try {
      yield FormatEnc.dechiffrer(chiffreur, await f.readAsBytes(), cles).clair;
    } on FormatEncInvalideException {
      // Entrée vide : ignorée à la restauration. Un média illisible ne doit pas
      // empêcher toute sauvegarde.
      illisibles.add(chemin);
    }
  }

  static Future<void> _supprimerInstantane(File f) async {
    for (final suffixe in ['', '-journal', '-wal', '-shm']) {
      try {
        final g = File('${f.path}$suffixe');
        if (await g.exists()) await g.delete();
      } catch (_) {}
    }
  }

  static String _hex(List<int> b) =>
      b.map((x) => x.toRadixString(16).padLeft(2, '0')).join();

  static String _sqlTexte(String s) => s.replaceAll("'", "''");
}

/// Instantané en clair de la base pendant un export : en mémoire (par défaut)
/// ou dans un fichier temporaire (base volumineuse). Voir
/// `ExportService._creerInstantane`.
class _Instantane {
  _Instantane({
    required this.ouvrirBase,
    required this.taille,
    required this.contenu,
    required this.liberer,
  });

  /// Ouvre une connexion sur l'instantané (élagage, recensement).
  final AppDatabase Function() ouvrirBase;

  /// Taille actuelle de la base instantanée, en octets (à lire après l'élagage).
  final int Function() taille;

  /// Contenu de la base instantanée, à relire à chaque appel.
  final Stream<List<int>> Function() contenu;

  /// Libère l'instantané (écrasement et retrait en mémoire, ou suppression du
  /// fichier). À appeler dans tous les cas.
  final Future<void> Function() liberer;
}
