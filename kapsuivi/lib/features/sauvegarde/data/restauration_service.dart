import 'dart:async';
import 'dart:io';
import 'dart:typed_data';

import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:path/path.dart' as p;
import 'package:uuid/uuid.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/database/app_database.dart';
import '../../../core/security/encryption_service.dart';
import '../../../core/security/format_enc.dart';
import 'format/format_ksbak.dart';
import 'format/metadonnees_ksbak.dart';
import 'base_en_clair.dart';
import 'marqueur.dart';
import 'pass_sauvegarde.dart';
import 'recensement.dart';

/// La sauvegarde vient d'une version plus récente de l'application (schéma de
/// base inconnu) : restauration refusée (Requirement 8.5).
class SchemaPlusRecentException implements Exception {
  const SchemaPlusRecentException(this.version, this.courante);
  final int version;
  final int courante;

  @override
  String toString() =>
      'Cette sauvegarde (schéma $version) vient d\'une version plus récente de '
      'KapSuivi (schéma $courante). Mettez l\'application à jour.';
}

/// Espace disque insuffisant pour restaurer (Requirement 8.7).
class EspaceInsuffisantException implements Exception {
  const EspaceInsuffisantException(this.requis, this.libre);
  final int requis;
  final int libre;

  @override
  String toString() =>
      'Espace insuffisant : $requis octets nécessaires, $libre disponibles.';
}

/// Ce qu'il faut faire au lancement, selon l'état laissé par une restauration.
enum LancementRestauration {
  /// Rien en cours.
  aucune,

  /// Une restauration réussie attend la décision de l'utilisateur (confirmer
  /// ou annuler) : seul l'écran de confirmation doit s'afficher.
  confirmationRequise,
}

/// Compteurs et contrôles d'intégrité de la base en production, pour l'écran de
/// confirmation (Requirement 9.2).
class VerificationRestauration {
  const VerificationRestauration({
    required this.compteurs,
    required this.integrite,
    required this.cles,
  });

  final CompteursSauvegarde compteurs;

  /// `integrity_check` renvoie « ok ».
  final bool integrite;

  /// `foreign_key_check` ne renvoie aucune ligne.
  final bool cles;

  bool get saine => integrite && cles;
}

/// Restauration d'une sauvegarde `.ksbak`. Spec `sauvegarde-restauration`,
/// Requirement 8 à 10, design §6 et §7.
///
/// Déroulé : [preparer] (production intacte, tout se passe dans des dossiers
/// `in_*`) → [basculer] (la production passe en `bak_*`, les `in_*` prennent sa
/// place) → l'utilisateur [confirmer] (suppression des `bak_*`) ou [annuler]
/// (retour aux `bak_*`). Un marqueur écrit atomiquement permet de reprendre ou
/// de revenir en arrière après une coupure ([reprendreAuLancement]).
class RestaurationService {
  RestaurationService({
    required this.racineSupport,
    required this.chiffreur,
    required this.schemaVersionCourant,
    this.espaceLibre,
    this.seuilMemoire = BaseEnClair.seuilMemoireDefaut,
  }) : marqueur = MarqueurOperation(racineSupport);

  final Directory racineSupport;
  final EncryptionService chiffreur;

  /// Version du schéma de l'application (`AppDatabase.schemaVersion`).
  final int schemaVersionCourant;

  /// Espace libre en octets, si la plateforme sait le donner (sinon le
  /// contrôle est ignoré).
  final Future<int?> Function()? espaceLibre;

  final MarqueurOperation marqueur;

  /// Taille de la base (en octets) jusqu'à laquelle la copie **en clair** reçue
  /// du flux reste uniquement en mémoire ; au-delà, elle passe par un fichier
  /// temporaire (`in_clair.sqlite.tmp`), supprimé dans tous les cas.
  final int seuilMemoire;

  /// Compteurs de la sauvegarde en cours de restauration (de preparer à
  /// asculer), écrits dans le marqueur pour l'écran de confirmation.
  Map<String, int>? _compteurs;

