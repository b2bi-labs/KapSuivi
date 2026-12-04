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

  // ── Garde-fous (fichier d'échange = entrée non fiable) ─────────────────────
  //
  // Un `.ksmodele` est partagé entre kinés et n'est pas chiffré : son contenu
  // n'est pas de confiance. Ces limites écartent les fichiers démesurés ou
  // piégés avant toute écriture. Elles sont très au-dessus d'un usage réel.

  /// Taille maximale du texte du fichier (caractères ≈ octets).
  static const int maxCaracteres = 64 << 20;

  /// Nombre maximal de modèles, de scores et de fonds dans un fichier.
  static const int maxElementsParType = 500;

  /// Profondeur maximale d'imbrication du JSON (borne la récursion des
  /// décodeurs de structure de modèle et de score).
  static const int profondeurJsonMax = 64;

  /// Nombre maximal d'éléments (questions, textes, résultats) dans un score.
  static const int maxSousChampsParScore = 500;

  /// Taille maximale du base64 d'une image de fond (≈ 10 Mio d'octets).
  static const int maxCaracteresImage = 14 << 20;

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
        for (final m in _liste(json['modeles'], 'modèles'))
          ModeleEchange.fromJson(m),
      ],
      scores: [
        for (final s in _liste(json['scores'], 'scores'))
          ScoreEchange.fromJson(s),
      ],
      bodyCharts: [
        for (final f in _liste(json['bodyCharts'], 'fonds'))
          FondEchange.fromJson(f),
      ],
    );
  }

  /// Décode le contenu d'un fichier `.ksmodele`. Lève [FormatException] si le
  /// JSON est invalide, [VersionEchangeException] si la version est trop
  /// récente, [FichierEchangeInvalideException] si le fichier dépasse les
  /// limites ou contient un identifiant ou une image refusés.
  factory FichierEchangeBilan.decode(String source) {
    if (source.length > maxCaracteres) {
      throw const FichierEchangeInvalideException('Fichier trop volumineux.');
    }
    final data = jsonDecode(source);
    if (data is! Map) {
      throw const FormatException('Fichier d\'échange invalide.');
    }
    if (_profondeur(data) > profondeurJsonMax) {
      throw const FichierEchangeInvalideException(
          'Structure du fichier trop profonde.');
    }
    return FichierEchangeBilan.fromJson(Map<String, dynamic>.from(data));
  }

  static List<Map<String, dynamic>> _liste(Object? valeur, String quoi) {
    final liste = valeur as List? ?? const [];
    if (liste.length > maxElementsParType) {
      throw FichierEchangeInvalideException(
          'Trop de $quoi dans le fichier (maximum $maxElementsParType).');
    }
    return [for (final e in liste) Map<String, dynamic>.from(e as Map)];
  }

  /// Profondeur d'imbrication du JSON, calculée **sans récursion** (un fichier
  /// piégé ne doit pas pouvoir faire déborder la pile) ; s'arrête dès que la
  /// limite est dépassée.
  static int _profondeur(Object? racine) {
    var max = 0;
    final pile = <(Object?, int)>[(racine, 1)];
    while (pile.isNotEmpty) {
      final (noeud, d) = pile.removeLast();
      final enfants = switch (noeud) {
        Map() => noeud.values,
        List() => noeud,
        _ => null,
      };
      if (enfants == null) continue;
      if (d > max) max = d;
      if (max > profondeurJsonMax) return max;
      for (final e in enfants) {
        if (e is Map || e is List) pile.add((e, d + 1));
      }
    }
    return max;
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
        uuid: _identifiantSur(json['uuid'], 'un modèle'),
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

  factory ScoreEchange.fromJson(Map<String, dynamic> json) {
    final definition = json['definition'] is Map
        ? ScoreDefinition.fromJson(
            Map<String, dynamic>.from(json['definition'] as Map))
        : ScoreDefinition.empty;
    if (definition.sousChamps.length >
        FichierEchangeBilan.maxSousChampsParScore) {
      throw const FichierEchangeInvalideException(
          'Un score du fichier contient trop d\'éléments.');
    }
    return ScoreEchange(
      uuid: _identifiantSur(json['uuid'], 'un score'),
      nom: json['nom'] as String? ?? '',
      definition: definition,
    );
  }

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

  factory FondEchange.fromJson(Map<String, dynamic> json) {
    final image = json['image'] as String? ?? '';
    if (image.length > FichierEchangeBilan.maxCaracteresImage) {
      throw const FichierEchangeInvalideException(
          'Une image de fond du fichier est trop volumineuse.');
    }
    return FondEchange(
      uuid: _identifiantSur(json['uuid'], 'un fond'),
      nom: json['nom'] as String? ?? '',
      origine: json['origine'] as String? ?? 'importe',
      imageBase64: image,
      extension: extensionImageSure(json['extension'] as String?),
    );
  }

  static const _extensionsImage = {'.png', '.jpg', '.jpeg', '.webp', '.gif'};

  /// Extension d'image **autorisée** (`.png`, `.jpg`, `.jpeg`, `.webp`,
  /// `.gif`), en minuscules ; `.png` pour toute autre valeur. L'extension d'un
  /// fichier d'échange ne doit jamais servir à écrire un fichier d'un autre type
  /// ni contenir de séparateur.
  static String extensionImageSure(String? extension) {
    final e = (extension ?? '').toLowerCase();
    return _extensionsImage.contains(e) ? e : '.png';
  }

  /// Vrai si [octets] commencent par la signature d'un PNG, JPEG, GIF ou WebP.
  static bool octetsSontUneImage(List<int> octets) {
    bool commence(List<int> s, [int decalage = 0]) {
      if (octets.length < decalage + s.length) return false;
      for (var i = 0; i < s.length; i++) {
        if (octets[decalage + i] != s[i]) return false;
      }
      return true;
    }

    return commence(const [0x89, 0x50, 0x4E, 0x47, 0x0D, 0x0A, 0x1A, 0x0A]) ||
        commence(const [0xFF, 0xD8, 0xFF]) ||
        commence(const [0x47, 0x49, 0x46, 0x38, 0x37, 0x61]) || // GIF87a
        commence(const [0x47, 0x49, 0x46, 0x38, 0x39, 0x61]) || // GIF89a
        (commence(const [0x52, 0x49, 0x46, 0x46]) && // RIFF....WEBP
            commence(const [0x57, 0x45, 0x42, 0x50], 8));
  }

  /// Vrai si l'image embarquée a la signature d'un format d'image reconnu.
  /// Ne décode que les premiers octets du base64.
  bool get imageReconnue {
    if (imageBase64.length < 16) return false;
    try {
      return octetsSontUneImage(base64Decode(imageBase64.substring(0, 16)));
    } on FormatException {
      return false;
    }
  }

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

final _idSur = RegExp(r'^[A-Za-z0-9_-]{1,64}$');

/// Identifiant d'un élément du fichier : lettres, chiffres, `-` et `_`, 64
/// caractères au plus. Il sert de nom de fichier (fond de body chart) : aucun
/// séparateur, point ni `:` n'est admis, ce qui exclut `../` et les flux
/// alternatifs NTFS.
String _identifiantSur(Object? valeur, String quoi) {
  if (valeur is String && _idSur.hasMatch(valeur)) return valeur;
  throw FichierEchangeInvalideException('Identifiant invalide pour $quoi.');
}

/// Levée quand un fichier d'échange dépasse les limites ou contient un
/// identifiant ou une image refusés. Le message est affichable à l'utilisateur.
class FichierEchangeInvalideException implements Exception {
  const FichierEchangeInvalideException(this.message);

  final String message;

  @override
  String toString() => message;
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
