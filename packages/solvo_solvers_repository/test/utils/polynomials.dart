import 'package:solvo_solvers_repository/solvo_solvers_repository.dart';

/// Solves the equation with the given [coefficients], from the highest degree.
/// By default, it is `x³ - 2x² - 5x + 6 = 0`, whose roots are -2, 1 and 3.
PolynomialSolution solvePolynomial([
  List<String> coefficients = const ['1', '-2', '-5', '6'],
]) {
  return const PolynomialSolver().solve(
    coefficients.map((text) => text.toComplex()!).toList(),
  )!;
}
