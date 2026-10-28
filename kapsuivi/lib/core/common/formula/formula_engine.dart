import 'ast.dart';
import 'evaluator.dart';
import 'formula_error.dart';
import 'parser.dart';

/// Résultat d'une évaluation de formule : soit une [value] numérique, soit une
/// [error] (jamais les deux). Ne lève pas d'exception vers l'appelant (R4.9).
class FormulaResult {
  const FormulaResult.success(this.value) : error = null;
  const FormulaResult.failure(this.error) : value = null;

  final double? value;
  final FormulaError? error;

  bool get isSuccess => error == null;
}

/// Résultat d'une vérification de formule à l'édition (R4.9) : valide ou non,
/// avec l'erreur et l'ensemble des références de sous-champs utilisées.
class FormulaCheck {
  const FormulaCheck.ok(this.references) : error = null;
  const FormulaCheck.invalid(this.error) : references = const {};

  final FormulaError? error;
  final Set<String> references;

  bool get isValid => error == null;
}

/// Formule **compilée** : AST réutilisable + références détectées. Permet de
/// parser une fois puis d'évaluer plusieurs jeux de valeurs sans re-parser.
class CompiledFormula {
  const CompiledFormula._(this._ast, this.references);

  final Expr _ast;

  /// Identifiants de sous-champs référencés par la formule.
  final Set<String> references;
}

/// Moteur de formules de score (R4.2, R4.3, R4.9).
///
/// Façade stateless : `compile` (parse + collecte des références), `check`
/// (validation à l'édition, avec contrôle optionnel des références connues),
/// `evaluate` (évaluation sûre renvoyant un [FormulaResult]).
///
/// Grammaire : `+ - * / MOD`, comparaisons `= != < <= > >=`, logique
/// `AND OR NOT`, fonctions `IF(cond, a, b)` (ternaire), `MIN`/`MAX` (≥ 2 args).
/// Littéraux numériques uniquement (booléen = 0/1). Les identifiants de
/// sous-champs sont locaux au score (découplés des `ligneeUuid` des champs de
/// bilan).
class FormulaEngine {
  const FormulaEngine();

  /// Compile [source] en AST réutilisable. Lève [FormulaException] (syntaxe) ;
  /// préférer [check] pour une validation sans exception.
  CompiledFormula compile(String source) {
    final ast = parseFormula(source);
    final refs = <String>{};
    _collectRefs(ast, refs);
    return CompiledFormula._(ast, refs);
  }

  /// Vérifie une formule à l'édition. Si [knownReferences] est fourni, signale
  /// toute référence à un sous-champ inconnu (erreur de référence).
  FormulaCheck check(String source, {Set<String>? knownReferences}) {
    try {
      final compiled = compile(source);
      if (knownReferences != null) {
        for (final ref in compiled.references) {
          if (!knownReferences.contains(ref)) {
            return FormulaCheck.invalid(FormulaError(
              FormulaErrorKind.unknownReference,
              "Sous-champ inconnu '$ref'",
            ));
          }
        }
      }
      return FormulaCheck.ok(compiled.references);
    } on FormulaException catch (e) {
      return FormulaCheck.invalid(e.error);
    }
  }

  /// Évalue [source] avec les [values] des sous-champs. Ne lève jamais : les
  /// erreurs (syntaxe, référence inconnue, division/MOD par zéro) sont
  /// transportées dans [FormulaResult].
  FormulaResult evaluate(String source, Map<String, double> values) {
    try {
      final compiled = compile(source);
      return evaluateCompiled(compiled, values);
    } on FormulaException catch (e) {
      return FormulaResult.failure(e.error);
    }
  }

  /// Évalue une formule déjà compilée (évite de re-parser).
  FormulaResult evaluateCompiled(
    CompiledFormula compiled,
    Map<String, double> values,
  ) {
    try {
      final result = Evaluator(values).eval(compiled._ast);
      if (result.isNaN || result.isInfinite) {
        return const FormulaResult.failure(FormulaError(
          FormulaErrorKind.evaluation,
          'Résultat non fini (NaN ou infini)',
        ));
      }
      return FormulaResult.success(result);
    } on FormulaException catch (e) {
      return FormulaResult.failure(e.error);
    }
  }

  void _collectRefs(Expr expr, Set<String> out) {
    switch (expr) {
      case NumberExpr():
        break;
      case RefExpr(:final name):
        out.add(name);
      case UnaryExpr(:final operand):
        _collectRefs(operand, out);
      case BinaryExpr(:final left, :final right):
        _collectRefs(left, out);
        _collectRefs(right, out);
      case CallExpr(:final args):
        for (final a in args) {
          _collectRefs(a, out);
        }
    }
  }
}
