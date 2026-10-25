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
