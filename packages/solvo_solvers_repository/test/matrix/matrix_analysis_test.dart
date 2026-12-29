import 'package:solvo_solvers_repository/solvo_solvers_repository.dart';
import 'package:test/test.dart';

import '../utils/matrices.dart';

void main() {
  group('MatrixAnalysis', () {
    test('supports value equality', () {
      expect(analyzeMatrix(), equals(analyzeMatrix()));
    });

    test('props are correct', () {
      final analysis = analyzeMatrix();

      expect(analysis.props, [
        analysis.values,
        analysis.isComplex,
        analysis.determinant,
        analysis.rank,
        analysis.trace,
        analysis.isSymmetric,
        analysis.isDiagonal,
        analysis.eigenvalues,
        analysis.characteristicPolynomial,
        analysis.transpose,
        analysis.inverse,
        analysis.decompositions,
      ]);
    });

    test('has values that are not rounded', () {
      final analysis = analyzeMatrix(const [
        ['1/3', '0'],
        ['1', '2'],
      ]);

      expect(analysis.values, const [
        [Complex.fromReal(1 / 3), Complex.zero()],
        [Complex.fromReal(1), Complex.fromReal(2)],
      ]);
      expect(analysis.rank, 2);
      expect(analysis.determinant.real, closeTo(2 / 3, 1e-15));
      expect(analysis.trace.real, closeTo(7 / 3, 1e-15));
      expect(analysis.eigenvalues.first.real, closeTo(1 / 3, 1e-12));
      expect(analysis.eigenvalues.last.real, closeTo(2, 1e-12));
      expect(
        analysis.characteristicPolynomial.map((value) => value.real),
        [1, closeTo(-7 / 3, 1e-12), closeTo(2 / 3, 1e-12)],
      );
      expect(analysis.inverse?.values.first.first.real, closeTo(3, 1e-12));
    });

    test('formats the values', () {
      final analysis = analyzeMatrix(const [
        ['1/3', '0'],
        ['1', '2'],
      ]);

      expect(analysis.determinantText, '0.666667');
      expect(analysis.traceText, '2.33333');
      expect(analysis.eigenvalueTexts, ['0.333333', '2']);
      expect(
        analysis.characteristicPolynomialText,
        'λ² - 2.33333λ + 0.666667',
      );
    });

    test('is invertible when there is an inverse', () {
      expect(analyzeMatrix().isInvertible, isTrue);
      expect(
        analyzeMatrix(const [
          ['1', '2'],
          ['2', '4'],
        ]).isInvertible,
        isFalse,
      );
    });

    test('has another symbol for the conjugate transpose', () {
      expect(analyzeMatrix().transposeSymbol, 'ᵀ');
      expect(
        analyzeMatrix(const [
          ['1', 'i'],
          ['0', '1'],
        ]).transposeSymbol,
        'ᴴ',
      );
    });
  });
}
