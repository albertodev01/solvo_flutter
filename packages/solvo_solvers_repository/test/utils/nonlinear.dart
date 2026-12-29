// A constant would never run the constructor, which coverage counts.
// ignore_for_file: prefer_const_constructors

import 'package:solvo_solvers_repository/solvo_solvers_repository.dart';

/// Creates an equation that is known to be valid, by default `cos(x) - x = 0`
/// for Newton's method, starting from 2.
NonlinearEquation createEquation({
  String function = 'cos(x) - x',
  RootMethod method = RootMethod.newton,
  List<String> starts = const ['2'],
  String tolerance = '1e-10',
  String maxSteps = '50',
}) {
  return NonlinearEquation.tryParse(
    functionText: function,
    method: method,
    startTexts: starts,
    toleranceText: tolerance,
    maxStepsText: maxSteps,
  )!;
}

/// Solves the equation that [createEquation] creates.
NonlinearSolution solveEquation({
  String function = 'cos(x) - x',
  RootMethod method = RootMethod.newton,
  List<String> starts = const ['2'],
  String tolerance = '1e-10',
  String maxSteps = '50',
}) {
  return NonlinearSolver().solve(
    createEquation(
      function: function,
      method: method,
      starts: starts,
      tolerance: tolerance,
      maxSteps: maxSteps,
    ),
  );
}
