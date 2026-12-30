import 'package:equatable/equatable.dart';
import 'package:solvo_solvers_repository/src/common/matrix_factor.dart';
import 'package:solvo_solvers_repository/src/system/iteration_step.dart';

/// {@template system_work}
/// How a method got to the solution of a system.
/// {@endtemplate}
sealed class SystemWork extends Equatable {
  /// {@macro system_work}
  const new();
}

/// {@template direct_work}
/// The matrices calculated by a direct method, and the solution from them.
/// {@endtemplate}
class DirectWork extends SystemWork {
  /// {@macro direct_work}
  const new({
    required this.factors,
    required this.lines,
    this.formula,
    this.rowOrder,
  });

  /// The triangular matrices.
  final List<MatrixFactor> factors;

  /// The calculations that lead from the [factors] to the solution, such as
  /// `U · x = y  →  x = (2, 1)`.
  final List<String> lines;

  /// What the [factors] are, such as `A = L · U`, or null when there is only
  /// one.
  final String? formula;

  /// The order of the equations, such as `2, 1, 3`, or null when it is the one
  /// of the user.
  final String? rowOrder;

  @override
  List<Object?> get props => [factors, lines, formula, rowOrder];
}

/// {@template iterative_work}
/// The steps made by an iterative method.
/// {@endtemplate}
class IterativeWork extends SystemWork {
  /// {@macro iterative_work}
  const new({
    required this.steps,
    required this.isDominant,
  });

  /// The steps, after the starting values.
  final List<IterationStep> steps;

  /// Whether each value on the diagonal is at least as large as the sum of the
  /// others in its row: the method is then more likely to work.
  final bool isDominant;

  /// How many steps the method made.
  int get stepCount => steps.length - 1;

  @override
  List<Object?> get props => [steps, isDominant];
}
