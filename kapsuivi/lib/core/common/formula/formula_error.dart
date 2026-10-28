/// Catégories d'erreurs du moteur de formules de score (R4.9).
///
/// - [syntax] : expression mal formée (détectable à l'édition).
/// - [unknownReference] : référence à un sous-champ non défini.
/// - [evaluation] : erreur produite à l'évaluation (division/MOD par zéro,
///   argument non numérique, etc.).
enum FormulaErrorKind { syntax, unknownReference, evaluation }

/// Erreur structurée du moteur de formules. Jamais levée vers l'UI sous forme
/// d'exception non gérée : elle est transportée dans un [FormulaResult] ou une
/// [FormulaCheck] pour un signalement propre (R4.9 — « sans planter »).
class FormulaError {
  const FormulaError(this.kind, this.message, {this.position});

  final FormulaErrorKind kind;
  final String message;

  /// Position (index de caractère) dans l'expression source, si connue.
  final int? position;

  @override
  String toString() {
    final at = position != null ? ' (pos $position)' : '';
    return 'FormulaError[${kind.name}]: $message$at';
  }
}

/// Exception interne utilisée pendant le lexing/parsing/évaluation. Convertie en
/// [FormulaError] à la frontière publique du moteur ; ne traverse jamais l'API.
class FormulaException implements Exception {
  const FormulaException(this.error);
  final FormulaError error;

  @override
  String toString() => error.toString();
}
