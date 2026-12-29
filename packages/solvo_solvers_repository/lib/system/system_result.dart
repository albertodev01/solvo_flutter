import 'package:equatable/equatable.dart';
import 'package:equations/equations.dart' show Complex;
import 'package:solvo_solvers_repository/common/complex_extension.dart';
import 'package:solvo_solvers_repository/common/double_extension.dart';
import 'package:solvo_solvers_repository/system/linear_system.dart';
import 'package:solvo_solvers_repository/system/system_formatter.dart';
import 'package:solvo_solvers_repository/system/system_method.dart';
import 'package:solvo_solvers_repository/system/system_plot.dart';
import 'package:solvo_solvers_repository/system/system_work.dart';

/// {@template system_result}
/// What a method found.
/// {@endtemplate}
sealed class SystemResult extends Equatable {
  /// {@macro system_result}
  const new({required this.method});

  /// {@macro system_method}
  final SystemMethod method;
}

/// {@template system_solution}
/// The only solution of a system, with its properties and how it was found.
///
/// The values aren't rounded, while the texts that show them are.
/// {@endtemplate}
class SystemSolution extends SystemResult {
  /// {@macro system_solution}
  const new({
    required super.method,
    required this.system,
    required this.values,
    required this.determinant,
    required this.residual,
    required this.work,
    this.plot,
  });

  /// How many digits the unknowns are rounded to, as in the other equations.
  static const _digits = 10;

  /// How many digits the residual is rounded to: only its size matters.
  static const _residualDigits = 3;

  /// The solved system.
  final LinearSystem system;

  /// The value of each unknown.
  final List<Complex> values;

  /// The determinant of the coefficients.
  final Complex determinant;

  /// How far the two sides of the equations are with these [values]. It is zero
  /// when the difference is only a rounding error.
  final double residual;

  /// {@macro system_work}
  final SystemWork work;

  /// {@macro system_plot}
  ///
  /// It is null when there are more than two unknowns, when some of the values
  /// aren't real, or when the solution is too far away.
  final SystemPlot? plot;

  /// The rank of the coefficients, which are always independent when there is
  /// only one solution.
  int get rank => system.size;

  /// The [determinant], such as `11`.
  String get determinantText => determinant.format();

  /// The [residual], such as `3.14×10⁻¹¹`.
  String get residualText => residual.format(digits: _residualDigits);

  /// The unknowns with their values, such as `x₁ = 2`.
  List<String> get texts {
    return values.indexed.map((entry) {
      final (index, value) = entry;
      return '${formatUnknown(index)} = ${value.format(digits: _digits)}';
    }).toList();
  }

  /// The solution in one line, such as `x = (2, 1)`.
  String get summary => 'x = ${formatVector(values)}';

  @override
  List<Object?> get props => [
    method,
    system,
    values,
    determinant,
    residual,
    work,
    plot,
  ];
}

/// {@template system_failure_reason}
/// Why a method didn't find the solution of a system.
/// {@endtemplate}
enum SystemFailureReason {
  /// The equations contradict each other.
  noSolution,

  /// Some of the equations follow from the others.
  manySolutions,

  /// The Cholesky method needs a symmetric matrix.
  notSymmetric,

  /// The Cholesky method needs a Hermitian matrix, when it is complex.
  notHermitian,

  /// The Cholesky method needs a positive-definite matrix.
  notPositive,

  /// The same as [notPositive], when the matrix is complex.
  notPositiveComplex,

  /// The iterative methods can't use complex values.
  notReal,

  /// The iterative methods divide by the values on the diagonal.
  zeroOnDiagonal,

  /// The values still change after all the steps.
  notConverged,
}

/// {@template system_failure}
/// Why there isn't a solution to show, and what to do next.
/// {@endtemplate}
class SystemFailure extends SystemResult {
  /// {@macro system_failure}
  const new({
    required super.method,
    required this.reason,
    this.stepCount = 0,
  });

  /// {@macro system_failure_reason}
  final SystemFailureReason reason;

  /// How many steps an iterative method made.
  final int stepCount;

  @override
  List<Object?> get props => [method, reason, stepCount];
}
