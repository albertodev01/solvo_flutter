import 'package:equatable/equatable.dart';
import 'package:solvo_app/features/integral/bloc/integral_bloc.dart';
import 'package:solvo_app/features/integral/model/integral_field.dart';
import 'package:solvo_app/features/integral/model/integral_solution.dart';
import 'package:solvo_app/features/integral/model/integration_rule.dart';

/// {@template integral_state}
/// The state of the [IntegralBloc] bloc.
/// {@endtemplate}
class IntegralState extends Equatable {
  /// {@macro integral_state}
  const new({
    this.functionText = '',
    this.lowerText = '',
    this.upperText = '',
    this.invalidFields = const {},
    this.rule = IntegrationRule.simpson,
    this.intervals = 32,
    this.solution,
  });

  /// The smallest number of intervals.
  static const minIntervals = 2;

  /// The largest number of intervals.
  static const maxIntervals = 256;

  /// The function as typed by the user.
  final String functionText;

  /// The lower bound as typed by the user.
  final String lowerText;

  /// The upper bound as typed by the user.
  final String upperText;

  /// The fields that couldn't be read when the user asked for the result.
  final Set<IntegralField> invalidFields;

  /// The rule of the main result.
  final IntegrationRule rule;

  /// How many intervals to use, always even because Simpson's rule needs it.
  final int intervals;

  /// {@macro integral_solution}
  ///
  /// It is null until the user asks for it, and after every change to the
  /// texts or to the number of intervals.
  final IntegralSolution? solution;

  /// Creates a copy of this object with the given fields replaced.
  ///
  /// [solution] is a function so that it can be replaced with null.
  IntegralState copyWith({
    String? functionText,
    String? lowerText,
    String? upperText,
    Set<IntegralField>? invalidFields,
    IntegrationRule? rule,
    int? intervals,
    IntegralSolution? Function()? solution,
  }) {
    return IntegralState(
      functionText: functionText ?? this.functionText,
      lowerText: lowerText ?? this.lowerText,
      upperText: upperText ?? this.upperText,
      invalidFields: invalidFields ?? this.invalidFields,
      rule: rule ?? this.rule,
      intervals: intervals ?? this.intervals,
      solution: solution == null ? this.solution : solution(),
    );
  }

  @override
  List<Object?> get props => [
    functionText,
    lowerText,
    upperText,
    invalidFields,
    rule,
    intervals,
    solution,
  ];
}
