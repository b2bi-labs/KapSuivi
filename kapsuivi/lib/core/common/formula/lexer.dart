import 'formula_error.dart';
import 'token.dart';

/// Découpe une expression de formule en lexèmes ([Token]).
///
/// Reconnaît : nombres (entiers et décimaux), identifiants (`[A-Za-z_]\w*`),
/// opérateurs arithmétiques `+ - * /`, comparateurs `= != <> < <= > >=`,
/// parenthèses et virgules. Les mots-clés (`MOD`, `IF`, `MIN`, `MAX`, `AND`,
/// `OR`, `NOT`) sont lexés comme identifiants et distingués par le parser.
class Lexer {
  Lexer(this._src);

  final String _src;
  int _pos = 0;

  List<Token> tokenize() {
    final tokens = <Token>[];
    while (true) {
      final token = _next();
      tokens.add(token);
      if (token.type == TokenType.eof) break;
    }
    return tokens;
  }

  Token _next() {
    _skipWhitespace();
    if (_pos >= _src.length) {
      return Token(TokenType.eof, '', _pos);
    }

    final start = _pos;
    final c = _src[_pos];

    // Nombres : chiffres avec un point décimal optionnel.
    if (_isDigit(c)) {
      return _number(start);
    }

    // Identifiants / mots-clés.
    if (_isIdentStart(c)) {
      return _identifier(start);
    }

    // Opérateurs et séparateurs.
    switch (c) {
      case '+':
        _pos++;
        return Token(TokenType.plus, '+', start);
      case '-':
        _pos++;
        return Token(TokenType.minus, '-', start);
      case '*':
        _pos++;
        return Token(TokenType.star, '*', start);
      case '/':
        _pos++;
        return Token(TokenType.slash, '/', start);
      case '(':
        _pos++;
        return Token(TokenType.lparen, '(', start);
      case ')':
        _pos++;
        return Token(TokenType.rparen, ')', start);
      case ',':
        _pos++;
        return Token(TokenType.comma, ',', start);
      case '=':
        _pos++;
        return Token(TokenType.eq, '=', start);
      case '!':
        if (_peek(1) == '=') {
          _pos += 2;
          return Token(TokenType.neq, '!=', start);
        }
        throw FormulaException(FormulaError(
          FormulaErrorKind.syntax,
          "Caractère inattendu '!' (attendu '!=')",
          position: start,
        ));
      case '<':
        if (_peek(1) == '=') {
          _pos += 2;
          return Token(TokenType.lte, '<=', start);
        }
        if (_peek(1) == '>') {
          _pos += 2;
          return Token(TokenType.neq, '<>', start);
        }
        _pos++;
        return Token(TokenType.lt, '<', start);
      case '>':
        if (_peek(1) == '=') {
          _pos += 2;
          return Token(TokenType.gte, '>=', start);
        }
        _pos++;
        return Token(TokenType.gt, '>', start);
    }

    throw FormulaException(FormulaError(
      FormulaErrorKind.syntax,
      "Caractère inattendu '$c'",
      position: start,
    ));
  }

  Token _number(int start) {
    while (_pos < _src.length && _isDigit(_src[_pos])) {
      _pos++;
    }
    if (_pos < _src.length && _src[_pos] == '.') {
      _pos++;
      if (_pos >= _src.length || !_isDigit(_src[_pos])) {
        throw FormulaException(FormulaError(
          FormulaErrorKind.syntax,
          'Nombre décimal incomplet',
          position: start,
        ));
      }
      while (_pos < _src.length && _isDigit(_src[_pos])) {
        _pos++;
      }
    }
    final lexeme = _src.substring(start, _pos);
    return Token(TokenType.number, lexeme, start,
        number: double.parse(lexeme));
  }

  Token _identifier(int start) {
    while (_pos < _src.length && _isIdentPart(_src[_pos])) {
      _pos++;
    }
    final lexeme = _src.substring(start, _pos);
    return Token(TokenType.identifier, lexeme, start);
  }

  void _skipWhitespace() {
    while (_pos < _src.length) {
      final c = _src[_pos];
      if (c == ' ' || c == '\t' || c == '\n' || c == '\r') {
        _pos++;
      } else {
        break;
      }
    }
  }

  String? _peek(int offset) {
    final i = _pos + offset;
    return i < _src.length ? _src[i] : null;
  }

  static bool _isDigit(String c) => c.codeUnitAt(0) >= 0x30 && c.codeUnitAt(0) <= 0x39;

  static bool _isIdentStart(String c) {
    final u = c.codeUnitAt(0);
    return (u >= 0x41 && u <= 0x5A) || // A-Z
        (u >= 0x61 && u <= 0x7A) || // a-z
        c == '_';
  }

  static bool _isIdentPart(String c) => _isIdentStart(c) || _isDigit(c);
}
