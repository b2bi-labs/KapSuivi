import 'dart:async';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:kapsuivi_orthographe/kapsuivi_orthographe.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

/// Correction orthographique des champs de texte libre.
///
/// Hunspell (compilé dans l'application) et le dictionnaire français
/// Dicollecte, complété par une liste de termes de kinésithérapie
/// (`assets/orthographe/termes_kine.txt`). Tout se passe sur l'appareil : le
/// texte saisi n'est envoyé à aucun service (ni correcteur du système, ni
/// réseau).
///
/// Les champs ne l'appellent pas directement : ils utilisent
/// `ControleurOrthographe` et `ChampOrthographe` (`champ_orthographe.dart`).
class ServiceOrthographe {
  ServiceOrthographe._();

  static final ServiceOrthographe instance = ServiceOrthographe._();

  /// À changer quand les fichiers du dictionnaire livré changent : le dossier
  /// de travail est alors recréé.
  static const String _version = 'dicollecte-7.0-1';
  static const List<String> _fichiers = ['fr-classique.aff', 'fr-classique.dic'];

  /// Plateformes où la bibliothèque a été vérifiée.
  static bool get disponible =>
      !kIsWeb && (Platform.isAndroid || Platform.isWindows);

  /// Réglage de l'utilisateur (voir `orthographe_provider.dart`). Désactivé :
  /// plus aucun mot n'est souligné.
  bool actif = true;

  Future<MoteurOrthographe?>? _moteur;

  /// Mots erronés de [texte], avec leurs suggestions. Liste vide si le
  /// correcteur est désactivé ou indisponible ; `null` si une demande plus
  /// récente de la même [source] (un champ) a pris le relais (résultat périmé).
  Future<List<MotErrone>?> verifier(String texte, {Object? source}) async {
    if (!disponible || !actif) return const <MotErrone>[];
    final moteur = await (_moteur ??= _demarrer());
    if (moteur == null) return const <MotErrone>[];
    return moteur.verifier(texte, source: source);
  }

  Future<MoteurOrthographe?> _demarrer() async {
    try {
      final dossier = await _preparerDictionnaire();
      final appoint =
          await rootBundle.loadString('assets/orthographe/termes_kine.txt');
      return await MoteurOrthographe.demarrer(
        aff: p.join(dossier.path, _fichiers[0]),
        dic: p.join(dossier.path, _fichiers[1]),
        termesAppoint: appoint,
      );
    } catch (e) {
      // Le correcteur ne doit jamais gêner la saisie.
      debugPrint('Correcteur orthographique indisponible : $e');
      return null;
    }
  }

  /// Recopie le dictionnaire livré en asset dans un dossier privé (Hunspell lit
  /// des fichiers). Sans effet si la copie est déjà à jour.
  Future<Directory> _preparerDictionnaire() async {
    final support = await getApplicationSupportDirectory();
    final racine = Directory(p.join(support.path, 'orthographe'));
    final dossier = Directory(p.join(racine.path, _version));
    await dossier.create(recursive: true);

    for (final nom in _fichiers) {
      final data = await rootBundle.load('assets/orthographe/$nom');
      final cible = File(p.join(dossier.path, nom));
      if (await cible.exists() && await cible.length() == data.lengthInBytes) {
        continue;
      }
      final temporaire = File('${cible.path}.tmp');
      await temporaire.writeAsBytes(
        data.buffer.asUint8List(data.offsetInBytes, data.lengthInBytes),
        flush: true,
      );
      await temporaire.rename(cible.path);
    }

    // Versions précédentes devenues inutiles.
    await for (final e in racine.list()) {
      if (e is Directory && p.basename(e.path) != _version) {
        try {
          await e.delete(recursive: true);
        } catch (_) {}
      }
    }
    return dossier;
  }
}
