import 'package:solvo_app/features/polynomial/polynomial.dart';
import 'package:solvo_solvers_repository/solvo_solvers_repository.dart';

/// The coefficients of an equation of degree seven with three real roots and
/// four complex ones.
const longEquation = ['1', '-3', '2', '-3', '-19', '42', '-44', '24'];

/// Solves the equation with the given [coefficients], from the highest degree.
/// By default, it is `x³ - 2x² - 5x + 6 = 0`, whose roots are -2, 1 and 3.
PolynomialSolution solvePolynomial([
  List<String> coefficients = const ['1', '-2', '-5', '6'],
]) {
  return const PolynomialSolver().solve(
    coefficients.map((text) => text.toComplex()!).toList(),
  )!;
}
