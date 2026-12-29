// A constant would never run the constructor, which coverage counts.
// ignore_for_file: prefer_const_constructors

import 'package:solvo_solvers_repository/solvo_solvers_repository.dart';

/// Creates a system whose values are known to be valid, from the rows of the
/// augmented matrix. By default, the solution is 2 and 1.
LinearSystem createSystem([
  List<List<String>> rows = const [
    ['2', '1', '5'],
    ['1', '-1', '1'],
  ],
]) {
  final values = rows.map(
    (row) => row.map((text) => text.toComplex()!).toList(),
  );

  return LinearSystem(
    coefficients: values.map((row) => row.sublist(0, rows.length)).toList(),
    knownValues: values.map((row) => row.last).toList(),
  );
}

/// The symmetric system that every method can solve, whose solution is 1 and
/// 1.
const symmetricRows = [
  ['4', '1', '5'],
  ['1', '3', '4'],
];

/// Solves the system with the given [rows], which must have a solution.
SystemSolution solveSystem({
  List<List<String>> rows = symmetricRows,
  SystemMethod method = SystemMethod.gauss,
  IterationSettings? settings,
}) {
  return LinearSystemSolver().solve(
    createSystem(rows),
    method: method,
    settings: settings,
  ) as SystemSolution;
}
