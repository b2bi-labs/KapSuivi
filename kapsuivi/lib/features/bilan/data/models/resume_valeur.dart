import 'definition_champ.dart';
import 'echelle_definition.dart';
import 'template_definition.dart' show TypeChamp;
import 'valeur_champ.dart';

/// Affichage d'un nombre sans `.0` final : `12`, `12.5`.
String nombreCourt(double v) =>
    v == v.truncateToDouble() ? v.toInt().toString() : v.toString();

/// Résumé d'une valeur de champ en **une chaîne lisible** (carte Bilan mémo,
/// événements du fil de suivi). Dart pur ; pas de mise en forme riche : le
/// détail se lit dans le bilan.
///
/// - texte : le texte tel quel ;
/// - mesure : `12,5 cm` (la précision à la suite, `— au repos`) ;
/// - échelle : `7 / 10` n'est pas répété : valeur, unité, libellé de plage ;
/// - choix : libellé de l'option (texte édité d'une liste si présent) ;
/// - choix multiple : libellés séparés par des virgules ;
/// - photos : `3 photos` ; body chart : `Body chart annoté` ;
/// - score : premier résultat formaté, puis l'interprétation.
String resumeValeur(DefinitionChamp d, ValeurChamp v) {
  final champ = d.champ;
  String avecPrecision(String base, String? precision) {
    final p = (precision ?? '').trim();
    if (p.isEmpty) return base;
    return base.isEmpty ? p : '$base — $p';
  }

  String libelleOption(int i) {
    final options = champ.options;
    return i >= 0 && i < options.length ? options[i].libelle : 'Option ${i + 1}';
  }

  switch (v) {
    case ValeurTexte(:final texte):
      return texte.trim();
    case ValeurNombre(:final valeur, :final precision):
      if (valeur == null) return avecPrecision('', precision);
      final unite = d.unite;
      var base = '${nombreCourt(valeur)}${unite == null ? '' : ' $unite'}';
      if (d.type == TypeChamp.echelle) {
        final plage = EchelleOps.plageDe(champ.echellePlages, valeur);
        final lib = plage?.libelle;
        if (lib != null && lib.isNotEmpty) base = '$base · $lib';
      }
      return avecPrecision(base, precision);
    case ValeurChoix(:final option, :final precision, :final texte):
      final base = (texte != null && texte.trim().isNotEmpty)
          ? texte.trim()
          : (option == null ? '' : libelleOption(option));
      return avecPrecision(base, precision);
    case ValeurChoixMultiple(:final options):
      return options
          .map((o) => avecPrecision(libelleOption(o.option), o.precision))
          .join(', ');
    case ValeurMedias(:final medias):
      final n = medias.length;
      final genre = d.type == TypeChamp.video ? 'vidéo' : 'photo';
      return '$n $genre${n > 1 ? 's' : ''}';
    case ValeurBodyChart(:final annotation):
      return annotation == null ? 'Body chart' : 'Body chart annoté';
    case ValeurScore():
      final score = d.scoreFige;
      final parties = <String>[];
      if (score != null) {
        for (final r in score.resultats) {
          final valeur = v.resultats[r.id];
          if (valeur == null) continue;
          final lib = r.libelle.isEmpty ? '' : '${r.libelle} : ';
          parties.add('$lib${r.formater(valeur)}');
          break; // le premier résultat suffit pour un résumé
        }
      }
      final interp = v.interpretation?.texte.trim() ?? '';
      if (interp.isNotEmpty) parties.add(interp);
      return parties.isEmpty ? 'Score renseigné' : parties.join(' · ');
  }
}
