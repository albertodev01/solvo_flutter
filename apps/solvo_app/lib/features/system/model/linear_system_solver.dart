import 'dart:math' as math;
import 'dart:ui' show Offset;

import 'package:equations/equations.dart'
    show
        Complex,
        ComplexMatrix,
        GaussSeidelSolver,
        JacobiSolver,
        RealMatrix,
        SORSolver,
        SystemSolver,
        SystemSolverException;
import 'package:solvo_app/features/app/extensions/complex_extension.dart';
import 'package:solvo_app/features/app/extensions/complex_matrix_extension.dart';
import 'package:solvo_app/features/app/extensions/double_extension.dart';
import 'package:solvo_app/features/app/model/matrix_factor.dart';
import 'package:solvo_app/features/system/formatter/system_formatter.dart';
import 'package:solvo_app/features/system/model/iteration_settings.dart';
import 'package:solvo_app/features/system/model/iteration_step.dart';
import 'package:solvo_app/features/system/model/linear_system.dart';
import 'package:solvo_app/features/system/model/system_method.dart';
import 'package:solvo_app/features/system/model/system_plot.dart';
import 'package:solvo_app/features/system/model/system_result.dart';
import 'package:solvo_app/features/system/model/system_work.dart';
import 'package:solvo_equations_painter/solvo_equations_painter.dart'
    show GraphViewport;

/// {@template linear_system_solver}
/// Solves a [LinearSystem] with one of the [SystemMethod]s, and keeps how it
/// got there.
///
/// The solvers of the `equations` package only take real values. The direct
/// methods use its decompositions, which also exist for complex matrices, and
/// calculate the unknowns from the triangular factors.
/// {@endtemplate}
final class LinearSystemSolver {
  /// {@macro linear_system_solver}
  const new();

  /// The result of a sum is a rounding error when it is this small compared to
  /// what was added.
  static const _sumNoise = 1e-14;

  /// The same as [_sumNoise], for the values of the iterative methods, which
  /// are only as precise as the user wants. This is the largest one.
  static const _maxIterationNoise = 1e-9;

  /// How many digits the values in the lines of a [DirectWork] are rounded to,
  /// when the system is real and when it isn't.
  static const ({int real, int complex}) _lineDigits = (real: 4, complex: 3);

  /// Solves [system] with [method], whose values must not be larger than what
  /// a cell can have.
  ///
  /// The [settings] are only used by the iterative methods. By default, they
  /// start from zero.
  SystemResult solve(
    LinearSystem system, {
    required SystemMethod method,
    IterationSettings? settings,
  }) {
    final reason = _findProblem(system, method);
    if (reason != null) {
      return SystemFailure(method: method, reason: reason);
    }

    return switch (method) {
      SystemMethod.gauss || SystemMethod.lu => _solveWithRows(system, method),
      SystemMethod.cholesky => _solveWithCholesky(system),
      _ => _iterate(
        system,
        method: method,
        settings:
            settings ?? IterationSettings(starts: List.filled(system.size, 0)),
      ),
    };
  }

  /// Why [method] can't solve [system], or null when it can try.
  SystemFailureReason? _findProblem(LinearSystem system, SystemMethod method) {
    final LinearSystem(:matrix, :size) = system;

    if (method.isIterative && !system.isReal) {
      return SystemFailureReason.notReal;
    }
    if (method == SystemMethod.cholesky) {
      final reason = _findCholeskyProblem(matrix);
      if (reason != null) {
        return reason;
      }
    }

    final rank = matrix.rank();
    if (rank < size) {
      return _augmentedRank(system) > rank
          ? SystemFailureReason.noSolution
          : SystemFailureReason.manySolutions;
    }

    final hasZero = Iterable<int>.generate(
      size,
    ).any((index) => system.coefficients[index][index].isZero);
    return method.isIterative && hasZero
        ? SystemFailureReason.zeroOnDiagonal
        : null;
  }

