import 'dart:convert';

/// Valeur saisie d'un champ dans un bilan (design §10.4). Dart pur.
///
/// Classe scellée qui traduit une valeur vers `(typeValeur, valeurNum,
/// valeurData)` (stockage hybride, design §8.1) et inversement. `valeurData`
/// est **toujours un objet JSON** (extensible) ; `typeValeur` désigne la
/// **famille de stockage** :
///
/// | `typeValeur`    | champs                         | `valeurNum`      | `valeurData`                         |
/// |-----------------|--------------------------------|------------------|--------------------------------------|
/// | `num`           | mesure, échelle                | la valeur        | `{precision}` si saisie              |
/// | `texte`         | texte court, texte long        | —                | `{texte}`                            |
/// | `choix`         | choix unique, liste déroulante | —                | `{option, precision?, texte?}`       |
/// | `choixMultiple` | choix multiple                 | —                | `{options:[{option, precision?}]}`   |
/// | `medias`        | photo, vidéo                   | —                | `{medias:[{id, ext}]}`               |
/// | `bodyChart`     | body chart                     | —                | `{fondUuid?, annotation?}`           |
/// | `score`         | score                          | — (jamais)       | `{version, saisie, resultats, …}`    |
///
/// Règles :
///  - les options d'un choix sont référencées par **index** (les options d'une
///    lignée sont immuables, design §3) ;
///  - **absence de ligne = non renseigné** : une valeur [estVide] n'est jamais
///    écrite et efface la ligne existante ;
///  - **lecture tolérante** : une famille inconnue ou un JSON invalide donne
///    `null` (champ vide), jamais une exception.
sealed class ValeurChamp {
  const ValeurChamp();

  /// Famille de stockage (colonne `type_valeur`).
  String get typeValeur;

  /// Projection requêtable des valeurs chiffrées uniques (colonne
  /// `valeur_num`), sinon null.
  double? get valeurNum => null;

  /// Contenu JSON (colonne `valeur_data`), ou null s'il n'y a rien à stocker.
  Map<String, Object?>? get donnees;

  /// Rien à stocker : la ligne doit être absente (non renseigné).
  bool get estVide;

  /// Valeur sérialisée pour la base.
  StockageValeur get stockage => StockageValeur(
        typeValeur: typeValeur,
        valeurNum: valeurNum,
        valeurData: donnees == null ? null : jsonEncode(donnees),
      );

  /// Reconstruit une valeur depuis les colonnes stockées. Retourne null (champ
  /// vide) si la famille est inconnue ou si le JSON est invalide.
  static ValeurChamp? depuis({
    required String typeValeur,
    double? valeurNum,
    String? valeurData,
  }) {
    try {
      final data = _decoder(valeurData);
      final valeur = switch (typeValeur) {
        'num' => ValeurNombre(valeurNum,
            precision: data == null ? null : _texteOuNull(data['precision'])),
        'texte' => ValeurTexte(_texteOuNull(data?['texte']) ?? ''),
        'choix' => data?['option'] is num
            ? ValeurChoix(
                option: (data!['option'] as num).toInt(),
                precision: _texteOuNull(data['precision']),
                texte: _texteOuNull(data['texte']),
              )
            : null,
        'choixMultiple' => ValeurChoixMultiple([
            for (final o in (data?['options'] as List? ?? const []))
              if (o is Map && o['option'] is num)
                OptionCochee((o['option'] as num).toInt(),
                    precision: _texteOuNull(o['precision'])),
          ]),
        'medias' => ValeurMedias([
            for (final m in (data?['medias'] as List? ?? const []))
              if (m is Map && m['id'] is String)
                MediaRef(m['id'] as String, (m['ext'] as String?) ?? ''),
          ]),
        'bodyChart' => ValeurBodyChart(
            fondUuid: _texteOuNull(data?['fondUuid']),
            annotation: data?['annotation'] is Map
                ? Map<String, Object?>.from(data!['annotation'] as Map)
                : null,
          ),
        'score' => data == null ? null : ValeurScore.depuisJson(data),
        _ => null,
      };
      return valeur;
    } catch (_) {
      return null;
    }
  }

