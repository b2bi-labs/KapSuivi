import 'dart:convert';
import 'dart:io';

import 'package:path/path.dart' as p;

import '../../../core/constants/app_constants.dart';

/// États du marqueur d'une restauration (design §7).
enum EtatMarqueur { preparation, bascule, reussie, annulation }

/// Marqueur d'une restauration : permet de retrouver un état cohérent après
/// une coupure à n'importe quelle étape. `existaitAvant` indique, pour chaque
/// élément de production, s'il existait avant la bascule (Requirement 10.3).
class Marqueur {
  const Marqueur({
    required this.etat,
    this.existaitAvant = const {},
    this.date,
    this.compteursSauvegarde,
  });

  final EtatMarqueur etat;
  final Map<String, bool> existaitAvant;
  final DateTime? date;

  /// Compteurs inscrits dans la sauvegarde restaurée, conservés pour l'écran de
  /// confirmation (Requirement 9.2) qui les compare à ceux recalculés.
  final Map<String, int>? compteursSauvegarde;

  Marqueur avecEtat(EtatMarqueur nouvelEtat) => Marqueur(
        etat: nouvelEtat,
        existaitAvant: existaitAvant,
        date: date,
        compteursSauvegarde: compteursSauvegarde,
      );

  Map<String, Object?> toJson() => {
        'etat': etat.name,
        'existaitAvant': existaitAvant,
        'date': (date ?? DateTime.now()).toUtc().toIso8601String(),
        if (compteursSauvegarde != null) 'compteursSauvegarde': compteursSauvegarde,
      };

  static Marqueur? decode(String texte) {
    try {
      final j = jsonDecode(texte);
      if (j is! Map) return null;
      final etat = EtatMarqueur.values.firstWhere((e) => e.name == j['etat']);
      final avant = <String, bool>{
        for (final e in ((j['existaitAvant'] as Map?) ?? const {}).entries)
          e.key as String: e.value == true,
      };
      return Marqueur(
        etat: etat,
        existaitAvant: avant,
        date: DateTime.tryParse('${j['date']}'),
        compteursSauvegarde: j['compteursSauvegarde'] is Map
            ? {
                for (final e in (j['compteursSauvegarde'] as Map).entries)
                  e.key as String: (e.value as num).toInt(),
              }
            : null,
      );
    } catch (_) {
      return null;
    }
  }
}

/// Résultat d'une restauration, écrit avant la fermeture de l'application,
/// affiché au lancement suivant puis acquitté (Requirement 10.5).
class ResultatRestauration {
  const ResultatRestauration(this.resultat, this.message);

  /// `reussie`, `echec` ou `annulee`.
  final String resultat;
  final String message;
}

/// Lecture et écriture **atomiques** (fichier temporaire, synchronisation,
/// renommage) du marqueur et du résultat. Spec `sauvegarde-restauration`,
/// Requirement 10.1 et design §7.
class MarqueurOperation {
  MarqueurOperation(this.racine);

  final Directory racine;

  static const _nomResultat = 'restauration_resultat.json';

  File get fichier => File(p.join(racine.path, AppConstants.restaurationMarqueur));
  File get _fichierResultat => File(p.join(racine.path, _nomResultat));

  Future<Marqueur?> lire() async {
    if (!await fichier.exists()) return null;
    return Marqueur.decode(await fichier.readAsString());
  }

  Future<void> ecrire(Marqueur m) => _ecrireAtomique(fichier, jsonEncode(m.toJson()));

  Future<void> supprimer() async {
    if (await fichier.exists()) await fichier.delete();
  }

  Future<ResultatRestauration?> lireResultat() async {
    if (!await _fichierResultat.exists()) return null;
    try {
      final j = jsonDecode(await _fichierResultat.readAsString()) as Map;
      return ResultatRestauration('${j['resultat']}', '${j['message']}');
    } catch (_) {
      return null;
    }
  }

  Future<void> ecrireResultat(String resultat, String message) =>
      _ecrireAtomique(
        _fichierResultat,
        jsonEncode({'resultat': resultat, 'message': message}),
      );

  Future<void> acquitterResultat() async {
    if (await _fichierResultat.exists()) await _fichierResultat.delete();
  }

  static Future<void> _ecrireAtomique(File cible, String contenu) async {
    await cible.parent.create(recursive: true);
    final tmp = File('${cible.path}.tmp');
    final sortie = await tmp.open(mode: FileMode.write);
    try {
      await sortie.writeString(contenu);
      await sortie.flush();
    } finally {
      await sortie.close();
    }
    await tmp.rename(cible.path);
  }
}
