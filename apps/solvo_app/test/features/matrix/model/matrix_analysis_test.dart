import 'package:flutter_test/flutter_test.dart';

import '../../../utils/matrices.dart';

void main() {
  group('MatrixAnalysis', () {
    test('supports value equality', () {
      expect(analyzeMatrix(), equals(analyzeMatrix()));
    });

    test('props are correct', () {
      final analysis = analyzeMatrix();

      expect(analysis.props, [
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
