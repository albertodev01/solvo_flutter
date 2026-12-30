import 'package:equatable/equatable.dart';
import 'package:equations/equations.dart' show Complex, ComplexMatrix;
import 'package:solvo_solvers_repository/src/common/complex_extension.dart';
import 'package:solvo_solvers_repository/src/common/complex_matrix_extension.dart';
import 'package:solvo_solvers_repository/src/common/double_extension.dart';
import 'package:solvo_solvers_repository/src/system/system_formatter.dart';

/// {@template linear_system}
/// As many linear equations as unknowns: `A · x = b`.
/// {@endtemplate}
class LinearSystem extends Equatable {
  /// {@macro linear_system}
  const new({
    required this.coefficients,
    required this.knownValues,
  });

  /// The values of `A`, row by row. Each row has the coefficients of an
  /// equation.
  final List<List<Complex>> coefficients;

  /// The values of `b`, one for each equation.
  final List<Complex> knownValues;

  /// The number of equations and of unknowns.
  int get size => knownValues.length;

  /// The [coefficients] as a matrix.
  ComplexMatrix get matrix {
    return ComplexMatrix.fromData(
      rows: size,
      columns: size,
      data: coefficients,
    );
  }

  /// Whether all the values are real, also the known ones.
  bool get isReal {
    return matrix.isReal && knownValues.every((value) => value.imaginary == 0);
  }

  /// The equations, such as `2x₁ + x₂ = 5`.
  List<String> get equations {
    return coefficients.indexed.map((entry) {
      final (row, values) = entry;
      final terms = values.indexed.map((value) {
        return (value.$2, formatUnknown(value.$1));
      });
      return '${formatSum(terms)} = ${_format(knownValues[row])}';
    }).toList();
  }

  /// The augmented matrix in one line, such as `[2, 1 | 5; 1, -1 | 1]`.
  String get label {
    final rows = coefficients.indexed.map((entry) {
      final (row, values) = entry;
      return '${values.map(_format).join(', ')} | ${_format(knownValues[row])}';
    });

    return '[${rows.join('; ')}]';
  }

  static String _format(Complex value) {
    return value.format(digits: inputDigits, compact: true);
  }

  @override
  List<Object?> get props => [coefficients, knownValues];
}