  static const _prefixeIn = 'in_';
  static const _prefixeBak = AppConstants.prefixeBak;

  String get _nomBase => '${AppConstants.dbName}.sqlite';

  /// Éléments de production concernés par la bascule, dans l'ordre. Les
  /// fichiers annexes de SQLite suivent la base.
  List<String> get _elements => [
        AppConstants.mediaDir,
        AppConstants.bodyChartsDir,
        _nomBase,
        '$_nomBase-wal',
        '$_nomBase-shm',
        '$_nomBase-journal',
      ];

  String _chemin(String nom) => p.join(racineSupport.path, nom);

  // ── Examen (aucune modification) ─────────────────────────────────────────

  /// Lit l'en-tête, vérifie le pass (premier message seulement) et le schéma,
  /// et retourne les métadonnées à présenter avant confirmation (Requirement
  /// 8.2 à 8.7). Ne modifie rien.
  Future<MetadonneesKsbak> examiner(
    Stream<List<int>> Function() ouvrir,
    PassSauvegarde pass,
  ) async {
    final entete = await FormatKsbak.lireEntete(ouvrir);
    final meta = await FormatKsbak.lireMetadonnees(ouvrir, entete, pass);
    if (meta.schemaVersion > schemaVersionCourant) {
      throw SchemaPlusRecentException(meta.schemaVersion, schemaVersionCourant);
    }
    final libre = await espaceLibre?.call();
    if (libre != null && libre < meta.tailleDonnees) {
      throw EspaceInsuffisantException(meta.tailleDonnees, libre);
    }
    return meta;
  }

  // ── Préparation ──────────────────────────────────────────────────────────

  /// Prépare la restauration dans `in_*`, sans toucher à la production.
  /// [cleBase] et [cleMedias] chiffrent la base et les médias restaurés avec les
  /// clés **de cet appareil** (le fichier n'en contient aucune). En cas d'erreur
  /// tout est nettoyé et le résultat `echec` est enregistré.
  Future<MetadonneesKsbak> preparer({
    required Stream<List<int>> Function() ouvrir,
    required PassSauvegarde pass,
    required Uint8List cleBase,
    required Uint8List cleMedias,
    void Function(int traites, int total)? progression,
  }) async {
    final meta = await examiner(ouvrir, pass);
    _compteurs = meta.compteurs.toJson();
    final entete = await FormatKsbak.lireEntete(ouvrir);

    await _supprimerIn();
    await marqueur.ecrire(const Marqueur(etat: EtatMarqueur.preparation));
    // Base en clair reçue du flux : en mémoire (repli fichier au-delà du seuil),
    // libérée dans tous les cas (voir le `finally` plus bas).
    BaseEnClair? base;
    try {
      final dossierMedia = Directory(_chemin('$_prefixeIn${AppConstants.mediaDir}'));
      final dossierFonds =
          Directory(_chemin('$_prefixeIn${AppConstants.bodyChartsDir}'));
      await dossierMedia.create(recursive: true);
      await dossierFonds.create(recursive: true);
      var aBase = false;

      IOSink? sortie; // base ou fond en cours
      BytesBuilder? media; // média en cours (rechiffré d'un bloc)
      String? courant;
      var traites = 0;

      await for (final e in FormatKsbak.lireEntrees(ouvrir, entete, pass)) {
        switch (e) {
          case ElementMetadonnees():
            break;
          case DebutEntreeKsbak(:final chemin):
            courant = chemin;
            if (chemin == CheminKsbak.base) {
              aBase = true;
              base = BaseEnClair(
                fichierRepli: File(_chemin('${_prefixeIn}clair.sqlite.tmp')),
                seuilMemoire: seuilMemoire,
              );
              await base.commencer();
            } else if (chemin.startsWith('media/')) {
              media = BytesBuilder(copy: false);
            } else {
              final f = File(_chemin('$_prefixeIn$chemin'));
              await f.parent.create(recursive: true);
              sortie = f.openWrite();
            }
          case OctetsEntreeKsbak(:final octets):
            traites += octets.length;
            progression?.call(traites, meta.tailleDonnees);
            if (media != null) {
              media.add(octets);
            } else if (courant == CheminKsbak.base) {
              await base!.ajouter(octets);
            } else {
              sortie!.add(octets);
            }
          case FinEntreeKsbak():
            if (media != null) {
              final octets = media.takeBytes();
              media = null;
              // Entrée vide = média illisible à l'export : ignoré.
              if (octets.isNotEmpty) {
                final rel = courant!.substring('media/'.length);
                await _ecrireMedia(
                  File(p.join(dossierMedia.path, rel)),
                  octets,
                  cleMedias,
                );
              }
            } else if (courant == CheminKsbak.base) {
              await base!.terminer();
            } else {
              await sortie!.close();
              sortie = null;
            }
        }
      }
      if (!aBase) {
        throw const KsbakInvalideException('la sauvegarde ne contient pas de base');
      }

      await base!.chiffrerVers(File(_chemin('$_prefixeIn$_nomBase')), cleBase);
      await base.liberer(); // la copie en clair disparaît avant la suite
      await _preparerBase(File(_chemin('$_prefixeIn$_nomBase')), cleBase);
      return meta;
    } catch (e) {
      await base?.liberer();
      await _supprimerIn();
      await marqueur.supprimer();
      await marqueur.ecrireResultat('echec', '$e');
      rethrow;
    } finally {
      await base?.liberer();
    }
  }

