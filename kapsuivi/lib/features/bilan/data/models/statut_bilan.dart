/// Statut **manuel** d'un bilan réalisé (R7.4, R7.5). Aucune transition
/// automatique en v1 : le kiné le change à la main.
///
/// Dart pur (la couleur est un entier ARGB, convertie en `Color` par
/// l'interface). Le [code] est la valeur stockée dans `bilans.statut`.
enum StatutBilan {
  aCompleter('a_completer', 'À compléter', 0xFFFB8C00),
  aFinaliser('a_finaliser', 'À finaliser', 0xFF1E88E5),
  aEnvoyer('a_envoyer', 'À envoyer', 0xFF8E24AA),
  aJour('a_jour', 'À jour', 0xFF43A047);

  const StatutBilan(this.code, this.libelle, this.couleur);

  /// Valeur stockée en base.
  final String code;
  final String libelle;

  /// Couleur ARGB (le statut est signalé par la couleur **et** le texte).
  final int couleur;

  /// Statut d'un bilan créé (R7.4).
  static const StatutBilan initial = aCompleter;

  /// Lecture tolérante : un code inconnu ou absent donne « À compléter ».
  static StatutBilan fromCode(String? code) {
    for (final s in values) {
      if (s.code == code) return s;
    }
    return initial;
  }
}
