import 'package:equatable/equatable.dart';
import 'package:solvo_solvers_repository/src/common/string_extension.dart';

/// {@template iteration_settings}
/// What the iterative methods need besides the system.
/// {@endtemplate}
class IterationSettings extends Equatable {
  /// {@macro iteration_settings}
  const new({
    required this.starts,
    this.relaxation = 1,
    this.tolerance = 1e-10,
    this.maxSteps = 50,
  });

  /// The values of the unknowns before the first step.
  final List<double> starts;

  /// How long each step is: with 1, it is the one of the Gauss–Seidel method.
  ///
  /// It is only used by the methods that have a relaxation.
  final double relaxation;

  /// The method stops when no value changes by more than this, relative to the
  /// largest one when it is above 1.
  final double tolerance;

  /// How many steps the method can make.
  final int maxSteps;

  /// Reads a relaxation typed by the user, or returns null when [text] isn't a
  /// number between 0 and 2: with the others, no method can find the solution.
  static double? parseRelaxation(String text) {
    final value = text.toNumber();
    return value != null && value > 0 && value < 2 ? value : null;
  }

  @override
  List<Object?> get props => [starts, relaxation, tolerance, maxSteps];
}
