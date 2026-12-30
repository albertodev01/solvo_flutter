import 'dart:math' as math;

import 'package:equations/equations.dart' show ComplexMatrix;
import 'package:solvo_solvers_repository/solvo_solvers_repository.dart';
import 'package:test/test.dart';

import '../utils/matrices.dart';

void main() {
  /// The complex example of the design.
  const hermitian = [
    ['4', '1+i', '2', '0', '-1+1.5i'],
    ['1-i', '3', 'i', '-1', '0'],
    ['2', '-i', '5', '1+2i', '0'],
    ['0', '-1', '1-2i', '6', '2-0.5i'],
    ['-1-1.5i', '0', '0', '2+0.5i', '12.5'],
  ];

  Map<String, List<List<String>>> factorsOf(
    MatrixAnalysis analysis,
    Decomposition decomposition,
  ) {
    return {
      for (final MatrixFactor(:name, :texts)
          in analysis.decompositions[decomposition]!)
        name: texts,
    };
  }

  group('MatrixAnalyzer', () {
    test('finds the properties of a real matrix', () {
      final analysis = analyzeMatrix();

      expect(analysis.isComplex, isFalse);
      expect(analysis.determinantText, '11');
      expect(analysis.rank, 2);
      expect(analysis.traceText, '7');
      expect(analysis.isSymmetric, isTrue);
      expect(analysis.isDiagonal, isFalse);
      expect(analysis.eigenvalueTexts, ['2.38197', '4.61803']);
      expect(analysis.characteristicPolynomialText, 'λ² - 7λ + 11');
    });

    test('hides the rounding errors of a Hermitian matrix', () {
      final analysis = analyzeMatrix(hermitian);

      expect(analysis.isComplex, isTrue);
      expect(analysis.isSymmetric, isTrue);
      expect(analysis.determinantText, '1418.5');
      expect(analysis.eigenvalueTexts, [
        '0.891214',
        '2.73187',
        '5.44781',
        '7.91182',
        '13.5173',
      ]);
      expect(
        analysis.characteristicPolynomialText,
        'λ⁵ - 30.5λ⁴ + 323.5λ³ - 1458.5λ² + 2655.5λ - 1418.5',
      );
    });

    test('does not call a complex symmetric matrix Hermitian', () {
      final analysis = analyzeMatrix(const [
        ['1', 'i'],
        ['i', '1'],
      ]);

      expect(analysis.isSymmetric, isFalse);
      expect(
        analysis.decompositions,
        isNot(contains(Decomposition.cholesky)),
      );
    });

    test('transposes and inverts the matrix', () {
      final analysis = analyzeMatrix(const [
        ['1', '2i'],
        ['0', '4'],
      ]);

      expect(analysis.transpose.name, 'Aᵀ');
      expect(analysis.transpose.texts, [
        ['1', '0'],
        ['2i', '4'],
      ]);
      expect(analysis.inverse?.name, 'A⁻¹');
      expect(analysis.inverse?.texts, [
        ['1', '-0.5i'],
        ['0', '0.25'],
      ]);
    });

    test('has exact zeros for a singular matrix', () {
      final analysis = analyzeMatrix(
        List.generate(
          5,
          (row) => List.generate(5, (column) => '${row + column + 1}'),
        ),
      );

      expect(analysis.determinantText, '0');
      expect(analysis.rank, 2);
      expect(analysis.inverse, isNull);
      expect(
        analysis.eigenvalueTexts.where((value) => value == '0'),
        hasLength(3),
      );
      expect(analysis.characteristicPolynomialText, 'λ⁵ - 25λ⁴ - 50λ³');
    });

    test('writes every kind of coefficient', () {
      String polynomialOf(List<List<String>> rows) {
        return analyzeMatrix(rows).characteristicPolynomialText;
      }

      expect(
        polynomialOf(const [
          ['0', '-1'],
          ['1', '0'],
        ]),
        'λ² + 1',
      );
      expect(
        polynomialOf(const [
          ['1', '0'],
          ['0', '0'],
        ]),
        'λ² - λ',
      );
      expect(
        polynomialOf(const [
          ['i', '0'],
          ['0', '2'],
        ]),
        'λ² + (-2 - i)λ + 2i',
      );
      expect(
        polynomialOf(const [
          ['i', '0'],
          ['0', '0'],
        ]),
        'λ² - iλ',
      );
    });

    test('sorts complex eigenvalues', () {
      final analysis = analyzeMatrix(const [
        ['0', '-1', '0'],
        ['1', '0', '0'],
        ['0', '0', '-3'],
      ]);

      expect(analysis.eigenvalueTexts, ['-3', '-i', 'i']);
    });

    test('sorts the rows in the LU decomposition', () {
      final factors = factorsOf(
        analyzeMatrix(const [
          ['0', '2'],
          ['4', '6'],
        ]),
        Decomposition.lu,
      );

      expect(factors, {
        'P': [
          ['0', '1'],
          ['1', '0'],
        ],
        'L': [
          ['1', '0'],
          ['0', '1'],
        ],
        'U': [
          ['4', '6'],
          ['0', '2'],
        ],
      });
    });

    test('finds the factors of QR and SVD', () {
      final analysis = analyzeMatrix(const [
        ['0', '-3'],
        ['2', '0'],
      ]);

      expect(factorsOf(analysis, Decomposition.qr).keys, ['Q', 'R']);
      final svd = factorsOf(analysis, Decomposition.svd);
      expect(svd.keys, ['U', 'Σ', 'Vᵀ']);
      expect(svd['Σ'], [
        ['3', '0'],
        ['0', '2'],
      ]);
    });

    test('multiplies the factors of SVD in the right order', () {
      // With U, Σ and V instead of its transpose, the sign would be wrong.
      final svd =
          factorsOf(
            analyzeMatrix(const [
              ['0', '1', '0'],
              ['0', '0', '2'],
              ['3', '0', '0'],
            ]),
            Decomposition.svd,
          ).map(
            (name, rows) => MapEntry(
              name,
              rows.map((row) => row.map(double.parse).toList()).toList(),
            ),
          );
      double productAt(int row, int column) {
        return [0, 1, 2].fold(0, (sum, index) {
          return sum +
              svd['U']![row][index] *
                  svd['Σ']![index][index] *
                  svd['Vᵀ']![index][column];
        });
      }

      expect(productAt(0, 1), 1);
      expect(productAt(1, 2), 2);
      expect(productAt(2, 0), 3);
      expect(productAt(1, 0), 0);
    });

    test('has the Cholesky decomposition only when it exists', () {
      expect(factorsOf(analyzeMatrix(), Decomposition.cholesky), {
        'L': [
          ['2', '0'],
          ['0.5', '1.6583'],
        ],
        'Lᵀ': [
          ['2', '0.5'],
          ['0', '1.6583'],
        ],
      });
      expect(
        factorsOf(analyzeMatrix(hermitian), Decomposition.cholesky).keys,
        ['L', 'Lᴴ'],
      );

      const notSymmetric = [
        ['4', '9'],
        ['1', '3'],
      ];
      const notPositive = [
        ['1', '2'],
        ['2', '1'],
      ];
      for (final rows in [notSymmetric, notPositive]) {
        expect(
          analyzeMatrix(rows).decompositions,
          isNot(contains(Decomposition.cholesky)),
        );
      }
    });

    test('has real eigenvectors for real eigenvalues', () {
      final factors = factorsOf(
        analyzeMatrix(const [
          ['1', '2', '3'],
          ['1', '2', '3'],
          ['4', '5', '6'],
        ]),
        Decomposition.eigen,
      );

      expect(factors.keys, ['V', 'D', 'V⁻¹']);
      expect(
        factors.values.expand((rows) => rows).expand((row) => row),
        everyElement(isNot(contains('i'))),
      );
    });

    test('has a diagonal matrix for complex eigenvalues', () {
      final d = factorsOf(
        analyzeMatrix(const [
          ['0', '-1'],
          ['1', '0'],
        ]),
        Decomposition.eigen,
      )['D']!;

      expect([d[0][1], d[1][0]], ['0', '0']);
      expect({d[0][0], d[1][1]}, {'i', '-i'});
    });

    test('has no eigendecomposition without enough eigenvectors', () {
      expect(
        analyzeMatrix(const [
          ['1', '1'],
          ['0', '1'],
        ]).decompositions,
        isNot(contains(Decomposition.eigen)),
      );
    });

    test('works with zeros and with the largest values', () {
      final zero = analyzeMatrix(List.filled(2, const ['0', '0']));
      expect(zero.isDiagonal, isTrue);
      expect(zero.characteristicPolynomialText, 'λ²');

      final large = analyzeMatrix(
        List.generate(
          5,
          (row) => List.generate(5, (column) => row == column ? '1e50' : '1'),
        ),
      );
      expect(large.determinantText, '1×10²⁵⁰');
    });
  });

  group('MatrixAnalyzer with random matrices', () {
    const maxSize = 5;
    const runs = 60;

    ComplexMatrix matrixOf(List<List<Complex>> rows) {
      return ComplexMatrix.fromData(
        rows: rows.length,
        columns: rows.length,
        data: rows,
      );
    }

    /// Multiplies the [factors] in order.
    ComplexMatrix product(Iterable<MatrixFactor> factors) {
      return factors
          .map((factor) => matrixOf(factor.values))
          .reduce((a, b) => a * b);
    }

    void expectSame(
      ComplexMatrix actual,
      ComplexMatrix expected, {
      required String reason,
    }) {
      final size = expected.flattenData.map((value) => value.abs());
      final tolerance = 1e-6 * math.max(1, size.reduce(math.max));

      for (final (index, value) in actual.flattenData.indexed) {
        expect(
          (value - expected.flattenData[index]).abs(),
          lessThan(tolerance),
          reason: reason,
        );
      }
    }

    /// Calls [check] with many matrices: real, complex and Hermitian ones.
    void forEachMatrix(
      void Function(ComplexMatrix matrix, MatrixAnalysis analysis) check,
    ) {
      final random = math.Random(3);
      double next() => random.nextInt(11) - 5.0;

      for (var size = 1; size <= maxSize; size++) {
        for (var run = 0; run < runs; run++) {
          final isComplex = run.isOdd;
          final values = matrixOf(
            List.generate(
              size,
              (_) => List.generate(
                size,
                (_) => Complex(next(), isComplex ? next() : 0),
              ),
            ),
          );
          // A matrix by its conjugate transpose is Hermitian.
          final matrix = run % 3 == 0
              ? values * values.conjugateTranspose()
              : values;

          check(
            matrix,
            const MatrixAnalyzer().analyze(matrix.toListOfList()),
          );
        }
      }
    }

    test('rebuilds them from the factors of each decomposition', () {
      final found = <Decomposition>{};

      forEachMatrix((matrix, analysis) {
        for (final MapEntry(:key, :value) in analysis.decompositions.entries) {
          found.add(key);
          // The rows of the LU decomposition are swapped: P · A = L · U.
          final isLu = key == Decomposition.lu;
          final expected = isLu
              ? matrixOf(value.first.values) * matrix
              : matrix;

          expectSame(
            product(isLu ? value.skip(1) : value),
            expected,
            reason: '${key.name} of $matrix',
          );
        }
      });

      expect(found, Decomposition.values.toSet());
    });

    test('has the identity as the product with the inverse', () {
      forEachMatrix((matrix, analysis) {
        final inverse = analysis.inverse;
        expect(inverse == null, analysis.rank < matrix.rowCount);
        if (inverse != null) {
          expectSame(
            matrix * matrixOf(inverse.values),
            ComplexMatrix.diagonal(
              rows: matrix.rowCount,
              columns: matrix.rowCount,
              diagonalValue: const Complex.fromReal(1),
            ),
            reason: 'inverse of $matrix',
          );
        }
      });
    });
  });
}
