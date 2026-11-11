import 'dart:convert';

import 'score_definition.dart';
import 'template_definition.dart' show ChampModele, TypeChamp;

/// **Définition d'une lignée de champ** (design §10.3) : lecture d'une ligne de
/// `traitement_champs_bilan`. Dart pur.
///
/// La définition (libellé, type, params de rendu) est **immuable** et commune à
/// toute la lignée, à travers les copies successives de bilan (design §3). Seuls
/// `suivi` et `memo` peuvent changer : ils vivent au niveau du traitement
/// (design §4, §10.5).
class DefinitionChamp {
  const DefinitionChamp({
    required this.ligneeUuid,
    required this.type,
    this.libelle = '',
    this.params = const {},
    this.suivi = false,
    this.memo = false,
    this.scoreFige,
  });

  final String ligneeUuid;

  /// Type du champ ; stocké par son nom (`TypeChamp.name`, ex. `texteCourt`,
  /// `bodyChart`, `choixUnique`).
  final TypeChamp type;

  /// Libellé hérité du modèle ; `''` pour un champ en case de tableau (R2.37).
  final String libelle;

  /// **JSON complet** de `ChampModele.params` (options, bornes, plages,
  /// compact, précision, `scoreUuid`, `fondUuid` par défaut…).
  final Map<String, Object?> params;

  final bool suivi;
  final bool memo;

  /// Si `type == score` : copie **figée** de la définition du score à la
  /// naissance de la lignée (gel au niveau lignée, design §9.4). Null si le
  /// score était introuvable à l'instanciation : le champ affiche alors
  /// « Score indisponible » et n'est pas saisissable.
  final ScoreDefinition? scoreFige;

  /// Unité (copie de `params['unite']`, lecture directe de l'indicateur, R9.2).
  String? get unite {
    final u = params['unite'];
    return u is String && u.trim().isNotEmpty ? u : null;
  }

  /// Score d'origine en librairie (traçabilité).
  String? get scoreUuid =>
      type == TypeChamp.score ? params['scoreUuid'] as String? : null;

  /// Reconstruit un [ChampModele] (uuid = `ligneeUuid`) : tous les accesseurs
  /// de params (`options`, `echelleMin`, `compact`, `precision`…) et tous les
  /// widgets de rendu existants sont ainsi réutilisés sans second analyseur.
  ChampModele get champ => ChampModele(
        uuid: ligneeUuid,
        type: type,
        libelle: libelle,
        params: params,
      );

  DefinitionChamp copyWith({bool? suivi, bool? memo}) => DefinitionChamp(
        ligneeUuid: ligneeUuid,
        type: type,
        libelle: libelle,
        params: params,
        suivi: suivi ?? this.suivi,
        memo: memo ?? this.memo,
        scoreFige: scoreFige,
      );

  // ── Représentation stockée ────────────────────────────────────────────────

  String get typeStocke => type.name;

  String get paramsStockes => jsonEncode(params);

  String? get scoreFigeStocke => scoreFige?.encode();

  /// Lecture tolérante du type stocké ; null si le nom est inconnu.
  static TypeChamp? typeDepuisNom(String? nom) {
    for (final t in TypeChamp.values) {
      if (t.name == nom) return t;
    }
    return null;
  }

  /// Décode `params_rendu` ; un JSON absent ou invalide donne une map vide.
  static Map<String, Object?> decoderParams(String? source) {
    if (source == null || source.trim().isEmpty) return const {};
    try {
      final json = jsonDecode(source);
      return json is Map ? Map<String, Object?>.from(json) : const {};
    } catch (_) {
      return const {};
    }
  }

  /// Décode `definition_score_figee` ; null si absente ou invalide.
  static ScoreDefinition? decoderScoreFige(String? source) {
    if (source == null || source.trim().isEmpty) return null;
    try {
      return ScoreDefinition.decode(source);
    } catch (_) {
      return null;
    }
  }
}
