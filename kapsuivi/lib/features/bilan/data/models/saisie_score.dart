import 'score_definition.dart';
import 'valeur_champ.dart';

/// Passage entre la saisie d'un score **en mémoire** (format de
/// `QuestionField` / `ScoreDefinition.evaluer` : `double`, `Set<int>`, `int`)
/// et son format **JSON stocké** dans `ValeurScore.saisie` (nombre, liste triée
/// d'index, entier) — design §10.10. Dart pur.

/// Saisie prête à être stockée en JSON : `Set<int>` devient une liste triée.
/// Les valeurs absentes ou vides ne sont pas écrites (question non renseignée).
Map<String, Object?> saisieVersJson(
    ScoreDefinition def, Map<String, Object?> saisie) {
  final json = <String, Object?>{};
  for (final q in def.questions) {
    final v = saisie[q.id];
    switch (q.type) {
      case TypeSousChamp.mesure:
        if (v is num && v.isFinite) json[q.id] = v.toDouble();
      case TypeSousChamp.cases:
        if (v is Set && v.isNotEmpty) {
          json[q.id] = ([for (final i in v) i as int]..sort());
        }
      case TypeSousChamp.radio:
        if (v is int) json[q.id] = v;
      case TypeSousChamp.texte:
      case TypeSousChamp.resultat:
        break;
    }
  }
  return json;
}

/// Saisie en mémoire reconstruite depuis le JSON stocké. Lecture tolérante :
/// une réponse de mauvais type ou d'une question disparue est ignorée.
Map<String, Object?> saisieDepuisJson(
    ScoreDefinition def, Map<String, Object?> json) {
  final saisie = <String, Object?>{};
  for (final q in def.questions) {
    final v = json[q.id];
    switch (q.type) {
      case TypeSousChamp.mesure:
        if (v is num && v.isFinite) saisie[q.id] = v.toDouble();
      case TypeSousChamp.cases:
        if (v is List) {
          final index = {
            for (final i in v)
              if (i is num) i.toInt(),
          };
          if (index.isNotEmpty) saisie[q.id] = index;
        }
      case TypeSousChamp.radio:
        if (v is num) saisie[q.id] = v.toInt();
      case TypeSousChamp.texte:
      case TypeSousChamp.resultat:
        break;
    }
  }
  return saisie;
}

/// Valeur de score à stocker pour une [saisie] en mémoire : résultats calculés
/// (`null` si la formule échoue) et interprétation.
///
/// Tant que l'interprétation du [precedent] n'a pas été modifiée par le kiné,
/// elle **suit la proposition** recalculée ; une fois modifiée, elle est
/// conservée telle quelle (texte et couleur). Le commentaire du [precedent]
/// est reporté. Sans aucune réponse, rien n'est calculé : pas de résultats,
/// pas de proposition d'interprétation.
ValeurScore valeurScoreDepuisSaisie(
  ScoreDefinition def,
  Map<String, Object?> saisie, {
  ValeurScore? precedent,
}) {
  final json = saisieVersJson(def, saisie);
  final modifiee = precedent?.interpretation?.modifiee ?? false;
  final conservee = modifiee ? precedent!.interpretation : null;
  if (json.isEmpty) {
    return ValeurScore(
      interpretation: conservee,
      commentaire: precedent?.commentaire ?? '',
    );
  }
  final eval = def.evaluer(saisie);
  return ValeurScore(
    saisie: json,
    resultats: {
      for (final e in eval.resultats.entries)
        e.key: e.value.isSuccess ? e.value.value : null,
    },
    interpretation: conservee ??
        (eval.estInterprete
            ? InterpretationRealisee(texte: eval.texte!, couleur: eval.couleur)
            : null),
    commentaire: precedent?.commentaire ?? '',
  );
}

/// Proposition d'interprétation pour la saisie stockée de [valeur] (action
/// « Rétablir la proposition »).
InterpretationRealisee? propositionInterpretation(
    ScoreDefinition def, ValeurScore valeur) {
  final saisie = saisieDepuisJson(def, valeur.saisie);
  if (saisie.isEmpty) return null;
  final eval = def.evaluer(saisie);
  return eval.estInterprete
      ? InterpretationRealisee(texte: eval.texte!, couleur: eval.couleur)
      : null;
}
