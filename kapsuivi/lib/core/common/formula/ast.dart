/// Nœuds de l'arbre syntaxique d'une formule de score.
///
/// L'AST est produit par le parser et consommé par l'évaluateur. Il est
/// volontairement minimal : littéraux numériques, références de sous-champs,
/// opérations binaires/unaires et appels de fonction (`IF`, `MIN`, `MAX`).
sealed class Expr {
  const Expr();
}

/// Littéral numérique (`3`, `3.14`). Booléen représenté par `0`/`1`.
class NumberExpr extends Expr {
  const NumberExpr(this.value);
  final double value;
}

/// Référence à un sous-champ du score, par son identifiant local.
class RefExpr extends Expr {
  const RefExpr(this.name, this.position);
  final String name;
  final int position;
}

/// Opérations binaires arithmétiques, de comparaison et logiques.
enum BinaryOp {
  add,
  sub,
  mul,
  div,
  mod,
  eq,
  neq,
  lt,
  lte,
  gt,
  gte,
  and,
  or,
}

class BinaryExpr extends Expr {
  const BinaryExpr(this.op, this.left, this.right, this.position);
  final BinaryOp op;
  final Expr left;
  final Expr right;
  final int position;
}

/// Opérations unaires : négation arithmétique (`-x`) et logique (`NOT x`).
enum UnaryOp { neg, not }

class UnaryExpr extends Expr {
  const UnaryExpr(this.op, this.operand, this.position);
  final UnaryOp op;
  final Expr operand;
  final int position;
}

/// Fonctions intégrées : `IF(cond, a, b)`, `MIN(a, b, ...)`, `MAX(a, b, ...)`.
enum FunctionName { ifThenElse, min, max }

class CallExpr extends Expr {
  const CallExpr(this.name, this.args, this.position);
  final FunctionName name;
  final List<Expr> args;
  final int position;
}
