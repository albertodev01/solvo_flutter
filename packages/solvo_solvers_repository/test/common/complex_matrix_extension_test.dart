import 'package:equations/equations.dart' show Complex, ComplexMatrix;
import 'package:solvo_solvers_repository/solvo_solvers_repository.dart';
import 'package:test/test.dart';

void main() {
  ComplexMatrix matrixOf(List<List<Complex>> rows) {
    return ComplexMatrix.fromData(
      rows: rows.length,
      columns: rows.first.length,
      data: rows,
    );
  }

  const one = Complex.fromReal(1);
  const two = Complex.fromReal(2);

  group('ComplexMatrixExtension', () {
    test('finds the size of the largest value', () {
      final matrix = matrixOf([
        [one, const Complex(3, -4)],
      ]);

      expect(matrix.largestSize, 5);
    });

    test('knows when all the values are real', () {
      expect(
        matrixOf([
          [one, two],
        ]).isReal,
        isTrue,
      );
      expect(
        matrixOf([
          [one, const Complex.i()],
        ]).isReal,
        isFalse,
      );
    });

    test('transposes and conjugates the values', () {
      final matrix = matrixOf([
        [one, const Complex(2, 3)],
      ]);

      expect(
        matrix.conjugateTranspose(),
        matrixOf([
          [one],
          [const Complex(2, -3)],
        ]),
      );
    });

    test('is Hermitian when the conjugate transpose is the same', () {
      const value = Complex(1, 1);

      expect(
        matrixOf([
          [two, value],
          [value.conjugate(), one],
        ]).isHermitian,
        isTrue,
      );
      expect(
        matrixOf([
          [two, value],
          [value, one],
        ]).isHermitian,
        isFalse,
      );
    });

    test('formats the values without the rounding errors', () {
      final factor = matrixOf([
        [const Complex.fromReal(1 / 3), const Complex(2, 1e-17)],
      ]).toFactor('L');

      expect(
        factor,
        const MatrixFactor(
          name: 'L',
          rows: [
            ['0.33333', '2'],
          ],
        ),
      );
    });

    test('has fewer digits when some of the values are complex', () {
      final factor = matrixOf([
        [const Complex.fromReal(1 / 3), const Complex(2, 1)],
      ]).toFactor('L');

      expect(factor.rows, [
        ['0.333', '2+i'],
      ]);
    });
  });
}
