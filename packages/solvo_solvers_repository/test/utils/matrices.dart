// A constant would never run the constructor, which coverage counts.
// ignore_for_file: prefer_const_constructors

import 'package:solvo_solvers_repository/solvo_solvers_repository.dart';

/// Analyzes a matrix whose values are known to be valid, by default the
/// symmetric one with rows `4 1` and `1 3`.
MatrixAnalysis analyzeMatrix([
  List<List<String>> rows = const [
    ['4', '1'],
    ['1', '3'],
  ],
]) {
  return MatrixAnalyzer().analyze(
    rows.map((row) => row.map((text) => text.toComplex()!).toList()).toList(),
  );
}
