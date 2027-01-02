/// @docImport 'package:solvo_app/features/integral/bloc/integral_bloc.dart';
library;

import 'package:equatable/equatable.dart';
import 'package:solvo_app/features/integral/model/integral_field.dart';
import 'package:solvo_solvers_repository/solvo_solvers_repository.dart';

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

  /// Reads what [toParameters] wrote, or returns null when [parameters] has no
  /// function.
  ///
  /// The parameters can come from a link that anyone can edit: the rule and
  /// the number of intervals keep their default value when they aren't valid.
  static IntegralState? tryFromParameters(Map<String, String> parameters) {
    final functionText = parameters[_functionKey];
    if (functionText == null) {
      return null;
    }

    const initial = IntegralState();
    final rule = IntegrationRule.values.asNameMap()[parameters[_ruleKey]];
    final intervals = int.tryParse(parameters[_intervalsKey] ?? '');
    final isValid =
        intervals != null &&
        intervals.isEven &&
        intervals >= minIntervals &&
        intervals <= maxIntervals;

    return IntegralState(
      functionText: functionText,
      lowerText: parameters[_lowerKey] ?? initial.lowerText,
      upperText: parameters[_upperKey] ?? initial.upperText,
      rule: rule ?? initial.rule,
      intervals: isValid ? intervals : initial.intervals,
    );
  }

  // These are in saved calculations and in links: changing them breaks both.
  static const _functionKey = 'f';
  static const _lowerKey = 'a';
  static const _upperKey = 'b';
  static const _ruleKey = 'rule';
  static const _intervalsKey = 'n';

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

  /// The value of the integral according to every rule.
  ///
  /// It is null until the user asks for it, and after every change to the
  /// texts or to the number of intervals.
  final IntegralSolution? solution;

  /// This state without the solution and the rule, which has its own selector:
  /// all that the form shows.
  ///
  /// It is equal to the one of another state when the form doesn't change, so
  /// the page can select it to not build the form again.
  IntegralState get input => copyWith(
    rule: const IntegralState().rule,
    solution: () => null,
  );

  /// The input of the user, in a form that can go in a link.
  Map<String, String> toParameters() => {
    _functionKey: functionText,
    _lowerKey: lowerText,
    _upperKey: upperText,
    _ruleKey: rule.name,
    _intervalsKey: '$intervals',
  };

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
