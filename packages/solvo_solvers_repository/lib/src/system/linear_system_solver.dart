import 'dart:math' as math;

import 'package:equations/equations.dart'
    show
        Complex,
        ComplexGaussSeidelSolver,
        ComplexJacobiSolver,
        ComplexMatrix,
        ComplexSORSolver,
        ComplexSystemSolver,
        SystemSolverException;
import 'package:solvo_solvers_repository/src/common/complex_extension.dart';
import 'package:solvo_solvers_repository/src/common/complex_matrix_extension.dart';
import 'package:solvo_solvers_repository/src/common/matrix_factor.dart';
import 'package:solvo_solvers_repository/src/system/direct_work_formatter.dart';
import 'package:solvo_solvers_repository/src/system/iteration_settings.dart';
import 'package:solvo_solvers_repository/src/system/iteration_step.dart';
import 'package:solvo_solvers_repository/src/system/linear_system.dart';
import 'package:solvo_solvers_repository/src/system/system_method.dart';
import 'package:solvo_solvers_repository/src/system/system_plot.dart';
import 'package:solvo_solvers_repository/src/system/system_result.dart';
import 'package:solvo_solvers_repository/src/system/system_work.dart';

/// {@template linear_system_solver}
/// Solves a [LinearSystem] with one of the [SystemMethod]s, and keeps how it
/// got there.
///
/// The direct methods use the decompositions of the `equations` package instead
/// of its solvers, which don't return the triangular factors. All the methods
/// treat real values as complex ones, which gives the same results.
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
    if (!matrix.isHermitian()) {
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
    final [lower, upper, permutation] = system.matrix.luDecomposition();
    final order = permutation
        .toListOfList()
        .map((row) => row.indexWhere((value) => !value.isZero))
        .toList();
    final known = order.map((row) => system.knownValues[row]).toList();
    final reduced = _substitute(lower, known, isLower: true);
    final values = _substitute(upper, reduced, isLower: false);

    return _solution(
      system,
      method: method,
      values: values,
      work: method == SystemMethod.gauss
          ? describeGauss(
              system,
              upper: upper,
              reduced: reduced,
              values: values,
            )
          : describeLu(
              system,
              lower: lower,
              upper: upper,
              order: order,
              reduced: reduced,
              values: values,
            ),
    );
  }

  SystemSolution _solveWithCholesky(LinearSystem system) {
    final [lower, upper] = system.matrix.choleskyDecomposition();
    final reduced = _substitute(lower, system.knownValues, isLower: true);
    final values = _substitute(upper, reduced, isLower: false);

    return _solution(
      system,
      method: SystemMethod.cholesky,
      values: values,
      work: describeCholesky(
        system,
        lower: lower,
        upper: upper,
        reduced: reduced,
        values: values,
      ),
    );
  }

  SystemResult _iterate(
    LinearSystem system, {
    required SystemMethod method,
    required IterationSettings settings,
  }) {
    final starts = settings.starts.map(Complex.fromReal).toList();
    final (:steps, :converged) = _stepsOf(
      system,
      method: method,
      settings: settings,
      starts: starts,
    );
    if (!converged) {
      return SystemFailure(
        method: method,
        reason: SystemFailureReason.notConverged,
        // A step whose values are too large isn't in the list.
        stepCount: math.min(steps.length + 1, settings.maxSteps),
      );
    }

    final previous = [starts, ...steps];
    return _solution(
      system,
      method: method,
      values: _withoutIterationNoise(
        system,
        steps.last,
        noise: math.min(settings.tolerance, _maxIterationNoise),
      ),
      work: IterativeWork(
        steps: [
          IterationStep(values: starts),
          ...steps.indexed.map((entry) {
            final (index, values) = entry;
            return IterationStep(
              values: values,
              change: _largestChange(previous[index], values),
            );
          }),
        ],
        isDominant: ComplexSystemSolver.isDiagonallyDominant(system.matrix),
      ),
    );
  }

  /// The values after each step from the [starts], and whether they converged.
  ({List<List<Complex>> steps, bool converged}) _stepsOf(
    LinearSystem system, {
    required SystemMethod method,
    required IterationSettings settings,
    required List<Complex> starts,
  }) {
    final LinearSystem(:matrix, :knownValues) = system;
    final IterationSettings(:relaxation, :tolerance, :maxSteps) = settings;

    return switch (method) {
      SystemMethod.jacobi => ComplexJacobiSolver(
        matrix: matrix,
        knownValues: knownValues,
        x0: starts,
        precision: tolerance,
        maxSteps: maxSteps,
      ).solveWithSteps(),
      SystemMethod.gaussSeidel => ComplexGaussSeidelSolver(
        matrix: matrix,
        knownValues: knownValues,
        x0: starts,
        precision: tolerance,
        maxSteps: maxSteps,
      ).solveWithSteps(),
      _ => ComplexSORSolver(
        matrix: matrix,
        knownValues: knownValues,
        x0: starts,
        w: relaxation,
        precision: tolerance,
        maxSteps: maxSteps,
      ).solveWithSteps(),
    };
  }

  /// The largest difference between two values of the same unknown.
  double _largestChange(List<Complex> previous, List<Complex> values) {
    return values.indexed
        .map((entry) => (entry.$2 - previous[entry.$1]).abs())
        .reduce(math.max);
  }

  /// Removes the [values] that are rounding errors compared to the terms of
  /// their own equation. The other unknowns can have a very different size.
  List<Complex> _withoutIterationNoise(
    LinearSystem system,
    List<Complex> values, {
    required double noise,
  }) {
    return values.indexed.map((entry) {
      final (row, value) = entry;
      final coefficients = system.coefficients[row];
      final scale = coefficients.indexed
          .where((entry) => entry.$1 != row)
          .map((entry) => entry.$2.abs() * values[entry.$1].abs())
          .fold(system.knownValues[row].abs(), (sum, term) => sum + term);

      return value.withoutNoise(noise * scale / coefficients[row].abs());
    }).toList();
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
    final isReal = matrix.isReal || matrix.isHermitian();

    return SystemSolution(
      method: method,
      system: system,
      values: values,
      determinant: isReal ? Complex.fromReal(determinant.real) : determinant,
      residual: _residual(system, values),
      work: work,
      plot: SystemPlot.tryFromSystem(system, values),
    );
  }

  /// The length of `A · x - b`, or zero when it is only a rounding error.
  double _residual(LinearSystem system, List<Complex> values) {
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
    return residual <= largest * matrixNoise ? 0 : residual;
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
}