  /// The package doesn't notice when the matrix isn't Hermitian: the factors
  /// would then be wrong.
  SystemFailureReason? _findCholeskyProblem(ComplexMatrix matrix) {
    final isReal = matrix.isReal;
    if (!matrix.isHermitian) {
      return isReal
          ? SystemFailureReason.notSymmetric
          : SystemFailureReason.notHermitian;
    }

    try {
      matrix.choleskyDecomposition();
      return null;
    } on SystemSolverException {
      return isReal
          ? SystemFailureReason.notPositive
          : SystemFailureReason.notPositiveComplex;
    }
  }

  /// The rank of the coefficients together with the known values. It is larger
  /// than the one of the coefficients when there is no solution.
  int _augmentedRank(LinearSystem system) {
    final LinearSystem(:coefficients, :knownValues, :size) = system;
    final largest = knownValues.map((value) => value.abs()).reduce(math.max);

    // Multiplying a column doesn't change the rank, while a column much larger
    // or smaller than the others would look like a rounding error, or make
    // them look like one.
    final scale = largest == 0 ? 0 : system.matrix.largestSize / largest;
    final rows = coefficients.indexed.map((entry) {
      final (row, values) = entry;
      final known = knownValues[row] * Complex.fromReal(scale.toDouble());
      return [...values, known];
    });

    return ComplexMatrix.fromData(
      rows: size,
      columns: size + 1,
      data: rows.toList(),
    ).rank();
  }

  /// Solves [system] by combining its equations, which is what both the Gauss
  /// and the LU methods do.
  SystemSolution _solveWithRows(LinearSystem system, SystemMethod method) {
    final size = system.size;
    final [lower, upper, permutation] = system.matrix.luDecomposition();
    final order = permutation
        .toListOfList()
        .map((row) => row.indexWhere((value) => !value.isZero))
        .toList();
    final known = order.map((row) => system.knownValues[row]).toList();
    final reduced = _substitute(lower, known, isLower: true);
    final values = _substitute(upper, reduced, isLower: false);

    if (method == SystemMethod.gauss) {
      return _solution(
        system,
        method: method,
        values: values,
        work: DirectWork(
          factors: [_augment(upper, reduced)],
          lines: _backSubstitution(system, upper, reduced, values),
        ),
      );
    }

    final hasOrder = Iterable<int>.generate(
      size,
    ).any((index) => order[index] != index);
    final digits = _digitsOf(system);
    final right = hasOrder ? 'P · b' : 'b';
    final reducedText = formatVector(reduced, digits: digits);
    return _solution(
      system,
      method: method,
      values: values,
      work: DirectWork(
        factors: [lower.toFactor('L'), upper.toFactor('U')],
        formula: hasOrder ? 'P · A = L · U' : 'A = L · U',
        rowOrder: hasOrder ? order.map((row) => row + 1).join(', ') : null,
        lines: [
          'L · y = $right  →  y = $reducedText',
          'U · x = y  →  x = ${formatVector(values, digits: digits)}',
        ],
      ),
    );
  }

  SystemSolution _solveWithCholesky(LinearSystem system) {
    final matrix = system.matrix;
    final [lower, upper] = matrix.choleskyDecomposition();
    final reduced = _substitute(lower, system.knownValues, isLower: true);
    final values = _substitute(upper, reduced, isLower: false);
    final upperName = matrix.isReal ? 'Lᵀ' : 'Lᴴ';
    final digits = _digitsOf(system);

    return _solution(
      system,
      method: SystemMethod.cholesky,
      values: values,
      work: DirectWork(
        factors: [lower.toFactor('L'), upper.toFactor(upperName)],
        formula: 'A = L · $upperName',
        lines: [
          'L · y = b  →  y = ${formatVector(reduced, digits: digits)}',
          '$upperName · x = y  →  x = ${formatVector(values, digits: digits)}',
        ],
      ),
    );
  }

