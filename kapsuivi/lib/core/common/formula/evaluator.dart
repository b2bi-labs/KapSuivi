import 'ast.dart';
import 'formula_error.dart';

/// Évalue un [Expr] dans un environnement de valeurs de sous-champs.
///
/// Conventions (toutes les valeurs sont numériques — design, décision R4) :
///  - booléen représenté par `1.0` (vrai) / `0.0` (faux) ;
///  - comparaisons et opérateurs logiques produisent `1.0` / `0.0` ;
///  - `IF(cond, a, b)` : `cond != 0` → `a`, sinon `b` (court-circuit : seule la
///    branche retenue est évaluée, pour ne pas échouer sur une division par
///    zéro de la branche non prise) ;
///  - division et `MOD` par zéro → erreur d'évaluation (R4.9) ;
///  - référence à un sous-champ absent → erreur de référence inconnue (R4.9).
class Evaluator {
  const Evaluator(this._values);

  /// Valeurs des sous-champs, indexées par identifiant local au score.
  final Map<String, double> _values;

  double eval(Expr expr) {
    switch (expr) {
      case NumberExpr(:final value):
        return value;

      case RefExpr(:final name, :final position):
        final v = _values[name];
        if (v == null) {
          throw FormulaException(FormulaError(
            FormulaErrorKind.unknownReference,
            "Sous-champ inconnu '$name'",
            position: position,
          ));
        }
        return v;

      case UnaryExpr(:final op, :final operand):
        final x = eval(operand);
        return switch (op) {
          UnaryOp.neg => -x,
          UnaryOp.not => _asBool(x) ? 0.0 : 1.0,
        };

      case BinaryExpr(:final op, :final left, :final right, :final position):
        return _binary(op, left, right, position);

      case CallExpr(:final name, :final args):
        return _call(name, args);
    }
  }

  double _binary(BinaryOp op, Expr left, Expr right, int position) {
    // Court-circuit logique : n'évalue la droite que si nécessaire.
    if (op == BinaryOp.and) {
      return _asBool(eval(left)) && _asBool(eval(right)) ? 1.0 : 0.0;
    }
    if (op == BinaryOp.or) {
      return _asBool(eval(left)) || _asBool(eval(right)) ? 1.0 : 0.0;
    }

    final a = eval(left);
    final b = eval(right);
    switch (op) {
      case BinaryOp.add:
        return a + b;
      case BinaryOp.sub:
        return a - b;
      case BinaryOp.mul:
        return a * b;
      case BinaryOp.div:
        if (b == 0) {
          throw FormulaException(FormulaError(
            FormulaErrorKind.evaluation,
            'Division par zéro',
            position: position,
          ));
        }
        return a / b;
      case BinaryOp.mod:
        if (b == 0) {
          throw FormulaException(FormulaError(
            FormulaErrorKind.evaluation,
            'Modulo par zéro',
            position: position,
          ));
        }
        return a % b;
      case BinaryOp.eq:
        return a == b ? 1.0 : 0.0;
      case BinaryOp.neq:
        return a != b ? 1.0 : 0.0;
      case BinaryOp.lt:
        return a < b ? 1.0 : 0.0;
      case BinaryOp.lte:
        return a <= b ? 1.0 : 0.0;
      case BinaryOp.gt:
        return a > b ? 1.0 : 0.0;
      case BinaryOp.gte:
        return a >= b ? 1.0 : 0.0;
      case BinaryOp.and:
      case BinaryOp.or:
        // Traités en court-circuit ci-dessus.
        throw StateError('unreachable');
    }
  }

  double _call(FunctionName name, List<Expr> args) {
    switch (name) {
      case FunctionName.ifThenElse:
        final cond = eval(args[0]);
        // Court-circuit : seule la branche retenue est évaluée.
        return _asBool(cond) ? eval(args[1]) : eval(args[2]);
      case FunctionName.min:
        return args.map(eval).reduce((a, b) => a < b ? a : b);
      case FunctionName.max:
        return args.map(eval).reduce((a, b) => a > b ? a : b);
    }
  }

  static bool _asBool(double v) => v != 0;
}
