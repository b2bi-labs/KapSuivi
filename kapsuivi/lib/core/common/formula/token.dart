/// Types de lexèmes reconnus par le lexer de formules.
enum TokenType {
  number, // littéral numérique (3, 3.14)
  identifier, // référence de sous-champ OU nom de fonction/mot-clé
  plus, // +
  minus, // -
  star, // *
  slash, // /
  eq, // =
  neq, // != ou <>
  lt, // <
  lte, // <=
  gt, // >
  gte, // >=
  lparen, // (
  rparen, // )
  comma, // ,
  eof,
}

/// Un lexème produit par le lexer, avec sa position source (pour les erreurs).
class Token {
  const Token(this.type, this.lexeme, this.position, {this.number});

  final TokenType type;
  final String lexeme;
  final int position;

  /// Valeur numérique pré-parsée si [type] == [TokenType.number].
  final double? number;

  @override
  String toString() => '$type("$lexeme")@$position';
}