  /// Makes one step at a time, to keep the values of all of them.
  SystemResult _iterate(
    LinearSystem system, {
    required SystemMethod method,
    required IterationSettings settings,
  }) {
    final matrix = _toReal(system.matrix);
    final steps = [IterationStep(values: settings.starts)];

    for (var count = 1; count <= settings.maxSteps; count++) {
      final previous = steps.last.values;
      final values = _nextValues(
        system,
        matrix: matrix,
        method: method,
        previous: previous,
        relaxation: settings.relaxation,
      );
      if (values == null) {
        return SystemFailure(
          method: method,
          reason: SystemFailureReason.notConverged,
          stepCount: count,
        );
      }

      final change = values.indexed
          .map((entry) => (entry.$2 - previous[entry.$1]).abs())
          .reduce(math.max);
      final largest = values.map((value) => value.abs()).reduce(math.max);
      steps.add(IterationStep(values: values, change: change));

      // The package stops in the same way.
      if (change <= settings.tolerance * math.max(1, largest)) {
        return _solution(
          system,
          method: method,
          values: _withoutIterationNoise(
            system,
            values,
            noise: math.min(settings.tolerance, _maxIterationNoise),
          ),
          work: IterativeWork(
            steps: steps,
            isDominant: SystemSolver.isDiagonallyDominant(matrix),
          ),
        );
      }
    }

    return SystemFailure(
      method: method,
      reason: SystemFailureReason.notConverged,
      stepCount: settings.maxSteps,
    );
  }

  /// Removes the [values] that are rounding errors compared to the terms of
  /// their own equation. The other unknowns can have a very different size.
  List<Complex> _withoutIterationNoise(
    LinearSystem system,
    List<double> values, {
    required double noise,
  }) {
    return values.indexed.map((entry) {
      final (row, value) = entry;
      final coefficients = system.coefficients[row];
      final scale = coefficients.indexed
          .where((entry) => entry.$1 != row)
          .map((entry) => entry.$2.abs() * values[entry.$1].abs())
          .fold(system.knownValues[row].abs(), (sum, term) => sum + term);

      return Complex.fromReal(
        value,
      ).withoutNoise(noise * scale / coefficients[row].abs());
    }).toList();
  }

  /// The values after one step from the [previous] ones, or null when they are
  /// too large for a [double].
  List<double>? _nextValues(
    LinearSystem system, {
    required RealMatrix matrix,
    required SystemMethod method,
    required List<double> previous,
    required double relaxation,
  }) {
    final known = system.knownValues.map((value) => value.real).toList();

    // With this precision, the solvers always stop after one step.
    const precision = double.maxFinite;
    final solver = switch (method) {
      SystemMethod.jacobi => JacobiSolver(
        matrix: matrix,
        knownValues: known,
        x0: previous,
        precision: precision,
        maxSteps: 1,
      ),
      SystemMethod.gaussSeidel => GaussSeidelSolver(
        matrix: matrix,
        knownValues: known,
        x0: previous,
        precision: precision,
        maxSteps: 1,
      ),
      _ => SORSolver(
        matrix: matrix,
        knownValues: known,
        x0: previous,
        w: relaxation,
        precision: precision,
        maxSteps: 1,
      ),
    };

    try {
      return solver.solve();
    } on SystemSolverException {
      return null;
    }
  }

  /// Adds to the [values] what the page shows for every method.
  SystemSolution _solution(
    LinearSystem system, {
    required SystemMethod method,
    required List<Complex> values,
    required SystemWork work,
  }) {
    final matrix = system.matrix;
    final determinant = matrix.determinant();
    // The one of a Hermitian matrix is always real.
    final isReal = matrix.isReal || matrix.isHermitian;

    return SystemSolution(
      method: method,
      system: system,
      values: values,
      determinant: (isReal ? Complex.fromReal(determinant.real) : determinant)
          .format(),
      residual: _residual(system, values),
      work: work,
      plot: _plot(system, values),
    );
  }

  /// The length of `A · x - b`.
  String _residual(LinearSystem system, List<Complex> values) {
    var squares = 0.0;
    var largest = 0.0;

    for (final (row, coefficients) in system.coefficients.indexed) {
      final known = system.knownValues[row];
      var difference = -known;
      var scale = known.abs();
      for (final (column, coefficient) in coefficients.indexed) {
        final product = coefficient * values[column];
        difference += product;
        scale += product.abs();
      }
      squares += math.pow(difference.abs(), 2);
      largest = math.max(largest, scale);
    }

    final residual = math.sqrt(squares);
    return (residual <= largest * matrixNoise ? 0.0 : residual).format(
      digits: 3,
    );
  }

