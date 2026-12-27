import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:solvo_app/features/app/extensions/string_extension.dart';
import 'package:solvo_app/features/app/model/app_destination.dart';
import 'package:solvo_app/features/app/model/expression_evaluator.dart';
import 'package:solvo_app/features/nonlinear/bloc/nonlinear_event.dart';
import 'package:solvo_app/features/nonlinear/bloc/nonlinear_state.dart';
import 'package:solvo_app/features/nonlinear/model/nonlinear_equation.dart';
import 'package:solvo_app/features/nonlinear/model/nonlinear_field.dart';
import 'package:solvo_app/features/nonlinear/model/nonlinear_solver.dart';
import 'package:solvo_history_repository/solvo_history_repository.dart';

/// {@template nonlinear_bloc}
/// Reads an equation typed by the user and looks for one of its roots.
///
/// It only calculates when the user asks for it. Editing a field or changing
/// the method removes the solution, so the results on screen always belong to
/// the current input.
///
/// Every root that is found goes in the history.
/// {@endtemplate}
class NonlinearBloc extends Bloc<NonlinearEvent, NonlinearState> {
  /// {@macro nonlinear_bloc}
  ///
  /// When [initialState] isn't null, its equation is solved immediately. The
  /// first state already has the solution, instead of getting it from an
  /// event, because the page would appear without it for one frame.
  new({
    required this._historyRepository,
    this._solver = const NonlinearSolver(),
    NonlinearState? initialState,
  }) : super(
         initialState == null
             ? const NonlinearState()
             : _solve(initialState, _solver),
       ) {
    on<NonlinearFieldEdited>(_onFieldEdited);
    on<NonlinearMethodSelected>(_onMethodSelected);
    on<NonlinearSubmitted>(_onSubmitted);

    if (initialState != null) {
      unawaited(_save());
    }
  }

  static const Set<NonlinearField> _startFields = {
    NonlinearField.firstStart,
    NonlinearField.secondStart,
  };

  final HistoryRepository _historyRepository;
  final NonlinearSolver _solver;

  void _onFieldEdited(
    NonlinearFieldEdited event,
    Emitter<NonlinearState> emit,
  ) {
    final NonlinearFieldEdited(:field, :text) = event;

    emit(
      state.copyWith(
        texts: {...state.texts, field: text},
        invalidFields: state.invalidFields.difference({field}),
        solution: () => null,
      ),
    );
  }

  void _onMethodSelected(
    NonlinearMethodSelected event,
    Emitter<NonlinearState> emit,
  ) {
    if (event.method == state.method) {
      return;
    }

    emit(
      state.copyWith(
        method: event.method,
        invalidFields: state.invalidFields.difference(_startFields),
        solution: () => null,
      ),
    );
  }

  Future<void> _onSubmitted(
    NonlinearSubmitted event,
    Emitter<NonlinearState> emit,
  ) {
    emit(_solve(state, _solver));
    return _save();
  }

  Future<void> _save() async {
    final entry = _historyEntryOf(state);
    if (entry != null) {
      await _historyRepository.add(entry);
    }
  }

  /// Solves the equation typed in [state], or finds what isn't valid.
  static NonlinearState _solve(NonlinearState state, NonlinearSolver solver) {
    final functionText = state.textOf(NonlinearField.function);
    final toleranceText = state.textOf(NonlinearField.tolerance);
    final maxStepsText = state.textOf(NonlinearField.maxSteps);
    final startFields = _startFields.take(state.method.startNames.length);
    final equation = NonlinearEquation.tryParse(
      functionText: functionText,
      method: state.method,
      startTexts: startFields.map(state.textOf).toList(),
      toleranceText: toleranceText,
      maxStepsText: maxStepsText,
    );
    final solution = equation == null ? null : solver.solve(equation);

    return state.copyWith(
      invalidFields: {
        if (ExpressionEvaluator.tryParse(functionText) == null)
          NonlinearField.function,
        ...startFields.where((field) => state.textOf(field).toNumber() == null),
        if (NonlinearEquation.parseTolerance(toleranceText) == null)
          NonlinearField.tolerance,
        if (NonlinearEquation.parseMaxSteps(maxStepsText) == null)
          NonlinearField.maxSteps,
      },
      solution: () => solution,
    );
  }

  /// What to save of [state], or null when there is no root.
  static HistoryEntry? _historyEntryOf(NonlinearState state) {
    final solution = state.solution;
    if (solution == null || solution.root == null) {
      return null;
    }

    return HistoryEntry(
      tool: AppDestination.nonlinear.name,
      input: solution.equation.label,
      result: 'x ≈ ${solution.rootText}',
      parameters: state.toParameters(),
    );
  }
}
