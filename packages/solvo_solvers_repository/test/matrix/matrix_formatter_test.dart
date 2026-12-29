import 'package:solvo_solvers_repository/solvo_solvers_repository.dart';
import 'package:test/test.dart';

void main() {
  group('cleanEigenvalue', () {
    test('removes what is small compared to the matrix', () {
      expect(
        cleanEigenvalue(const Complex(1e-11, 1), largest: 1000),
        const Complex(0, 1),
      );
      expect(
        cleanEigenvalue(const Complex(1e-6, 1), largest: 1000),
        const Complex(1e-6, 1),
      );
    });

    test('removes what is small compared to the other part', () {
      expect(
        cleanEigenvalue(const Complex(5, 1e-7), largest: 1),
        const Complex.fromReal(5),
      );
    });
  });

  group('formatCharacteristicPolynomial', () {
    String format(List<Complex> coefficients, {double largest = 1}) {
      return formatCharacteristicPolynomial(coefficients, largest: largest);
    }

    test('writes the powers from the highest', () {
      expect(
        format(const [
          Complex.fromReal(1),
          Complex.fromReal(-7),
          Complex.fromReal(1),
          Complex.fromReal(11),
        ]),
        'λ³ - 7λ² + λ + 11',
      );
    });

    test('has parentheses around the values with two parts', () {
      expect(
        format(const [Complex.fromReal(1), Complex(2, 1), Complex(0, -1)]),
        'λ² + (2 + i)λ - i',
      );
    });

    test('leaves out the rounding errors, but not a small determinant', () {
      expect(
        format(const [
          Complex.fromReal(1),
          Complex.fromReal(1e-14),
          Complex.fromReal(1e-14),
        ], largest: 100),
        'λ² + 1×10⁻¹⁴',
      );
    });
  });
}
