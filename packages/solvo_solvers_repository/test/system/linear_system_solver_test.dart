import 'dart:math' as math;

import 'package:equations/equations.dart';
import 'package:solvo_solvers_repository/solvo_solvers_repository.dart';
import 'package:test/test.dart';

import '../utils/systems.dart';

void main() {
  const solver = LinearSystemSolver();
  const threeRows = [
    ['2', '1', '-1', '8'],
    ['-3', '-1', '2', '-11'],
    ['-2', '1', '2', '-3'],
  ];
  const complexRows = [
    ['2+i', '1', '-i', '1+4i'],
    ['1', '3-i', '2', '9-8i'],
    ['0', '2i', '4', '2-2i'],
  ];
  const hermitianRows = [
    ['4', '1+i', '6+i'],
    ['1-i', '3', '4-i'],
  ];
  const direct = [SystemMethod.gauss, SystemMethod.lu];
  final iterative = SystemMethod.values.where((method) => method.isIterative);

  SystemFailure fail(
    List<List<String>> rows, {
    SystemMethod method = SystemMethod.gauss,
    IterationSettings? settings,
  }) {
    return solver.solve(createSystem(rows), method: method, settings: settings)
        as SystemFailure;
  }

  group('LinearSystemSolver', () {
    test('finds the same solution with every method', () {
      for (final method in SystemMethod.values) {
        final solution = solveSystem(method: method);

        expect(solution.method, method);
        expect(solution.texts, ['x₁ = 1', 'x₂ = 1'], reason: method.label);
        expect(solution.determinantText, '11');
      }
    });

    test('finds the same solutions as the package', () {
      final random = math.Random(7);

      for (var size = 2; size <= 5; size++) {
        for (var run = 0; run < 20; run++) {
          final matrix = List.generate(
            size * size,
            (_) => random.nextInt(19) - 9.0,
          );
          final known = List.generate(size, (_) => random.nextInt(19) - 9.0);
          final expected = GaussianElimination(
            matrix: RealMatrix.fromFlattenedData(
              rows: size,
              columns: size,
              data: matrix,
            ),
            knownValues: known,
          );
          final system = LinearSystem(
            coefficients: List.generate(
              size,
              (row) => matrix
                  .sublist(row * size, (row + 1) * size)
                  .map(Complex.fromReal)
                  .toList(),
            ),
            knownValues: known.map(Complex.fromReal).toList(),
          );
          if (system.matrix.rank() < size) {
            continue;
          }

          for (final method in direct) {
            final result = solver.solve(system, method: method);
            final values = (result as SystemSolution).values;
            for (final (index, value) in expected.solve().indexed) {
              expect(values[index].real, closeTo(value, 1e-8));
              expect(values[index].imaginary, 0);
            }
          }
        }
      }
    });

    test('finds values that satisfy random systems', () {
      final random = math.Random(5);
      final solved = <SystemMethod>{};
      double next() => random.nextInt(19) - 9.0;

      for (var size = 2; size <= 5; size++) {
        for (var run = 0; run < 60; run++) {
          final isComplex = run.isOdd;
          Complex nextValue() => Complex(next(), isComplex ? next() : 0);
          final values = List.generate(
            size,
            (_) => List.generate(size, (_) => nextValue()),
          );
          // The iterative methods need large values on the diagonal, and the
          // Cholesky decomposition a Hermitian matrix.
          final coefficients = run % 3 == 0
              ? List.generate(
                  size,
                  (row) => List.generate(
                    size,
                    (column) => row == column
                        ? const Complex.fromReal(200)
                        : values[row][column] + values[column][row].conjugate(),
                  ),
                )
              : values;
          final system = LinearSystem(
            coefficients: coefficients,
            knownValues: List.generate(size, (_) => nextValue()),
          );

          for (final method in SystemMethod.values) {
            final result = solver.solve(system, method: method);
            if (result is SystemSolution) {
              solved.add(method);
              for (final (row, values) in system.coefficients.indexed) {
                final terms = values.indexed.map(
                  (entry) => entry.$2 * result.values[entry.$1],
                );
                final sum = terms.reduce((sum, term) => sum + term);

                expect(
                  (sum - system.knownValues[row]).abs(),
                  lessThan(1e-6),
                  reason: '${method.name}: ${system.label}',
                );
              }
            }
          }
        }
      }

      expect(solved, SystemMethod.values.toSet());
    });

    test('solves complex systems with the direct methods', () {
      for (final method in direct) {
        final solution = solveSystem(rows: complexRows, method: method);

        expect(solution.texts, ['x₁ = 1 + 2i', 'x₂ = 3 - i', 'x₃ = -2i']);
        expect(solution.determinantText, '30 - 4i');
        expect(solution.residualText, '0');
        expect(solution.plot, isNull);
      }

      final solution = solveSystem(
        rows: hermitianRows,
        method: SystemMethod.cholesky,
      );
      expect(solution.summary, 'x = (1.3, 0.9+0.1i)');
      expect(solution.determinantText, '10');
    });

    test('shows the elimination and how each unknown comes from it', () {
      final work = solveSystem(rows: threeRows).work as DirectWork;

      expect(work.formula, isNull);
      expect(work.factors.single.isAugmented, isTrue);
      expect(work.factors.single.texts, [
        ['-3', '-1', '2', '-11'],
        ['0', '1.6667', '0.66667', '4.3333'],
        ['0', '0', '0.2', '-0.2'],
      ]);
      expect(work.lines, [
        'x₃ = -0.2 / 0.2 = -1',
        'x₂ = (4.333 - 0.6667x₃) / 1.667 = 3',
        'x₁ = (-11 + x₂ - 2x₃) / -3 = 2',
      ]);
    });

    test('does not write divisions by one', () {
      final work =
          solveSystem(
                rows: [
                  ['1', '2', '4'],
                  ['0', '1', '1'],
                ],
              ).work
              as DirectWork;

      expect(work.lines, ['x₂ = 1', 'x₁ = 4 - 2x₂ = 2']);
    });

    test('has parentheses around complex values that are divided', () {
      final work =
          solveSystem(
                rows: [
                  ['1+i', '0', '2'],
                  ['0', '2', '2+4i'],
                ],
              ).work
              as DirectWork;

      expect(work.lines, [
        'x₂ = (2+4i) / 2 = 1+2i',
        'x₁ = 2 / (1+i) = 1-i',
      ]);
    });

    test('shows the LU factors with the order of the rows', () {
      final work =
          solveSystem(rows: threeRows, method: SystemMethod.lu).work
              as DirectWork;

      expect(work.factors.map((factor) => factor.name), ['L', 'U']);
      expect(work.formula, 'P · A = L · U');
      expect(work.rowOrder, '2, 3, 1');
      expect(work.lines, [
        'L · y = P · b  →  y = (-11, 4.333, -0.2)',
        'U · x = y  →  x = (2, 3, -1)',
      ]);
    });

    test('has no order when the rows do not move', () {
      final work = solveSystem(method: SystemMethod.lu).work as DirectWork;

      expect(work.formula, 'A = L · U');
      expect(work.rowOrder, isNull);
      expect(work.lines.first, 'L · y = b  →  y = (5, 2.75)');
    });

    test('shows the Cholesky factors', () {
      final real =
          solveSystem(method: SystemMethod.cholesky).work as DirectWork;
      final complex =
          solveSystem(
                rows: hermitianRows,
                method: SystemMethod.cholesky,
              ).work
              as DirectWork;

      expect(real.factors.map((factor) => factor.name), ['L', 'Lᵀ']);
      expect(real.formula, 'A = L · Lᵀ');
      expect(real.lines, [
        'L · y = b  →  y = (2.5, 1.658)',
        'Lᵀ · x = y  →  x = (1, 1)',
      ]);
      expect(complex.factors.map((factor) => factor.name), ['L', 'Lᴴ']);
      expect(complex.formula, 'A = L · Lᴴ');
    });

    test('keeps every step of the iterative methods', () {
      final solution = solveSystem(
        method: SystemMethod.jacobi,
        settings: const IterationSettings(starts: [1, 2], tolerance: 0.1),
      );
      final work = solution.work as IterativeWork;

      expect(
        work.steps.first,
        const IterationStep(values: [Complex.fromReal(1), Complex.fromReal(2)]),
      );
      expect(
        work.steps[1].values,
        const [Complex.fromReal(0.75), Complex.fromReal(1)],
      );
      expect(work.steps[1].change, 1);
      expect(work.steps.last.change, lessThan(0.11));
      expect(work.isDominant, isTrue);
    });

    test('gets to the same values as the real solvers of the package', () {
      const tolerance = 1e-10;
      final matrix = RealMatrix.fromData(
        rows: 2,
        columns: 2,
        data: const [
          [4, 1],
          [1, 3],
        ],
      );
      final solvers = <SystemMethod, SystemSolver>{
        SystemMethod.jacobi: JacobiSolver(
          matrix: matrix,
          knownValues: const [5, 4],
          x0: const [0, 0],
        ),
        SystemMethod.gaussSeidel: GaussSeidelSolver(
          matrix: matrix,
          knownValues: const [5, 4],
        ),
        SystemMethod.sor: SORSolver(
          matrix: matrix,
          knownValues: const [5, 4],
          w: 1.1,
        ),
      };

      for (final MapEntry(key: method, value: solver) in solvers.entries) {
        final work =
            solveSystem(
                  method: method,
                  settings: const IterationSettings(
                    starts: [0, 0],
                    relaxation: 1.1,
                    // The default, but here it must be the same as above.
                    // ignore: avoid_redundant_argument_values
                    tolerance: tolerance,
                  ),
                ).work
                as IterativeWork;

        expect(
          work.steps.last.values,
          solver.solve().map(Complex.fromReal),
          reason: method.label,
        );
      }
    });

    test('solves systems with complex values with the iterative methods', () {
      for (final method in iterative) {
        final solution = solveSystem(
          rows: complexRows,
          method: method,
          settings: const IterationSettings(starts: [0, 0, 0], maxSteps: 500),
        );
        final work = solution.work as IterativeWork;

        expect(work.isDominant, isTrue);
        for (final (index, expected) in const [
          Complex(1, 2),
          Complex(3, -1),
          Complex(0, -2),
        ].indexed) {
          expect(
            (solution.values[index] - expected).abs(),
            lessThan(1e-8),
            reason: method.label,
          );
        }
      }
    });

    test('has a plot for two unknowns with real values', () {
      expect(solveSystem(rows: threeRows).plot, isNull);
      expect(
        solveSystem(
          rows: [
            ['1', '0', '2000000'],
            ['0', '1', '1'],
          ],
        ).plot,
        isNull,
      );

      final plot = solveSystem(
        rows: [
          ['2', '1', '5'],
          ['1', '-1', '1'],
        ],
      ).plot;
      expect(plot?.solution, (x: 2.0, y: 1.0));
      expect(plot?.solutionLabel, 'x₁ = 2, x₂ = 1');
    });

    test('keeps values of very different sizes', () {
      for (final method in SystemMethod.values) {
        final solution = solveSystem(
          rows: [
            ['1', '0', '1e14'],
            ['0', '1', '1'],
          ],
          method: method,
        );

        expect(solution.values, const [
          Complex.fromReal(100000000000000),
          Complex.fromReal(1),
        ], reason: method.label);
      }
    });

    test('hides the rounding errors', () {
      final solution = solveSystem(
        rows: [
          ['0.1', '0.2', '0.1'],
          ['0.3', '0.1', '0.3'],
        ],
      );

      expect(solution.texts, ['x₁ = 1', 'x₂ = 0']);
      expect(solution.residualText, '0');
    });

    test('keeps small values that are not rounding errors', () {
      for (final method in direct) {
        final solution = solveSystem(
          rows: [
            ['1', '1', '1.00000001'],
            ['0', '1', '1'],
          ],
          method: method,
        );

        expect(solution.values.first.real, closeTo(1e-8, 1e-15));
      }
    });

    test('hides the last changes of the iterative methods', () {
      for (final method in iterative) {
        final solution = solveSystem(
          rows: [
            ['4', '1', '4'],
            ['1', '3', '1'],
          ],
          method: method,
        );

        expect(solution.values.last, const Complex.zero());
      }
    });

    test('tells apart no solution and infinitely many', () {
      const noSolution = [
        ['1', '3', '1'],
        ['0.1', '0.3', '5'],
      ];
      const manySolutions = [
        ['1', '3', '1'],
        ['0.1', '0.3', '0.1'],
      ];

      for (final method in [...direct, ...iterative]) {
        expect(
          fail(noSolution, method: method).reason,
          SystemFailureReason.noSolution,
        );
        expect(
          fail(manySolutions, method: method).reason,
          SystemFailureReason.manySolutions,
        );
      }
      // Without known values, zero is always a solution.
      expect(
        fail([
          ['1', '1', '0'],
          ['1', '1', '0'],
        ]).reason,
        SystemFailureReason.manySolutions,
      );
    });

    test('finds contradictions of any size', () {
      for (final scale in ['1e-30', '1e30']) {
        expect(
          fail([
            ['1', '1', scale],
            ['1', '1', '-$scale'],
          ]).reason,
          SystemFailureReason.noSolution,
        );
      }
    });

    test('says what the Cholesky method needs', () {
      SystemFailureReason reasonFor(List<List<String>> rows) {
        return fail(rows, method: SystemMethod.cholesky).reason;
      }

      expect(reasonFor(threeRows), SystemFailureReason.notSymmetric);
      expect(
        reasonFor([
          ['4', '1+i', '1'],
          ['1+i', '3', '1'],
        ]),
        SystemFailureReason.notHermitian,
      );
      expect(
        reasonFor([
          ['1', '2', '1'],
          ['2', '1', '1'],
        ]),
        SystemFailureReason.notPositive,
      );
      expect(
        reasonFor([
          ['1', '2i', '1'],
          ['-2i', '1', '1'],
        ]),
        SystemFailureReason.notPositiveComplex,
      );
    });

    test('has no iterative method with a zero on the diagonal', () {
      for (final method in iterative) {
        expect(
          fail([
            ['0', '1', '1'],
            ['1', '0', '1'],
          ], method: method).reason,
          SystemFailureReason.zeroOnDiagonal,
        );
      }
    });

    test('stops when the values do not converge', () {
      const settings = IterationSettings(starts: [0, 0], maxSteps: 7);
      const rows = [
        ['1', '2', '3'],
        ['3', '1', '4'],
      ];

      for (final method in iterative) {
        expect(
          fail(rows, method: method, settings: settings),
          SystemFailure(
            method: method,
            reason: SystemFailureReason.notConverged,
            stepCount: 7,
          ),
        );
      }
    });

    test('stops when the values are too large', () {
      final failure = fail(
        [
          ['1', '1e50', '1'],
          ['1e50', '1', '1'],
        ],
        method: SystemMethod.jacobi,
      );

      expect(failure.reason, SystemFailureReason.notConverged);
      expect(failure.stepCount, inInclusiveRange(2, 10));
    });
  });
}
