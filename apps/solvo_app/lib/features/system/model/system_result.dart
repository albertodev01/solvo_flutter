import 'package:equatable/equatable.dart';
import 'package:equations/equations.dart' show Complex;
import 'package:solvo_app/features/app/extensions/complex_extension.dart';
import 'package:solvo_app/features/system/formatter/system_formatter.dart';
import 'package:solvo_app/features/system/model/linear_system.dart';
import 'package:solvo_app/features/system/model/system_method.dart';
import 'package:solvo_app/features/system/model/system_plot.dart';
import 'package:solvo_app/features/system/model/system_work.dart';
import 'package:solvo_app/l10n/generated/app_localizations.dart';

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
/// The only solution of a system, with everything the page shows about it.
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

  /// The solved system.
  final LinearSystem system;

  /// The value of each unknown.
  final List<Complex> values;

  /// The determinant of the coefficients.
  final String determinant;

  /// How far the two sides of the equations are with these [values].
  final String residual;

  /// {@macro system_work}
  final SystemWork work;

  /// {@macro system_plot}
  ///
  /// It is null when there are more than two unknowns, when some of the values
  /// aren't real, or when the solution is too far away.
  final SystemPlot? plot;

  /// The rank of the coefficients, which are always independent when there is
  /// only one solution.
  String get rank => '${system.size}';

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

  /// The localized headline.
  String title(AppLocalizations l10n) => switch (reason) {
    SystemFailureReason.noSolution => l10n.systemNoSolutionTitle,
    SystemFailureReason.manySolutions => l10n.systemManySolutionsTitle,
    SystemFailureReason.notConverged => l10n.systemNotConvergedTitle(
      method.label,
    ),
    _ => l10n.systemUnavailableTitle(method.label),
  };

  /// The localized explanation.
  String message(AppLocalizations l10n) => switch (reason) {
    SystemFailureReason.noSolution => l10n.systemNoSolutionMessage,
    SystemFailureReason.manySolutions => l10n.systemManySolutionsMessage,
    SystemFailureReason.notSymmetric => l10n.matrixCholeskyNotSymmetric,
    SystemFailureReason.notHermitian => l10n.matrixCholeskyNotHermitian,
    SystemFailureReason.notPositive => l10n.matrixCholeskyNotPositive,
    SystemFailureReason.notPositiveComplex =>
      l10n.matrixCholeskyNotPositiveComplex,
    SystemFailureReason.notReal => l10n.systemNotRealMessage,
    SystemFailureReason.zeroOnDiagonal => l10n.systemZeroOnDiagonalMessage,
    SystemFailureReason.notConverged => l10n.systemNotConvergedMessage(
      stepCount,
    ),
  };

  @override
  List<Object?> get props => [method, reason, stepCount];
}