  // ── Bascule ──────────────────────────────────────────────────────────────

  /// Remplace la production par les `in_*`. [fermerBase] doit fermer la base de
  /// production (et libérer ses fichiers). [installerCleNeuve], si fourni, est
  /// appelé juste avant la mise en place de la base restaurée : il sert quand la
  /// base restaurée a été chiffrée avec une clé neuve (base locale illisible,
  /// Requirement 8.14). Toute erreur déclenche le retour arrière.
  Future<void> basculer({
    required Future<void> Function() fermerBase,
    Future<void> Function()? installerCleNeuve,
  }) async {
    // Un `bak_*` existant n'est pas à nous (état anormal) : on refuse avant de
    // rien toucher, car le retour arrière le prendrait pour la production.
    for (final n in _elements) {
      if (await _existe(_chemin('$_prefixeBak$n'))) {
        throw FileSystemException('un élément `bak_` existe déjà', _chemin('$_prefixeBak$n'));
      }
    }
    final existait = <String, bool>{
      for (final n in _elements) n: await _existe(_chemin(n)),
    };
    await marqueur.ecrire(Marqueur(
      etat: EtatMarqueur.bascule,
      existaitAvant: existait,
      compteursSauvegarde: _compteurs,
    ));
    try {
      await fermerBase();
      // 1) La production passe de côté.
      for (final n in _elements) {
        if (!existait[n]!) continue;
        final bak = _chemin('$_prefixeBak$n');
        if (await _existe(bak)) {
          throw FileSystemException('élément déjà mis de côté', bak);
        }
        await _renommer(_chemin(n), bak);
      }
      // 2) Les éléments restaurés prennent sa place (la base en dernier).
      await _renommer(
        _chemin('$_prefixeIn${AppConstants.mediaDir}'),
        _chemin(AppConstants.mediaDir),
      );
      await _renommer(
        _chemin('$_prefixeIn${AppConstants.bodyChartsDir}'),
        _chemin(AppConstants.bodyChartsDir),
      );
      await installerCleNeuve?.call();
      await _renommer(_chemin('$_prefixeIn$_nomBase'), _chemin(_nomBase));

      await marqueur.ecrire(Marqueur(
        etat: EtatMarqueur.reussie,
        existaitAvant: existait,
        compteursSauvegarde: _compteurs,
      ));
      await marqueur.ecrireResultat('reussie', 'Restauration effectuée.');
    } catch (e) {
      await _retourArriere(existait);
      await marqueur.ecrireResultat('echec', '$e');
      rethrow;
    }
  }

  // ── Décision ─────────────────────────────────────────────────────────────

