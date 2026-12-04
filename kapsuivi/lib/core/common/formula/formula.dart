/// Moteur de formules de score (composant « common », testable isolément).
///
/// Point d'entrée public : [FormulaEngine] (compile / check / evaluate),
/// [FormulaResult], [FormulaCheck], [FormulaError] / [FormulaErrorKind].
///
/// Réf. : `.kiro/specs/bilan/requirements.md` R4 ; tâche #2 du plan Bilan.
library;

export 'formula_engine.dart';
export 'formula_error.dart' show FormulaError, FormulaErrorKind;
export 'parser.dart' show longueurMaxFormule;
