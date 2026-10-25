import 'package:flutter/services.dart';

/// Validateur du NIR (Numéro de Sécurité Sociale français / INS).
///
/// Format : 15 chiffres — 13 chiffres de base + 2 chiffres de clé.
/// Algorithme : clé = 97 - (numéro_13_chiffres mod 97)
/// Cas particuliers Corse : 2A → 19, 2B → 18 avant le calcul.
class InsValidator {
  InsValidator._();

  static const int _nirLength = 15;

  /// Retourne null si valide, sinon un message d'erreur.
  static String? validate(String? value) {
    if (value == null || value.isEmpty) return null; // champ optionnel

    final cleaned = value.replaceAll(RegExp(r'[\s\-\.]'), '');

    if (cleaned.length != _nirLength) {
      return 'Le NIR doit contenir 15 chiffres';
    }

    // Remplace 2A→19 et 2B→18 pour la Corse
    final normalized = cleaned
        .toUpperCase()
        .replaceAll('2A', '19')
        .replaceAll('2B', '18');

    if (!RegExp(r'^\d{15}$').hasMatch(normalized)) {
      return 'Format invalide (chiffres uniquement, sauf 2A/2B pour la Corse)';
    }

    final base = int.parse(normalized.substring(0, 13));
    final cle = int.parse(normalized.substring(13, 15));
    final expected = 97 - (base % 97);

    if (cle != expected) {
      return 'Clé NIR incorrecte (attendu : ${expected.toString().padLeft(2, '0')})';
    }

    return null;
  }

  /// Formate le NIR en groupes lisibles : X XX XX XX XXX XXX XX
  /// (découpage 1-2-2-2-3-3-2 = 15 caractères).
  static String format(String raw) {
    final c = raw.replaceAll(RegExp(r'[\s\-\.]'), '');
    if (c.length != _nirLength) return raw;
    return '${c.substring(0, 1)} ${c.substring(1, 3)} ${c.substring(3, 5)} '
        '${c.substring(5, 7)} ${c.substring(7, 10)} ${c.substring(10, 13)} '
        '${c.substring(13, 15)}';
  }

  /// Sexe déduit depuis le NIR (1 = homme, 2 = femme).
  static String? sexeFromNir(String nir) {
    final c = nir.replaceAll(RegExp(r'[\s\-\.]'), '');
    if (c.isEmpty) return null;
    if (c[0] == '1') return 'M';
    if (c[0] == '2') return 'F';
    return null;
  }

  /// Retire les séparateurs pour obtenir le NIR brut (chiffres + 2A/2B).
  static String clean(String value) =>
      value.replaceAll(RegExp(r'[\s\-\.]'), '').toUpperCase();
}

/// Formatte automatiquement la saisie du NIR en groupes X XX XX XX XXX XXX XX.
/// Accepte les chiffres et les lettres A/B (département Corse 2A/2B).
class NirInputFormatter extends TextInputFormatter {
  /// Positions (dans la chaîne brute) après lesquelles insérer un espace.
  static const _groupBoundaries = {1, 3, 5, 7, 10, 13};

  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    // Nettoie : chiffres + A/B uniquement, en majuscules, max 15 caractères.
    var raw = newValue.text
        .toUpperCase()
        .replaceAll(RegExp(r'[^0-9AB]'), '');
    if (raw.length > 15) {
      return oldValue;
    }

    final buffer = StringBuffer();
    for (var i = 0; i < raw.length; i++) {
      if (_groupBoundaries.contains(i)) buffer.write(' ');
      buffer.write(raw[i]);
    }

    final result = buffer.toString();
    return TextEditingValue(
      text: result,
      selection: TextSelection.collapsed(offset: result.length),
    );
  }
}
