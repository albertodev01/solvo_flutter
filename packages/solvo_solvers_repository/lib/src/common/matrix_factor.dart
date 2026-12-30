import 'package:equatable/equatable.dart';
import 'package:equations/equations.dart' show Complex;
import 'package:solvo_solvers_repository/src/common/complex_extension.dart';
import 'package:solvo_solvers_repository/src/common/complex_iterable_extension.dart';

/// Values this small, compared to the largest one of the same matrix, are
/// rounding errors.
const matrixNoise = 1e-13;

/// {@template matrix_factor}
/// A matrix calculated from the one of the user, such as its inverse or a
/// factor of a decomposition.
/// {@endtemplate}
class MatrixFactor extends Equatable {
  /// {@macro matrix_factor}
  const new({
    required this.name,
    required this.values,
    this.isAugmented = false,
  });

  /// How many digits the values of real matrices are rounded to.
  static const _realDigits = 5;

  /// How many digits the values of complex matrices are rounded to. There are
  /// fewer because each value has two parts.
  static const _complexDigits = 3;

  /// The symbol of the matrix, such as `L`.
  ///
  /// When the matrix [isAugmented], only screen readers announce it.
  final String name;

  /// The values of each row, as they were calculated: they aren't rounded, and
  /// some can be rounding errors in place of zeros.
  final List<List<Complex>> values;

  /// Whether the last column has the known values of a system of equations,
  /// after a line.
  final bool isAugmented;

  /// The [values] of each row, rounded and without the rounding errors.
  ///
  /// When the matrix [isAugmented], the last column is formatted on its own,
  /// because the size of its values can be very different.
  List<List<String>> get texts {
    if (!isAugmented) {
      return _format(values);
    }

    final known = _format(values.map((row) => [row.last]).toList());
    return _format(
      values.map((row) => row.sublist(0, row.length - 1)).toList(),
    ).indexed.map((entry) => [...entry.$2, ...known[entry.$1]]).toList();
  }

  static List<List<String>> _format(List<List<Complex>> values) {
    final noise = values.expand((row) => row).largestSize * matrixNoise;
    final rows = values.map(
      (row) => row.map((value) => value.withoutNoise(noise)).toList(),
    );
    final isReal = rows.every((row) => row.every((v) => v.imaginary == 0));
    final digits = isReal ? _realDigits : _complexDigits;

    return rows
        .map(
          (row) => row
              .map((value) => value.format(digits: digits, compact: true))
              .toList(),
        )
        .toList();
  }

  @override
  List<Object?> get props => [name, values, isAugmented];
}