  @override
  bool operator ==(Object other) =>
      other is ValeurChamp &&
      other.typeValeur == typeValeur &&
      other.valeurNum == valeurNum &&
      jsonEncode(other.donnees) == jsonEncode(donnees);

  @override
  int get hashCode =>
      Object.hash(typeValeur, valeurNum, jsonEncode(donnees));
}

/// Valeur sérialisée telle qu'écrite dans `bilan_valeurs` / `suivi_valeurs`.
class StockageValeur {
  const StockageValeur({
    required this.typeValeur,
    this.valeurNum,
    this.valeurData,
  });

  final String typeValeur;
  final double? valeurNum;
  final String? valeurData;
}

// ── Nombre : mesure, échelle ────────────────────────────────────────────────

/// Mesure ou échelle : la valeur dans `valeurNum` (requêtable pour le suivi),
/// plus une précision facultative (échelle, R3.24b).
class ValeurNombre extends ValeurChamp {
  const ValeurNombre(this.valeur, {this.precision});

  final double? valeur;
  final String? precision;

  bool get _aPrecision => precision != null && precision!.trim().isNotEmpty;

  @override
  String get typeValeur => 'num';

  @override
  double? get valeurNum => valeur;

  @override
  Map<String, Object?>? get donnees =>
      _aPrecision ? {'precision': precision} : null;

  @override
  bool get estVide => valeur == null && !_aPrecision;
}

// ── Texte ───────────────────────────────────────────────────────────────────

class ValeurTexte extends ValeurChamp {
  const ValeurTexte(this.texte);

  final String texte;

  @override
  String get typeValeur => 'texte';

  @override
  Map<String, Object?>? get donnees => {'texte': texte};

  /// Vide après `trim`.
  @override
  bool get estVide => texte.trim().isEmpty;
}

// ── Choix ───────────────────────────────────────────────────────────────────

/// Choix unique ou liste déroulante. [texte] : texte édité d'une liste à
/// `texteEditable` (R3.8).
class ValeurChoix extends ValeurChamp {
  const ValeurChoix({this.option, this.precision, this.texte});

  final int? option;
  final String? precision;
  final String? texte;

  @override
  String get typeValeur => 'choix';

  @override
  Map<String, Object?>? get donnees => option == null
      ? null
      : {
          'option': option,
          if (precision != null && precision!.trim().isNotEmpty)
            'precision': precision,
          if (texte != null && texte!.isNotEmpty) 'texte': texte,
        };

  @override
  bool get estVide => option == null;
}

/// Une option cochée d'un choix multiple, avec sa précision éventuelle.
class OptionCochee {
  const OptionCochee(this.option, {this.precision});

  final int option;
  final String? precision;

  Map<String, Object?> toJson() => {
        'option': option,
        if (precision != null && precision!.trim().isNotEmpty)
          'precision': precision,
      };
}

class ValeurChoixMultiple extends ValeurChamp {
  ValeurChoixMultiple(List<OptionCochee> options)
      : options = List.unmodifiable(
            [...options]..sort((a, b) => a.option.compareTo(b.option)));

  /// Options cochées, **triées par index**.
  final List<OptionCochee> options;

  @override
  String get typeValeur => 'choixMultiple';

  @override
  Map<String, Object?>? get donnees =>
      options.isEmpty ? null : {'options': [for (final o in options) o.toJson()]};

  @override
  bool get estVide => options.isEmpty;
}

// ── Médias ──────────────────────────────────────────────────────────────────

/// Référence à un média chiffré ; le chemin se reconstruit
/// (`bilans/<bilanUuid>/<id>`, design §10.9).
class MediaRef {
  const MediaRef(this.id, this.ext);

  final String id;
  final String ext;

  Map<String, Object?> toJson() => {'id': id, 'ext': ext};
}

class ValeurMedias extends ValeurChamp {
  const ValeurMedias(this.medias);

  /// Dans l'ordre d'ajout.
  final List<MediaRef> medias;

  @override
  String get typeValeur => 'medias';

  @override
  Map<String, Object?>? get donnees =>
      medias.isEmpty ? null : {'medias': [for (final m in medias) m.toJson()]};

  @override
  bool get estVide => medias.isEmpty;
}

// ── Body chart ──────────────────────────────────────────────────────────────

