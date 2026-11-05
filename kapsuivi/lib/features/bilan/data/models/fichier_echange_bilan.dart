import 'dart:convert';
import 'dart:typed_data';

import 'score_definition.dart';
import 'template_definition.dart';

/// Modèle métier du **fichier d'échange de la Base Bilan** (`.ksmodele`) —
/// partage communautaire de modèles, scores et fonds de body chart entre kinés
/// (R1.6–R1.10, R1.15–R1.26, design §9.6.8). Dart pur (sans Flutter) pour être
/// testable isolément.
///
/// JSON UTF-8 **non chiffré** : un fichier ne contient que des **trames
/// vierges** (structure + scores + fonds), **aucune donnée patient ni aucun
/// bilan réalisé** (R1.8). Structure **à plat**, par type, les modèles
/// **référençant** scores et fonds par `uuid` (chaque score / fond n'apparaît
/// qu'**une fois**, même référencé par plusieurs modèles — R1.16) :
///
/// ```json
/// {
///   "formatVersion": 1,
///   "exporte": { "date": "2026-11-05T…", "versionApp": "0.1.0" },
///   "description": "…",
///   "modeles":    [ { "uuid", "nom", "structure": TemplateDefinition } ],
///   "scores":     [ { "uuid", "nom", "definition": ScoreDefinition } ],
///   "bodyCharts": [ { "uuid", "nom", "origine", "image": base64 } ]
/// }
/// ```
///
/// La [formatVersion] est **indépendante** des versions internes de
/// [TemplateDefinition] (v1) et [ScoreDefinition] (v2) : un fichier plus récent
/// que [formatVersion] est **refusé** à la lecture ([VersionEchangeException]) ;
/// un fichier plus ancien est **migré** à la lecture (R1.22).
class FichierEchangeBilan {
  const FichierEchangeBilan({
    this.description = '',
    this.dateExport,
    this.versionApp = '',
    this.modeles = const [],
    this.scores = const [],
    this.bodyCharts = const [],
  });

  /// Version courante du **format d'échange** (R1.22).
  static const int formatVersion = 1;

  /// Description libre saisie à l'export (R1.17). Aucun auteur ni autre donnée
  /// personnelle.
  final String description;

  /// Date d'export (métadonnée R1.17).
  final DateTime? dateExport;

  /// Version de l'application à l'export (métadonnée R1.17).
  final String versionApp;

  final List<ModeleEchange> modeles;
  final List<ScoreEchange> scores;
  final List<FondEchange> bodyCharts;

  // ── Sérialisation ─────────────────────────────────────────────────────────

  factory FichierEchangeBilan.fromJson(Map<String, dynamic> json) {
    final v = (json['formatVersion'] as num?)?.toInt() ?? 1;
    if (v > formatVersion) {
      throw VersionEchangeException(v, formatVersion);
    }
    // Migration à la lecture d'un format plus ancien : aucune version
    // antérieure à la v1 à ce jour (convention des modèles JSON).
    final exporte = json['exporte'];
    return FichierEchangeBilan(
      description: json['description'] as String? ?? '',
      dateExport: exporte is Map && exporte['date'] is String
          ? DateTime.tryParse(exporte['date'] as String)
          : null,
      versionApp:
          exporte is Map ? (exporte['versionApp'] as String? ?? '') : '',
      modeles: [
        for (final m in (json['modeles'] as List? ?? const []))
          ModeleEchange.fromJson(Map<String, dynamic>.from(m as Map)),
      ],
      scores: [
        for (final s in (json['scores'] as List? ?? const []))
          ScoreEchange.fromJson(Map<String, dynamic>.from(s as Map)),
      ],
      bodyCharts: [
        for (final f in (json['bodyCharts'] as List? ?? const []))
          FondEchange.fromJson(Map<String, dynamic>.from(f as Map)),
      ],
    );
  }

  /// Décode le contenu d'un fichier `.ksmodele`. Lève [FormatException] si le
  /// JSON est invalide, [VersionEchangeException] si la version est trop
  /// récente.
  factory FichierEchangeBilan.decode(String source) {
    final data = jsonDecode(source);
    if (data is! Map) {
      throw const FormatException('Fichier d\'échange invalide.');
    }
    return FichierEchangeBilan.fromJson(Map<String, dynamic>.from(data));
  }

  Map<String, dynamic> toJson() => {
        'formatVersion': formatVersion,
        'exporte': {
          'date': (dateExport ?? DateTime.now()).toIso8601String(),
          'versionApp': versionApp,
        },
        'description': description,
        'modeles': [for (final m in modeles) m.toJson()],
        'scores': [for (final s in scores) s.toJson()],
        'bodyCharts': [for (final f in bodyCharts) f.toJson()],
      };

  String encode() => jsonEncode(toJson());

  /// Vrai si le fichier ne contient aucun élément.
  bool get estVide =>
      modeles.isEmpty && scores.isEmpty && bodyCharts.isEmpty;
}

