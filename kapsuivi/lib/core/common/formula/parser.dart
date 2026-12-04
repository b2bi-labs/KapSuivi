import 'ast.dart';
import 'formula_error.dart';
import 'lexer.dart';
import 'token.dart';

/// Parseur à descente récursive produisant un [Expr] à partir des lexèmes.
///
/// Précédences (faible → forte) :
///   OR  <  AND  <  comparaisons (= != < <= > >=)  <  + -  <  * / MOD
///   <  unaire (- , NOT)  <  primaire (nombre, référence, fonction, parenthèses)
///
/// Les mots-clés `MOD`, `IF`, `MIN`, `MAX`, `AND`, `OR`, `NOT` sont lexés comme
/// identifiants et reconnus ici (insensibles à la casse).
class Parser {
  Parser(this._tokens);

  final List<Token> _tokens;
  int _i = 0;

  Token get _current => _tokens[_i];

  /// Parse l'expression complète ; vérifie qu'aucun lexème ne reste en trop.
  Expr parse() {
    final expr = _parseOr();
    if (_current.type != TokenType.eof) {
      throw FormulaException(FormulaError(
        FormulaErrorKind.syntax,
        "Lexème inattendu '${_current.lexeme}'",
        position: _current.position,
      ));
    }
    return expr;
  }

  Expr _parseOr() {
    var left = _parseAnd();
    while (_isKeyword('OR')) {
      final pos = _current.position;
      _advance();
      final right = _parseAnd();
      left = BinaryExpr(BinaryOp.or, left, right, pos);
    }
    return left;
  }

  Expr _parseAnd() {
    var left = _parseComparison();
    while (_isKeyword('AND')) {
      final pos = _current.position;
      _advance();
      final right = _parseComparison();
      left = BinaryExpr(BinaryOp.and, left, right, pos);
    }
    return left;
  }

  Expr _parseComparison() {
    var left = _parseAdditive();
    while (true) {
      final op = switch (_current.type) {
        TokenType.eq => BinaryOp.eq,
        TokenType.neq => BinaryOp.neq,
        TokenType.lt => BinaryOp.lt,
        TokenType.lte => BinaryOp.lte,
        TokenType.gt => BinaryOp.gt,
        TokenType.gte => BinaryOp.gte,
        _ => null,
      };
      if (op == null) break;
      final pos = _current.position;
      _advance();
      final right = _parseAdditive();
      left = BinaryExpr(op, left, right, pos);
    }
    return left;
  }

  Expr _parseAdditive() {
    var left = _parseMultiplicative();
    while (true) {
      final op = switch (_current.type) {
        TokenType.plus => BinaryOp.add,
        TokenType.minus => BinaryOp.sub,
        _ => null,
      };
      if (op == null) break;
      final pos = _current.position;
      _advance();
      final right = _parseMultiplicative();
      left = BinaryExpr(op, left, right, pos);
    }
    return left;
  }

  Expr _parseMultiplicative() {
    var left = _parseUnary();
    while (true) {
      BinaryOp? op;
      if (_current.type == TokenType.star) {
        op = BinaryOp.mul;
      } else if (_current.type == TokenType.slash) {
        op = BinaryOp.div;
      } else if (_isKeyword('MOD')) {
        op = BinaryOp.mod;
      }
      if (op == null) break;
      final pos = _current.position;
      _advance();
      final right = _parseUnary();
      left = BinaryExpr(op, left, right, pos);
    }
    return left;
  }

  Expr _parseUnary() {
    if (_current.type == TokenType.minus) {
      final pos = _current.position;
      _advance();
      return UnaryExpr(UnaryOp.neg, _parseUnary(), pos);
    }
    if (_isKeyword('NOT')) {
      final pos = _current.position;
      _advance();
      return UnaryExpr(UnaryOp.not, _parseUnary(), pos);
    }
    return _parsePrimary();
  }

  Expr _parsePrimary() {
    final token = _current;

    if (token.type == TokenType.number) {
      _advance();
      return NumberExpr(token.number!);
    }

    if (token.type == TokenType.lparen) {
      _advance();
      final expr = _parseOr();
      _expect(TokenType.rparen, "')' attendue");
      return expr;
    }

    if (token.type == TokenType.identifier) {
      final fn = _functionName(token.lexeme);
      if (fn != null) {
        return _parseCall(fn, token.position);
      }
      // Sinon : référence de sous-champ.
      _advance();
      return RefExpr(token.lexeme, token.position);
    }

    throw FormulaException(FormulaError(
      FormulaErrorKind.syntax,
      token.type == TokenType.eof
          ? 'Expression incomplète'
          : "Lexème inattendu '${token.lexeme}'",
      position: token.position,
    ));
  }

  Expr _parseCall(FunctionName fn, int pos) {
    _advance(); // consomme le nom de fonction
    _expect(TokenType.lparen, "'(' attendue après le nom de fonction");
    final args = <Expr>[];
    if (_current.type != TokenType.rparen) {
      args.add(_parseOr());
      while (_current.type == TokenType.comma) {
        _advance();
        args.add(_parseOr());
      }
    }
    _expect(TokenType.rparen, "')' attendue pour fermer les arguments");
    _checkArity(fn, args, pos);
    return CallExpr(fn, args, pos);
  }

  void _checkArity(FunctionName fn, List<Expr> args, int pos) {
    switch (fn) {
      case FunctionName.ifThenElse:
        if (args.length != 3) {
          throw FormulaException(FormulaError(
            FormulaErrorKind.syntax,
            'IF attend exactement 3 arguments (condition, siVrai, siFaux), '
            'reçu ${args.length}',
            position: pos,
          ));
        }
      case FunctionName.min:
      case FunctionName.max:
        if (args.length < 2) {
          throw FormulaException(FormulaError(
            FormulaErrorKind.syntax,
            '${fn == FunctionName.min ? 'MIN' : 'MAX'} attend au moins 2 '
            'arguments, reçu ${args.length}',
            position: pos,
          ));
        }
    }
  }

  // ── Helpers ────────────────────────────────────────────────────────────────

  bool _isKeyword(String kw) =>
      _current.type == TokenType.identifier &&
      _current.lexeme.toUpperCase() == kw;

  FunctionName? _functionName(String lexeme) => switch (lexeme.toUpperCase()) {
        'IF' => FunctionName.ifThenElse,
        'MIN' => FunctionName.min,
        'MAX' => FunctionName.max,
        _ => null,
      };

  void _advance() {
    if (_current.type != TokenType.eof) _i++;
  }

  void _expect(TokenType type, String message) {
    if (_current.type != type) {
      throw FormulaException(FormulaError(
        FormulaErrorKind.syntax,
        message,
        position: _current.position,
      ));
    }
    _advance();
  }
}

/// Longueur maximale d'une formule, en caractères. Une formule peut venir d'un
/// fichier d'échange `.ksmodele` (entrée non fiable) : la borner évite une
/// récursion démesurée du parseur et de l'évaluateur. Largement supérieure à
/// toute formule réelle de score.
const int longueurMaxFormule = 1000;

/// Parse une expression source en AST. Lève [FormulaException] (syntaxe), y
/// compris pour une formule plus longue que [longueurMaxFormule].
Expr parseFormula(String source) {
  if (source.length > longueurMaxFormule) {
    throw const FormulaException(FormulaError(
      FormulaErrorKind.syntax,
      'Formule trop longue ($longueurMaxFormule caractères au maximum)',
    ));
  }
  return Parser(Lexer(source).tokenize()).parse();
}
