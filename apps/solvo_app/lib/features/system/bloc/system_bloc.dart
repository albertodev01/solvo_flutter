import 'dart:async';

import 'package:equations/equations.dart' show Complex;
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:solvo_app/features/app/extensions/string_extension.dart';
import 'package:solvo_app/features/app/model/app_destination.dart';
import 'package:solvo_app/features/system/bloc/system_event.dart';
import 'package:solvo_app/features/system/bloc/system_state.dart';
import 'package:solvo_app/features/system/model/iteration_settings.dart';
import 'package:solvo_app/features/system/model/linear_system.dart';
import 'package:solvo_app/features/system/model/linear_system_solver.dart';
import 'package:solvo_app/features/system/model/system_field.dart';
import 'package:solvo_app/features/system/model/system_result.dart';
import 'package:solvo_history_repository/solvo_history_repository.dart';

/// {@template system_bloc}
/// Reads a system of linear equations typed by the user and solves it.
///
/// Every change of the system, of the method or of its settings removes the
/// result, so the one on screen always belongs to the input above it. Every
/// system that is solved goes in the history.
/// {@endtemplate}
class SystemBloc extends Bloc<SystemEvent, SystemState> {
  /// {@macro system_bloc}
  ///
  /// When [initialState] isn't null, its system is solved immediately. The
  /// first state already has the result, instead of getting it from an event,
  /// because the page would appear without it for one frame.
  new({
    required this._historyRepository,
    this._solver = const LinearSystemSolver(),
    SystemState? initialState,
  }) : super(
         initialState == null
             ? const SystemState()
             : _solve(initialState, _solver),
       ) {
    on<SystemSizeChanged>(_onSizeChanged);
    on<SystemCellEdited>(_onCellEdited);
    on<SystemCellSelected>(_onCellSelected);
    on<SystemMethodSelected>(_onMethodSelected);
    on<SystemFieldEdited>(_onFieldEdited);
    on<SystemStartEdited>(_onStartEdited);
    on<SystemSubmitted>(_onSubmitted);

    if (initialState != null) {
      unawaited(_save());
    }
  }

  final HistoryRepository _historyRepository;
  final LinearSystemSolver _solver;

  void _onSizeChanged(SystemSizeChanged event, Emitter<SystemState> emit) {
    emit(
      state.copyWith(
        size: event.size,
        invalidCells: const {},
        invalidStarts: const {},
        selectedCell: () => null,
        result: () => null,
      ),
    );
  }

  void _onCellEdited(SystemCellEdited event, Emitter<SystemState> emit) {
    final SystemCellEdited(:position, :text) = event;

    emit(
      state.copyWith(
        cells: {...state.cells, position: text},
        invalidCells: state.invalidCells.difference({position}),
        result: () => null,
      ),
    );
  }

  void _onCellSelected(SystemCellSelected event, Emitter<SystemState> emit) {
    emit(
      state.copyWith(selectedCell: () => event.position),
    );
  }

  void _onMethodSelected(
    SystemMethodSelected event,
    Emitter<SystemState> emit,
  ) {
    if (event.method == state.method) {
      return;
    }

    emit(state.copyWith(method: event.method, result: () => null));
  }

  void _onFieldEdited(SystemFieldEdited event, Emitter<SystemState> emit) {
    final SystemFieldEdited(:field, :text) = event;

    emit(
      state.copyWith(
        texts: {...state.texts, field: text},
        invalidFields: state.invalidFields.difference({field}),
        result: () => null,
      ),
    );
  }

  void _onStartEdited(SystemStartEdited event, Emitter<SystemState> emit) {
    final SystemStartEdited(:index, :text) = event;

    emit(
      state.copyWith(
        starts: {...state.starts, index: text},
        invalidStarts: state.invalidStarts.difference({index}),
        result: () => null,
      ),
    );
  }

  Future<void> _onSubmitted(
    SystemSubmitted event,
    Emitter<SystemState> emit,
  ) {
    emit(_solve(state, _solver));
    return _save();
  }

  /// Adds the system to the history, if it was solved.
  Future<void> _save() async {
    final result = state.result;
    if (result is! SystemSolution) {
      return;
    }

    await _historyRepository.add(
      HistoryEntry(
        tool: AppDestination.system.name,
        input: result.system.label,
        result: result.summary,
        parameters: state.toParameters(),
      ),
    );
  }

  /// Solves the system typed in [state], or finds what isn't valid.
  static SystemState _solve(SystemState state, LinearSystemSolver solver) {
    final SystemState(:positions, :cells, :method, :size) = state;
    final values = Map.fromIterables(
      positions,
      positions.map((position) => (cells[position] ?? '').toCellValue()),
    );
    // The direct methods ignore the settings, so they don't have to be valid.
    final reader = method.isIterative ? _SettingsReader(state) : null;
    final settings = reader?.settings;
    final isValid =
        !values.containsValue(null) && (reader == null || settings != null);

    return state.copyWith(
      invalidCells: positions
          .where((position) => values[position] == null)
          .toSet(),
      invalidFields: reader?.invalidFields ?? const {},
      invalidStarts: reader?.invalidStarts ?? const {},
      selectedCell: () => null,
      result: () => isValid
          ? solver.solve(
              _readSystem(size, values.values.nonNulls.toList()),
              method: method,
              settings: settings,
            )
          : null,
    );
  }

  /// Creates the system from the [values] of the augmented matrix, row by row.
  static LinearSystem _readSystem(int size, List<Complex> values) {
    final rows = List.generate(
      size,
      (row) => values.skip(row * (size + 1)).take(size + 1).toList(),
    );

    return LinearSystem(
      coefficients: rows.map((row) => row.take(size).toList()).toList(),
      knownValues: rows.map((row) => row.last).toList(),
    );
  }
}

/// Reads the settings of the iterative methods from a [SystemState].
class _SettingsReader {
  new(this._state);

  final SystemState _state;

  late final double? _relaxation = IterationSettings.parseRelaxation(
    _state.textOf(SystemField.relaxation),
  );
  late final double? _tolerance = _state
      .textOf(SystemField.tolerance)
      .toTolerance();
  late final int? _maxSteps = _state.textOf(SystemField.maxSteps).toMaxSteps();

  /// The starting values, which are zero where the field is empty.
  late final List<double?> _starts = List.generate(_state.size, (index) {
    final value = (_state.starts[index] ?? '').toCellValue();
    return value == null || value.imaginary != 0 ? null : value.real;
  });

  /// The fields that aren't valid, among those that the method needs.
  Set<SystemField> get invalidFields => {
    if (_state.method.hasRelaxation && _relaxation == null)
      SystemField.relaxation,
    if (_tolerance == null) SystemField.tolerance,
    if (_maxSteps == null) SystemField.maxSteps,
  };

  /// The unknowns whose starting value isn't valid.
  Set<int> get invalidStarts {
    return _starts.indexed
        .where((start) => start.$2 == null)
        .map((start) => start.$1)
        .toSet();
  }

  /// The settings, or null when some of them aren't valid.
  IterationSettings? get settings {
    final tolerance = _tolerance;
    final maxSteps = _maxSteps;
    if (tolerance == null ||
        maxSteps == null ||
        invalidFields.isNotEmpty ||
        invalidStarts.isNotEmpty) {
      return null;
    }

    return IterationSettings(
      starts: _starts.nonNulls.toList(),
      relaxation: _relaxation ?? 1,
      tolerance: tolerance,
      maxSteps: maxSteps,
    );
  }
}