  /// Contrôle la base en production : compteurs (mêmes requêtes qu'à l'export),
  /// `integrity_check` et `foreign_key_check` (Requirement 9.2).
  Future<VerificationRestauration> verifier(AppDatabase db) async {
    final compteurs =
        (await Recensement(db, racineSupport: racineSupport.path).calculer()).compteurs;
    final integrite = await db.customSelect('PRAGMA integrity_check;').get();
    final cles = await db.customSelect('PRAGMA foreign_key_check;').get();
    return VerificationRestauration(
      compteurs: compteurs,
      integrite: integrite.length == 1 && integrite.single.data.values.single == 'ok',
      cles: cles.isEmpty,
    );
  }

  /// Valide la restauration : supprime les `bak_*`, puis le marqueur (dans cet
  /// ordre : une coupure entre les deux laisse l'écran de confirmation).
  Future<void> confirmer() async {
    for (final n in _elements) {
      await _supprimer(_chemin('$_prefixeBak$n'));
    }
    await marqueur.supprimer();
  }

  /// Annule : remet les `bak_*` en production. Idempotente (reprise possible).
  Future<void> annuler() async {
    final avant = (await marqueur.lire())?.existaitAvant ?? const <String, bool>{};
    final precedent = await marqueur.lire();
    await marqueur.ecrire(precedent?.avecEtat(EtatMarqueur.annulation) ??
        Marqueur(etat: EtatMarqueur.annulation, existaitAvant: avant));
    await _annulerElements(avant);
    await marqueur.supprimer();
    await marqueur.ecrireResultat('annulee', 'Restauration annulée.');
  }

  // ── Reprise après coupure ────────────────────────────────────────────────

  /// À appeler au lancement, **avant** toute migration de clé ou de format et
  /// avant l'ouverture de la base. Applique la machine d'états du design §7.
  Future<LancementRestauration> reprendreAuLancement() async {
    await _supprimerTemporaires();
    final m = await marqueur.lire();
    if (m == null) {
      await _supprimerIn(); // reste d'une préparation sans marqueur
      return LancementRestauration.aucune;
    }
    switch (m.etat) {
      case EtatMarqueur.preparation:
        await _supprimerIn();
        await marqueur.supprimer();
        await marqueur.ecrireResultat('echec', 'Restauration interrompue pendant la préparation.');
        return LancementRestauration.aucune;
      case EtatMarqueur.bascule:
        await _retourArriere(m.existaitAvant);
        await marqueur.ecrireResultat('echec', 'Restauration interrompue : état précédent rétabli.');
        return LancementRestauration.aucune;
      case EtatMarqueur.reussie:
        return LancementRestauration.confirmationRequise;
      case EtatMarqueur.annulation:
        await _annulerElements(m.existaitAvant);
        await marqueur.supprimer();
        await marqueur.ecrireResultat('annulee', 'Restauration annulée.');
        return LancementRestauration.aucune;
    }
  }

  // ── Internes ─────────────────────────────────────────────────────────────

  /// Retour arrière d'une bascule (Requirement 10.3) : pour chaque élément qui
  /// existait, si `bak_*` existe il reprend sa place ; un élément qui
  /// n'existait pas est supprimé de la production. Puis `in_*` et marqueur.
  Future<void> _retourArriere(Map<String, bool> existait) async {
    for (final n in _elements) {
      final bak = _chemin('$_prefixeBak$n');
      if (await _existe(bak)) {
        await _supprimer(_chemin(n));
        await _renommer(bak, _chemin(n));
      } else if (existait[n] == false) {
        await _supprimer(_chemin(n));
      }
    }
    await _supprimerIn();
    await marqueur.supprimer();
  }

