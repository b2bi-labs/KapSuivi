import 'dart:convert';
import 'dart:typed_data';

import '../recensement.dart';
import 'format_ksbak.dart';

/// Métadonnées d'une sauvegarde : premier élément du flux chiffré (jamais en
/// clair dans l'en-tête). Spec `sauvegarde-restauration`, design §3.2.
class MetadonneesKsbak {
  const MetadonneesKsbak({
    required this.schemaVersion,
    required this.appVersion,
    required this.dateCreation,
    required this.nomPraticien,
    required this.nomAppareil,
    required this.tailleDonnees,
    required this.compteurs,
  });

  /// Version du schéma Drift de la base sauvegardée.
  final int schemaVersion;
  final String appVersion;
  final DateTime dateCreation;
  final String nomPraticien;
  final String nomAppareil;

  /// Somme des tailles de contenu de toutes les entrées (octets). Sert au
  /// contrôle d'espace avant restauration et au contrôle d'intégrité du flux.
  final int tailleDonnees;
  final CompteursSauvegarde compteurs;

  MetadonneesKsbak avecTailleDonnees(int taille) => MetadonneesKsbak(
        schemaVersion: schemaVersion,
        appVersion: appVersion,
        dateCreation: dateCreation,
        nomPraticien: nomPraticien,
        nomAppareil: nomAppareil,
        tailleDonnees: taille,
        compteurs: compteurs,
      );

  Map<String, Object?> toJson() => {
        'schemaVersion': schemaVersion,
        'appVersion': appVersion,
        'dateCreation': dateCreation.toUtc().toIso8601String(),
        'nomPraticien': nomPraticien,
        'nomAppareil': nomAppareil,
        'tailleDonnees': tailleDonnees,
        'compteurs': compteurs.toJson(),
      };

  Uint8List encode() => Uint8List.fromList(utf8.encode(jsonEncode(toJson())));

  /// Décode des métadonnées ; lève [KsbakInvalideException] si elles sont
  /// illisibles ou incomplètes.
  static MetadonneesKsbak decode(List<int> octets) {
    try {
      final json = jsonDecode(utf8.decode(octets));
      if (json is! Map) throw const FormatException('objet attendu');
      int entier(String k) {
        final v = json[k];
        if (v is! int || v < 0) throw FormatException('« $k » invalide');
        return v;
      }

      String texte(String k) {
        final v = json[k];
        if (v is! String) throw FormatException('« $k » invalide');
        return v;
      }

      final compteurs = json['compteurs'];
      if (compteurs is! Map) throw const FormatException('compteurs absents');
      return MetadonneesKsbak(
        schemaVersion: entier('schemaVersion'),
        appVersion: texte('appVersion'),
        dateCreation: DateTime.parse(texte('dateCreation')),
        nomPraticien: texte('nomPraticien'),
        nomAppareil: texte('nomAppareil'),
        tailleDonnees: entier('tailleDonnees'),
        compteurs: CompteursSauvegarde.fromJson(
          Map<String, Object?>.from(compteurs),
        ),
      );
    } on KsbakInvalideException {
      rethrow;
    } catch (e) {
      throw KsbakInvalideException('métadonnées illisibles ($e)');
    }
  }
}
