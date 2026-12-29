import 'package:solvo_solvers_repository/solvo_solvers_repository.dart';

/// Solves an integral that is known to be valid, by default the one of
/// `x * sin(x)` from 0 to π.
IntegralSolution solveIntegral({
  String function = 'x * sin(x)',
  String lower = '0',
  String upper = 'pi',
  int intervals = 32,
}) {
  final integral = DefiniteIntegral.tryParse(
    functionText: function,
    lowerText: lower,
    upperText: upper,
  )!;

  return const IntegralSolver().solve(integral, intervals: intervals);
}