  /// Annulation d'une restauration réussie : éléments restaurés → `in_*`,
  /// `bak_*` → production, puis suppression des `in_*`. Chaque pas vérifie
  /// l'existence : rejouable.
  Future<void> _annulerElements(Map<String, bool> existait) async {
    for (final n in _elements) {
      final bak = _chemin('$_prefixeBak$n');
      final in_ = _chemin('$_prefixeIn$n');
      if (await _existe(bak)) {
        if (await _existe(_chemin(n))) {
          if (await _existe(in_)) {
            await _supprimer(_chemin(n)); // reprise : déjà écarté une fois
          } else {
            await _renommer(_chemin(n), in_);
          }
        }
        await _renommer(bak, _chemin(n));
      } else if (existait[n] == false) {
        await _supprimer(_chemin(n));
      }
    }
    await _supprimerIn();
  }

  Future<void> _ecrireMedia(File dest, Uint8List clair, Uint8List cle) async {
    await dest.parent.create(recursive: true);
    final tmp = File('${dest.path}.tmp');
    await tmp.writeAsBytes(FormatEnc.chiffrer(chiffreur, clair, cle), flush: true);
    await tmp.rename(dest.path);
  }
  /// Ouvre la base restaurée avec le code de production : Drift applique les
  /// migrations si le schéma est plus ancien (Requirement 8.5) ; puis nouvel
  /// `instance_id` (Requirement 8.11, jamais repris de la sauvegarde).
  Future<void> _preparerBase(File base, Uint8List cle) async {
    // Cette base est un fichier distinct (`in_*`) de la base de production,
    // ouverte en parallèle par l'application : l'avertissement de Drift sur les
    // instances multiples ne s'applique pas (aucun exécuteur partagé).
    final avertissement = driftRuntimeOptions.dontWarnAboutMultipleDatabases;
    driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
    final AppDatabase db;
    try {
      db = AppDatabase(NativeDatabase(
        base,
        setup: (raw) => raw.execute("PRAGMA key = \"x'${_hex(cle)}'\";"),
      ));
    } finally {
      driftRuntimeOptions.dontWarnAboutMultipleDatabases = avertissement;
    }
    try {
      final maintenant = DateTime.now().millisecondsSinceEpoch ~/ 1000;
      await db.customStatement(
        'INSERT OR REPLACE INTO instance (id, instance_id, date_creation, date_mise_a_jour) '
        "VALUES (1, '${const Uuid().v4()}', $maintenant, $maintenant)",
      );
      await db.customStatement('PRAGMA wal_checkpoint(TRUNCATE);');
    } finally {
      await db.close();
    }
  }

  Future<void> _supprimerIn() async {
    for (final n in [..._elements, 'clair.sqlite.tmp']) {
      await _supprimer(_chemin('$_prefixeIn$n'));
    }
  }

  /// Fichiers `.tmp` laissés par une coupure (Requirement 10.6).
  Future<void> _supprimerTemporaires() async {
    for (final dossier in [
      racineSupport,
      Directory(_chemin(AppConstants.mediaDir)),
      Directory(_chemin(AppConstants.bodyChartsDir)),
    ]) {
      if (!await dossier.exists()) continue;
      final recursif = dossier.path != racineSupport.path;
      await for (final e in dossier.list(recursive: recursif, followLinks: false)) {
        if (e is File && e.path.endsWith('.tmp')) {
          try {
            await e.delete();
          } catch (_) {}
        }
      }
    }
  }

  static Future<bool> _existe(String chemin) async =>
      await FileSystemEntity.type(chemin, followLinks: false) !=
      FileSystemEntityType.notFound;

  static Future<void> _supprimer(String chemin) async {
    switch (await FileSystemEntity.type(chemin, followLinks: false)) {
      case FileSystemEntityType.directory:
        await Directory(chemin).delete(recursive: true);
      case FileSystemEntityType.notFound:
        break;
      default:
        await File(chemin).delete();
    }
  }

  /// Renomme en vérifiant que la cible n'existe pas.
  static Future<void> _renommer(String source, String cible) async {
    if (await _existe(cible)) {
      throw FileSystemException('la cible existe déjà', cible);
    }
    if (await FileSystemEntity.isDirectory(source)) {
      await Directory(source).rename(cible);
    } else {
      await File(source).rename(cible);
    }
  }

  static String _hex(List<int> b) =>
      b.map((x) => x.toRadixString(16).padLeft(2, '0')).join();
}