/// Body chart : fond surchargé (seulement s'il diffère du défaut du champ) et
/// calque d'annotation vectoriel (JSON, voir `AnnotationBodyChart` en 7.6).
class ValeurBodyChart extends ValeurChamp {
  const ValeurBodyChart({this.fondUuid, this.annotation});

  final String? fondUuid;
  final Map<String, Object?>? annotation;

  @override
  String get typeValeur => 'bodyChart';

  @override
  Map<String, Object?>? get donnees => estVide
      ? null
      : {
          if (fondUuid != null) 'fondUuid': fondUuid,
          if (annotation != null) 'annotation': annotation,
        };

  @override
  bool get estVide => fondUuid == null && annotation == null;
}

// ── Score ───────────────────────────────────────────────────────────────────

/// Interprétation retenue d'un score : texte et couleur proposés, éventuellement
/// modifiés par le kiné (R4.13, R3.54).
class InterpretationRealisee {
  const InterpretationRealisee({
    required this.texte,
    this.couleur,
    this.modifiee = false,
  });

  final String texte;

  /// Couleur ARGB de la proposition (conservée si le texte est modifié).
  final int? couleur;

  /// Vrai quand le kiné a modifié le texte : texte et couleur cessent alors de
  /// suivre la proposition recalculée.
  final bool modifiee;

  Map<String, Object?> toJson() => {
        'texte': texte,
        'couleur': couleur,
        'modifiee': modifiee,
      };

  factory InterpretationRealisee.fromJson(Map json) => InterpretationRealisee(
        texte: (json['texte'] as String?) ?? '',
        couleur: (json['couleur'] as num?)?.toInt(),
        modifiee: json['modifiee'] == true,
      );
}

/// Score réalisé : saisie, résultats **stockés** (la page ne recalcule pas : un
/// bilan ancien se relit à l'identique même si le moteur évolue), interprétation
/// et commentaire libre. `valeurNum` reste null (design §10.10).
class ValeurScore extends ValeurChamp {
  const ValeurScore({
    this.saisie = const {},
    this.resultats = const {},
    this.interpretation,
    this.commentaire = '',
  });

  /// Réponses par identifiant de question (`q…`) : nombre (mesure), liste
  /// triée d'index (cases), entier (radio).
  final Map<String, Object?> saisie;

  /// Résultat calculé par identifiant (`r…`) ; null si la formule a échoué.
  final Map<String, double?> resultats;

  final InterpretationRealisee? interpretation;
  final String commentaire;

  static const int formatVersion = 1;

  @override
  String get typeValeur => 'score';

  @override
  Map<String, Object?>? get donnees => estVide
      ? null
      : {
          'version': formatVersion,
          'saisie': saisie,
          'resultats': resultats,
          if (interpretation != null) 'interpretation': interpretation!.toJson(),
          if (commentaire.trim().isNotEmpty) 'commentaire': commentaire,
        };

  /// Sans saisie, sans commentaire et sans interprétation modifiée.
  @override
  bool get estVide =>
      saisie.isEmpty &&
      commentaire.trim().isEmpty &&
      !(interpretation?.modifiee ?? false);

  factory ValeurScore.depuisJson(Map<String, Object?> json) {
    final resultats = <String, double?>{};
    final brut = json['resultats'];
    if (brut is Map) {
      brut.forEach((k, v) => resultats['$k'] = (v as num?)?.toDouble());
    }
    return ValeurScore(
      saisie: json['saisie'] is Map
          ? Map<String, Object?>.from(json['saisie'] as Map)
          : const {},
      resultats: resultats,
      interpretation: json['interpretation'] is Map
          ? InterpretationRealisee.fromJson(json['interpretation'] as Map)
          : null,
      commentaire: (json['commentaire'] as String?) ?? '',
    );
  }
}

// ── Utilitaires ─────────────────────────────────────────────────────────────

Map<String, Object?>? _decoder(String? source) {
  if (source == null || source.trim().isEmpty) return null;
  final json = jsonDecode(source);
  return json is Map ? Map<String, Object?>.from(json) : null;
}

String? _texteOuNull(Object? v) => v is String && v.isNotEmpty ? v : null;
