import 'package:flutter/services.dart';

/// Formatte automatiquement la saisie en JJ/MM/AAAA.
/// L'utilisateur tape des chiffres, les slashes s'ajoutent automatiquement.
class DateInputFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    final text = newValue.text.replaceAll('/', '');

    if (text.length > 8) {
      return oldValue; // max 8 chiffres
    }

    final buffer = StringBuffer();
    for (var i = 0; i < text.length; i++) {
      if (i == 2 || i == 4) buffer.write('/');
      buffer.write(text[i]);
    }

    final result = buffer.toString();
    return TextEditingValue(
      text: result,
      selection: TextSelection.collapsed(offset: result.length),
    );
  }

  /// Parse une chaîne JJ/MM/AAAA en DateTime, retourne null si invalide.
  static DateTime? parse(String value) {
    final parts = value.split('/');
    if (parts.length != 3) return null;
    final day = int.tryParse(parts[0]);
    final month = int.tryParse(parts[1]);
    final year = int.tryParse(parts[2]);
    if (day == null || month == null || year == null) return null;
    if (year < 1900 || year > DateTime.now().year) return null;
    if (month < 1 || month > 12) return null;
    if (day < 1 || day > 31) return null;
    try {
      final date = DateTime(year, month, day);
      // Vérifie que le jour est valide (ex: 31/02 → invalide)
      if (date.day != day || date.month != month) return null;
      if (date.isAfter(DateTime.now())) return null;
      return date;
    } catch (_) {
      return null;
    }
  }

  /// Formate un DateTime en JJ/MM/AAAA.
  static String format(DateTime date) =>
      '${date.day.toString().padLeft(2, '0')}/'
      '${date.month.toString().padLeft(2, '0')}/'
      '${date.year}';

  /// Validateur pour TextFormField.
  static String? validator(String? value) {
    if (value == null || value.isEmpty) return null;
    if (value.length < 10) return 'Format : JJ/MM/AAAA';
    if (parse(value) == null) return 'Date invalide';
    return null;
  }
}
