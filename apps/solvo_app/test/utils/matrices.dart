import 'package:solvo_app/features/matrix/matrix.dart';
import 'package:solvo_solvers_repository/solvo_solvers_repository.dart';

/// Analyzes a matrix whose values are known to be valid, by default the
/// symmetric one with rows `4 1` and `1 3`.
MatrixAnalysis analyzeMatrix([
  List<List<String>> rows = const [
    ['4', '1'],
    ['1', '3'],
  ],
]) {
  return const MatrixAnalyzer().analyze(
    rows.map((row) => row.map((text) => text.toComplex()!).toList()).toList(),
  );
}
