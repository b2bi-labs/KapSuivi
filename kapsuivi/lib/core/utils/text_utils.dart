import 'package:flutter/services.dart';

/// Utilitaires de normalisation de texte.
class TextUtils {
  TextUtils._();

  /// Met un prénom en casse « Title Case » : première lettre de chaque mot en
  /// majuscule, le reste en minuscules. Gère les séparateurs espace, tiret et
  /// apostrophe (ex. "jean-pierre" → "Jean-Pierre", "o'connor" → "O'Connor").
  static String toNameCase(String input) {
    if (input.isEmpty) return input;

    final buffer = StringBuffer();
    var capitalizeNext = true;
    for (final rune in input.runes) {
      final ch = String.fromCharCode(rune);
      if (ch == ' ' || ch == '-' || ch == "'") {
        buffer.write(ch);
        capitalizeNext = true;
      } else if (capitalizeNext) {
        buffer.write(ch.toUpperCase());
        capitalizeNext = false;
      } else {
        buffer.write(ch.toLowerCase());
      }
    }
    return buffer.toString();
  }

  static const _accents = {
    'à': 'a', 'â': 'a', 'ä': 'a', 'á': 'a', 'ã': 'a', 'å': 'a',
    'ç': 'c',
    'é': 'e', 'è': 'e', 'ê': 'e', 'ë': 'e',
    'î': 'i', 'ï': 'i', 'í': 'i', 'ì': 'i',
    'ô': 'o', 'ö': 'o', 'ó': 'o', 'ò': 'o', 'õ': 'o',
    'ù': 'u', 'û': 'u', 'ü': 'u', 'ú': 'u',
    'ÿ': 'y', 'ñ': 'n', 'œ': 'oe', 'æ': 'ae',
  };

  /// Forme normalisée pour la recherche : minuscules, sans accents, espaces
  /// réduits (« Épaule  Droite » → « epaule droite »).
  static String normaliserRecherche(String input) {
    final buffer = StringBuffer();
    for (final rune in input.toLowerCase().runes) {
      final ch = String.fromCharCode(rune);
      buffer.write(_accents[ch] ?? ch);
    }
    return buffer.toString().trim().replaceAll(RegExp(r'\s+'), ' ');
  }

  /// Vrai si [texte] contient [requete] (insensible à la casse et aux accents).
  /// Une requête vide correspond à tout.
  static bool correspond(String texte, String requete) {
    final q = normaliserRecherche(requete);
    return q.isEmpty || normaliserRecherche(texte).contains(q);
  }
}

/// Force le texte saisi en majuscules (ex. champ Nom).
class UpperCaseTextFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
      TextEditingValue oldValue, TextEditingValue newValue) {
    return TextEditingValue(
      text: newValue.text.toUpperCase(),
      selection: newValue.selection,
    );
  }
}

/// Formate le texte saisi en Title Case en direct (ex. champ Prénom).
/// Conserve la position du curseur en fin de texte.
class NameCaseTextFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
      TextEditingValue oldValue, TextEditingValue newValue) {
    final formatted = TextUtils.toNameCase(newValue.text);
    // Si rien ne change (hors casse), préserve la sélection d'origine.
    return TextEditingValue(
      text: formatted,
      selection: TextSelection.collapsed(offset: formatted.length),
    );
  }
}
