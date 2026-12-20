/// {@template function_evaluator}
/// Returns the value of a function of `x`. For example, this evaluates
/// `x^2 - 3` at `x = 8`:
///
/// ```dart
/// double parabola(double x) => x * x - 3;
/// print(parabola(8)); // 61.0
/// ```
///
/// Return `double.nan` (or throw) where the function is undefined: the graph
/// leaves a gap there instead of drawing a line.
/// {@endtemplate}
typedef FunctionEvaluator = double Function(double x);
