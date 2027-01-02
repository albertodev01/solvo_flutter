/// @docImport 'package:solvo_app/features/nonlinear/bloc/nonlinear_bloc.dart';
library;

import 'package:equatable/equatable.dart';
import 'package:solvo_app/features/nonlinear/model/nonlinear_field.dart';
import 'package:solvo_solvers_repository/solvo_solvers_repository.dart';

/// {@template nonlinear_state}
/// The state of the [NonlinearBloc] bloc.
/// {@endtemplate}
class NonlinearState extends Equatable {
  /// {@macro nonlinear_state}
  const new({
    this.texts = const {
      NonlinearField.tolerance: '1e-10',
      NonlinearField.maxSteps: '50',
    },
    this.method = RootMethod.newton,
    this.invalidFields = const {},
    this.solution,
  });

  /// Reads what [toParameters] wrote, or returns null when [parameters] has no
  /// function.
  ///
  /// The parameters can come from a link that anyone can edit. Those that are
  /// missing keep their default value, like a method that doesn't exist.
  static NonlinearState? tryFromParameters(Map<String, String> parameters) {
    if (!parameters.containsKey(_keys[NonlinearField.function])) {
      return null;
    }

    const initial = NonlinearState();
    final method = RootMethod.values.asNameMap()[parameters[_methodKey]];

    return NonlinearState(
      texts: _keys.map(
        (field, key) => MapEntry(
          field,
          parameters[key] ?? initial.textOf(field),
        ),
      ),
      method: method ?? initial.method,
    );
  }

  // These are in saved calculations and in links: changing them breaks both.
  static const _methodKey = 'method';
  static const Map<NonlinearField, String> _keys = {
    NonlinearField.function: 'f',
    NonlinearField.firstStart: 'a',
    NonlinearField.secondStart: 'b',
    NonlinearField.tolerance: 'tol',
    NonlinearField.maxSteps: 'n',
  };

  /// What the user typed in each field. Empty fields can be missing.
  final Map<NonlinearField, String> texts;

  /// How the root is found.
  final RootMethod method;

  /// The fields that couldn't be read when the user asked for the root.
  final Set<NonlinearField> invalidFields;

  /// What the method found.
  ///
  /// It is null until the user asks for it, and after every change to the
  /// texts or to the method.
  final NonlinearSolution? solution;

  /// What the user typed in [field].
  String textOf(NonlinearField field) => texts[field] ?? '';

  /// This state without the solution: all that the form shows.
  ///
  /// It is equal to the one of another state when the form doesn't change, so
  /// the page can select it to not build the form again.
  NonlinearState get input => copyWith(solution: () => null);

  /// The input of the user, in a form that can go in a link.
  ///
  /// The second starting point is there only when the method needs it.
  Map<String, String> toParameters() {
    final fields = _keys.entries.where(
      (entry) => entry.key != NonlinearField.secondStart || method.hasTwoStarts,
    );

    return {
      _methodKey: method.name,
      ...Map<String, String>.fromEntries(
        fields.map(
          (entry) => MapEntry(entry.value, textOf(entry.key)),
        ),
      ),
    };
  }

  /// Creates a copy of this object with the given fields replaced.
  ///
  /// [solution] is a function so that it can be replaced with null.
  NonlinearState copyWith({
    Map<NonlinearField, String>? texts,
    RootMethod? method,
    Set<NonlinearField>? invalidFields,
    NonlinearSolution? Function()? solution,
  }) {
    return NonlinearState(
      texts: texts ?? this.texts,
      method: method ?? this.method,
      invalidFields: invalidFields ?? this.invalidFields,
      solution: solution == null ? this.solution : solution(),
    );
  }

  @override
  List<Object?> get props => [texts, method, invalidFields, solution];
}