  SystemPlot? _plot(LinearSystem system, List<Complex> values) {
    if (system.size != 2 || !system.isReal) {
      return null;
    }

    final solution = Offset(values.first.real, values.last.real);
    const limit = GraphViewport.maxCoordinate;
    if (solution.dx.abs() > limit || solution.dy.abs() > limit) {
      return null;
    }

    final labels = values.indexed.map(
      (entry) => '${formatUnknown(entry.$1)} = ${entry.$2.format()}',
    );
    return SystemPlot.fromSystem(
      system,
      solution: solution,
      solutionLabel: labels.join(', '),
    );
  }

  /// Solves the system with a [triangle] in place of the coefficients, one
  /// unknown at a time: from the first when it [isLower], or from the last.
  List<Complex> _substitute(
    ComplexMatrix triangle,
    List<Complex> known, {
    required bool isLower,
  }) {
    final size = known.length;
    final values = List.filled(size, const Complex.zero());
    final order = List.generate(
      size,
      (index) => isLower ? index : size - 1 - index,
    );

    for (final (step, row) in order.indexed) {
      var sum = known[row];
      var scale = sum.abs();
      for (final column in order.take(step)) {
        final product = triangle(row, column) * values[column];
        sum -= product;
        scale += product.abs();
      }

      final value = sum.withoutNoise(scale * _sumNoise) / triangle(row, row);
      values[row] = value.withoutNoise(value.abs() * _sumNoise);
    }

    return values;
  }

  /// The matrix after the elimination, with the known values beside it.
  ///
  /// They are formatted on their own, because their size can be very
  /// different.
  MatrixFactor _augment(ComplexMatrix upper, List<Complex> known) {
    final right = ComplexMatrix.fromFlattenedData(
      rows: known.length,
      columns: 1,
      data: known,
    ).toFactor('c');

    return MatrixFactor(
      name: 'U | c',
      rows: upper.toFactor('U').rows.indexed.map((entry) {
        final (row, values) = entry;
        return [...values, ...right.rows[row]];
      }).toList(),
      isAugmented: true,
    );
  }

  /// How each unknown comes from the ones after it, starting from the last,
  /// such as `x₁ = (5 - x₂) / 2 = 2`.
  List<String> _backSubstitution(
    LinearSystem system,
    ComplexMatrix upper,
    List<Complex> known,
    List<Complex> values,
  ) {
    final digits = _digitsOf(system);
    final noise = upper.largestSize * matrixNoise;

    return List.generate(system.size, (index) {
      final row = system.size - 1 - index;
      final name = formatUnknown(row);
      final value = values[row].format(compact: true);

      final terms = <SumTerm>[
        (known[row], ''),
        ...Iterable<int>.generate(system.size).skip(row + 1).map((column) {
          final coefficient = upper(row, column).withoutNoise(noise);
          return (-coefficient, formatUnknown(column));
        }),
      ].where((term) => !term.$1.isZero);
      final sum = formatSum(terms, digits: digits);
      final divisor = upper(row, row);
      final divisorText = divisor.format(digits: digits, compact: true);

      if (divisorText == '1') {
        final isKnown = terms.every((term) => term.$2.isEmpty);
        return isKnown ? '$name = $value' : '$name = $sum = $value';
      }

      final isShort = terms.length <= 1 && !known[row].hasTwoParts;
      final top = isShort ? sum : '($sum)';
      final bottom = divisor.imaginary == 0 ? divisorText : '($divisorText)';
      return '$name = $top / $bottom = $value';
    });
  }

  int _digitsOf(LinearSystem system) {
    return system.isReal ? _lineDigits.real : _lineDigits.complex;
  }

  RealMatrix _toReal(ComplexMatrix matrix) {
    return RealMatrix.fromFlattenedData(
      rows: matrix.rowCount,
      columns: matrix.columnCount,
      data: matrix.flattenData.map((value) => value.real).toList(),
    );
  }
}
