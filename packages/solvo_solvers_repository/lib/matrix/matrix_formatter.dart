import 'dart:math' as math;

import 'package:equations/equations.dart' show Complex;
import 'package:solvo_solvers_repository/common/complex_extension.dart';
import 'package:solvo_solvers_repository/common/int_extension.dart';
import 'package:solvo_solvers_repository/common/matrix_factor.dart';

/// The same as [matrixNoise], for the coefficients of the characteristic
/// polynomial. It is smaller because their sizes can be very different.
const _coefficientNoise = 1e-15;

/// One part of an eigenvalue is a rounding error when it is this small
/// compared to the other. Repeated eigenvalues are much less accurate than the
/// rest.
const _eigenvalueNoise = 1e-7;

/// Removes the rounding errors from an eigenvalue of a matrix, where [largest]
/// is the size of the largest value.
Complex cleanEigenvalue(Complex eigenvalue, {required double largest}) {
  return eigenvalue.withoutNoise(
    math.max(largest * matrixNoise, eigenvalue.abs() * _eigenvalueNoise),
  );
}

/// Writes the characteristic polynomial of a matrix, such as `λ² - 7λ + 11`,
/// without the rounding errors.
///
/// The [coefficients] start from the highest power, which is always
/// multiplied by 1, and [largest] is the size of the largest value of the
/// matrix.
String formatCharacteristicPolynomial(
  List<Complex> coefficients, {
  required double largest,
}) {
  final degree = coefficients.length - 1;
  final buffer = StringBuffer(_power(degree));

  for (final (index, coefficient) in coefficients.indexed.skip(1)) {
    // The last one is the determinant, whose size says nothing about its error.
    final noise = index == degree
        ? 0.0
        : math.pow(largest, index) * _coefficientNoise;
    buffer.write(
      _term(coefficient.withoutNoise(noise), _power(degree - index)),
    );
  }

  return buffer.toString();
}

String _power(int exponent) => switch (exponent) {
  0 => '',
  1 => 'λ',
  _ => 'λ${exponent.toSuperscript()}',
};

/// Writes a term that isn't the first one, with its sign.
String _term(Complex coefficient, String power) {
  final Complex(:real, :imaginary) = coefficient;
  if (coefficient.isZero) {
    return '';
  }
  if (real != 0 && imaginary != 0) {
    return ' + (${coefficient.format()})$power';
  }

  final isNegative = real < 0 || imaginary < 0;
  final size = (isNegative ? -coefficient : coefficient).format();
  final factor = size == '1' && power.isNotEmpty ? '' : size;
  return ' ${isNegative ? '-' : '+'} $factor$power';
}
