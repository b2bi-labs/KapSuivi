import 'dart:io';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:path/path.dart' as p;

import '../constants/app_constants.dart';

/// Bilan d'une réinitialisation des données.
class ResultatReinitialisation {
  const ResultatReinitialisation({
    required this.supprimes,
    required this.echecs,
  });

  /// Noms des éléments supprimés.
  final List<String> supprimes;

  /// Éléments (ou « coffre de l'appareil ») qui n'ont pas pu être supprimés.
  final List<String> echecs;

  /// Tout a été supprimé : l'application repartira de zéro au prochain lancement.
  bool get complet => echecs.isEmpty;
}

/// **Supprime toutes les données de l'application** pour repartir de zéro : base
/// de données, médias, fonds importés, marqueurs et restes de restauration,
/// fichiers temporaires, puis les secrets du coffre de l'appareil (clé de la
/// base, PIN, réglages).
///
/// Proposée par l'écran « Données illisibles » sous Windows (où réinstaller
/// l'application ne supprime pas ses données) et sous Android (où supprimer les
/// données passe par les réglages du système). **Irréversible** : seule la
/// restauration d'une sauvegarde `.ksbak` permet ensuite de récupérer des
/// données. L'appelant doit avoir obtenu une confirmation explicite.
///
/// Seuls les éléments **de l'application** sont supprimés, par leur nom : le
/// reste du dossier (s'il contient autre chose) n'est pas touché. Les secrets
/// ne sont effacés que si **tous** les fichiers l'ont été : un échec partiel ne
/// laisse jamais une base sans sa clé.
class ReinitialisationDonnees {
  ReinitialisationDonnees({
    required this.racineSupport,
    this.dossierTemporaire,
    Future<void> Function()? viderCoffre,
    Future<void> Function(FileSystemEntity entree)? supprimerEntree,
  })  : _viderCoffre = viderCoffre ?? _viderCoffreParDefaut,
        _supprimerEntree = supprimerEntree ?? _supprimerParDefaut;

  /// Dossier Application Support de l'application.
  final Directory racineSupport;

  /// Dossier temporaire du système (copies de médias déchiffrés, instantanés).
  final Directory? dossierTemporaire;

  final Future<void> Function() _viderCoffre;
  final Future<void> Function(FileSystemEntity entree) _supprimerEntree;

  static const _coffre = FlutterSecureStorage(
    aOptions: AndroidOptions(
      encryptedSharedPreferences: true,
      resetOnError: false,
    ),
    iOptions: IOSOptions(accessibility: KeychainAccessibility.first_unlock),
  );

  static Future<void> _viderCoffreParDefaut() => _coffre.deleteAll();

  static Future<void> _supprimerParDefaut(FileSystemEntity entree) async {
    if (entree is Directory) {
      await entree.delete(recursive: true);
    } else {
      await entree.delete();
    }
  }

  /// Vrai si [nom] (nom d'un élément du dossier de support) appartient à
  /// l'application : base et annexes SQLite, médias, fonds importés, marqueurs
  /// et résultats de restauration, éléments `bak_*` et `in_*`, fichiers `.tmp`.
  static bool nomConcerne(String nom) {
    final base = '${AppConstants.dbName}.sqlite';
    return nom == base ||
        nom == '$base-wal' ||
        nom == '$base-shm' ||
        nom == '$base-journal' ||
        nom == AppConstants.mediaDir ||
        nom == AppConstants.bodyChartsDir ||
        nom.startsWith('restauration_') ||
        nom.startsWith(AppConstants.prefixeBak) ||
        nom.startsWith('in_') ||
        nom.endsWith('.tmp');
  }

  /// Supprime les données. Ne lève pas d'exception pour un élément qui résiste
  /// (fichier utilisé, droits) : il est listé dans [ResultatReinitialisation.echecs].
  Future<ResultatReinitialisation> executer() async {
    // Garde : jamais la racine d'un disque ni un chemin vide.
    final chemin = racineSupport.absolute.path;
    if (p.basename(chemin).isEmpty || p.dirname(chemin) == chemin) {
      throw ArgumentError.value(
          chemin, 'racineSupport', 'Dossier de données invalide.');
    }

    final supprimes = <String>[];
    final echecs = <String>[];

    if (await racineSupport.exists()) {
      await for (final e in racineSupport.list(followLinks: false)) {
        final nom = p.basename(e.path);
        if (!nomConcerne(nom)) continue;
        try {
          await _supprimerEntree(e);
          supprimes.add(nom);
        } catch (_) {
          echecs.add(nom);
        }
      }
    }

    // Copies temporaires : jamais bloquantes.
    final temp = dossierTemporaire;
    if (temp != null) {
      try {
        final exports = Directory(p.join(temp.path, AppConstants.exportDir));
        if (await exports.exists()) await exports.delete(recursive: true);
      } catch (_) {}
      try {
        if (await temp.exists()) {
          final motif = RegExp(r'^media_\d+\.[A-Za-z0-9]+$');
          await for (final e in temp.list(followLinks: false)) {
            if (e is File && motif.hasMatch(p.basename(e.path))) {
              await e.delete();
            }
          }
        }
      } catch (_) {}
    }

    // Les secrets ne sont effacés que si tous les fichiers l'ont été.
    if (echecs.isEmpty) {
      try {
        await _viderCoffre();
      } catch (_) {
        echecs.add('coffre de l\'appareil (clé et réglages)');
      }
    }

    return ResultatReinitialisation(supprimes: supprimes, echecs: echecs);
  }
}