/// Un **modèle** dans le fichier d'échange : identité + structure (sans favori
/// ni preLivre, R1.20).
class ModeleEchange {
  const ModeleEchange({
    required this.uuid,
    required this.nom,
    required this.structure,
  });

  final String uuid;
  final String nom;
  final TemplateDefinition structure;

  factory ModeleEchange.fromJson(Map<String, dynamic> json) => ModeleEchange(
        uuid: json['uuid'] as String,
        nom: json['nom'] as String? ?? '',
        structure: json['structure'] is Map
            ? TemplateDefinition.fromJson(
                Map<String, dynamic>.from(json['structure'] as Map))
            : const TemplateDefinition(),
      );

  Map<String, dynamic> toJson() => {
        'uuid': uuid,
        'nom': nom,
        'structure': structure.toJson(),
      };

  ModeleEchange copyWith({String? uuid, String? nom, TemplateDefinition? structure}) =>
      ModeleEchange(
        uuid: uuid ?? this.uuid,
        nom: nom ?? this.nom,
        structure: structure ?? this.structure,
      );

  /// Empreinte de contenu (hors `uuid`) pour le diff d'import (R1.21) :
  /// JSON canonique du nom + de la structure.
  String get empreinte => jsonEncode({'nom': nom, 'structure': structure.toJson()});
}

/// Un **score** dans le fichier d'échange : identité + définition.
class ScoreEchange {
  const ScoreEchange({
    required this.uuid,
    required this.nom,
    required this.definition,
  });

  final String uuid;
  final String nom;
  final ScoreDefinition definition;

  factory ScoreEchange.fromJson(Map<String, dynamic> json) => ScoreEchange(
        uuid: json['uuid'] as String,
        nom: json['nom'] as String? ?? '',
        definition: json['definition'] is Map
            ? ScoreDefinition.fromJson(
                Map<String, dynamic>.from(json['definition'] as Map))
            : ScoreDefinition.empty,
      );

  Map<String, dynamic> toJson() => {
        'uuid': uuid,
        'nom': nom,
        'definition': definition.toJson(),
      };

  ScoreEchange copyWith({String? uuid, String? nom, ScoreDefinition? definition}) =>
      ScoreEchange(
        uuid: uuid ?? this.uuid,
        nom: nom ?? this.nom,
        definition: definition ?? this.definition,
      );

  String get empreinte =>
      jsonEncode({'nom': nom, 'definition': definition.toJson()});
}

/// Un **fond de body chart** dans le fichier d'échange : identité + image
/// embarquée en base64 (R1.18 : fichier autonome, y compris pour les fonds
/// prédéfinis). À l'import, l'image est réécrite comme un fond `importe`.
class FondEchange {
  const FondEchange({
    required this.uuid,
    required this.nom,
    required this.origine,
    required this.imageBase64,
    this.extension = '.png',
  });

  final String uuid;
  final String nom;

  /// Origine d'origine ('predefini' | 'importe') — informative : à l'import,
  /// tout fond devient un fond `importe` local (design §9.6.8).
  final String origine;

  /// Image embarquée en base64 (octets du fichier image non chiffré).
  final String imageBase64;

  /// Extension d'origine du fichier image (`.png`, `.jpg`…), pour réécrire un
  /// fichier de même type à l'import.
  final String extension;

  factory FondEchange.fromJson(Map<String, dynamic> json) => FondEchange(
        uuid: json['uuid'] as String,
        nom: json['nom'] as String? ?? '',
        origine: json['origine'] as String? ?? 'importe',
        imageBase64: json['image'] as String? ?? '',
        extension: json['extension'] as String? ?? '.png',
      );

  Map<String, dynamic> toJson() => {
        'uuid': uuid,
        'nom': nom,
        'origine': origine,
        'extension': extension,
        'image': imageBase64,
      };

  /// Octets de l'image décodés depuis le base64.
  Uint8List get imageBytes => base64Decode(imageBase64);

  FondEchange copyWith({String? uuid, String? nom}) => FondEchange(
        uuid: uuid ?? this.uuid,
        nom: nom ?? this.nom,
        origine: origine,
        imageBase64: imageBase64,
        extension: extension,
      );

  /// Empreinte de contenu : octets d'image + nom (design §9.6.8).
  String get empreinte => jsonEncode({'nom': nom, 'image': imageBase64});
}

/// Levée à la lecture d'un fichier dont le format est **plus récent** que celui
/// supporté par l'application (R1.22).
class VersionEchangeException implements Exception {
  const VersionEchangeException(this.versionFichier, this.versionSupportee);

  final int versionFichier;
  final int versionSupportee;

  @override
  String toString() =>
      'Ce fichier a été créé avec une version plus récente de KapSuivi '
      '(format v$versionFichier, cette version lit jusqu\'à v$versionSupportee). '
      'Mettez l\'application à jour pour l\'importer.';
}
