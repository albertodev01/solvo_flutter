import 'package:flutter_test/flutter_test.dart';
import 'package:solvo_app/features/matrix/matrix.dart';
import 'package:solvo_app/l10n/generated/app_localizations_en.dart';
import 'package:solvo_solvers_repository/solvo_solvers_repository.dart';

import '../../../utils/matrices.dart';

void main() {
  final l10n = AppLocalizationsEn();

  group('DecompositionExtension', () {
    test('has a name for each value', () {
      expect(
        Decomposition.values.map((value) => value.label(l10n)),
        ['LU', 'QR', 'Cholesky', 'SVD', 'Eigen'],
      );
    });

    test('describes the factors', () {
      final analysis = analyzeMatrix();

      expect(
        Decomposition.values.map(
          (value) => value.description(l10n, analysis).split(',').first,
        ),
        [
          'P · A = L · U',
          'A = Q · R',
          'A = L · Lᵀ',
          'A = U · Σ · Vᵀ',
          'A = V · D · V⁻¹',
        ],
      );
    });

    test('explains why there are no factors', () {
      final real = analyzeMatrix(const [
        ['1', '1'],
        ['0', '1'],
      ]);
      final complex = analyzeMatrix(const [
        ['1', 'i'],
        ['i', '-1'],
      ]);

      expect(
        Decomposition.cholesky.description(l10n, real),
        l10n.matrixCholeskyNotSymmetric,
      );
      expect(
        Decomposition.cholesky.description(l10n, complex),
        l10n.matrixCholeskyNotHermitian,
      );
      for (final analysis in [real, complex]) {
        expect(
          Decomposition.eigen.description(l10n, analysis),
          l10n.matrixEigenMissing,
        );
      }
    });

    test('says when the matrix is not positive definite', () {
      final real = analyzeMatrix(const [
        ['1', '2'],
        ['2', '1'],
      ]);
      final complex = analyzeMatrix(const [
        ['1', '2i'],
        ['-2i', '1'],
      ]);

      expect(
        Decomposition.cholesky.description(l10n, real),
        l10n.matrixCholeskyNotPositive,
      );
      expect(
        Decomposition.cholesky.description(l10n, complex),
        l10n.matrixCholeskyNotPositiveComplex,
      );
    });
  });
}
