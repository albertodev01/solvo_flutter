import 'package:solvo_solvers_repository/solvo_solvers_repository.dart';

/// Solves an equation that is known to be valid, by default `cos(x) - x = 0`
/// with Newton's method, starting from 2.
NonlinearSolution solveEquation({
  String function = 'cos(x) - x',
  RootMethod method = RootMethod.newton,
  List<String> starts = const ['2'],
  String tolerance = '1e-10',
  String maxSteps = '50',
}) {
  return const NonlinearSolver().solve(
    NonlinearEquation.tryParse(
      functionText: function,
      method: method,
      startTexts: starts,
      toleranceText: tolerance,
      maxStepsText: maxSteps,
    )!,
  );
}
