import 'dart:async';

import 'package:equations/equations.dart' show Complex;
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:solvo_app/features/app/extensions/complex_extension.dart';
import 'package:solvo_app/features/app/extensions/double_extension.dart';
import 'package:solvo_app/features/app/extensions/string_extension.dart';
import 'package:solvo_app/features/app/model/app_destination.dart';
import 'package:solvo_app/features/matrix/bloc/matrix_event.dart';
import 'package:solvo_app/features/matrix/bloc/matrix_state.dart';
import 'package:solvo_app/features/matrix/model/matrix_analyzer.dart';
import 'package:solvo_app/features/matrix/model/matrix_position.dart';
import 'package:solvo_history_repository/solvo_history_repository.dart';

/// {@template matrix_bloc}
/// Reads a square matrix typed by the user and analyzes it.
///
/// Editing a cell or changing the size removes the analysis, so the results on
/// screen always belong to the matrix above them. Every matrix that is
/// analyzed goes in the history.
/// {@endtemplate}
class MatrixBloc extends Bloc<MatrixEvent, MatrixState> {
  /// {@macro matrix_bloc}
  ///
  /// When [initialState] isn't null, its matrix is analyzed immediately. The
  /// first state already has the analysis, instead of getting it from an event,
  /// because the page would appear without it for one frame.
  new({
    required this._historyRepository,
    this._analyzer = const MatrixAnalyzer(),
    MatrixState? initialState,
  }) : super(
         initialState == null
             ? const MatrixState()
             : _analyze(initialState, _analyzer),
       ) {
    on<MatrixSizeChanged>(_onSizeChanged);
    on<MatrixCellEdited>(_onCellEdited);
    on<MatrixCellSelected>(_onCellSelected);
    on<MatrixDecompositionSelected>(_onDecompositionSelected);
    on<MatrixSubmitted>(_onSubmitted);

    if (initialState != null) {
      unawaited(_save());
    }
  }

  final HistoryRepository _historyRepository;
  final MatrixAnalyzer _analyzer;

  void _onSizeChanged(MatrixSizeChanged event, Emitter<MatrixState> emit) {
    emit(
      state.copyWith(
        size: event.size,
        invalidCells: const {},
        selectedCell: () => null,
        analysis: () => null,
      ),
    );
  }

  void _onCellEdited(MatrixCellEdited event, Emitter<MatrixState> emit) {
    final MatrixCellEdited(:position, :text) = event;

    emit(
      state.copyWith(
        cells: {...state.cells, position: text},
        invalidCells: state.invalidCells.difference({position}),
        analysis: () => null,
      ),
    );
  }

  void _onCellSelected(MatrixCellSelected event, Emitter<MatrixState> emit) {
    emit(
      state.copyWith(selectedCell: () => event.position),
    );
  }

  void _onDecompositionSelected(
    MatrixDecompositionSelected event,
    Emitter<MatrixState> emit,
  ) {
    emit(state.copyWith(decomposition: event.decomposition));
  }

  Future<void> _onSubmitted(
    MatrixSubmitted event,
    Emitter<MatrixState> emit,
  ) {
    emit(_analyze(state, _analyzer));
    return _save();
  }

  /// Adds the matrix to the history, if it was analyzed.
  Future<void> _save() async {
    final entry = _historyEntryOf(state);
    if (entry != null) {
      await _historyRepository.add(entry);
    }
  }

  /// Analyzes the matrix typed in [state], or finds the cells that aren't
  /// valid.
  static MatrixState _analyze(MatrixState state, MatrixAnalyzer analyzer) {
    final invalidCells = <MatrixPosition>{};
    final rows = List.generate(
      state.size,
      (row) => List<Complex>.generate(
        state.size,
        (column) {
          final position = (row: row, column: column);
          final value = _read(state.cells[position]);
          if (value == null) {
            invalidCells.add(position);
          }
          return value ?? const Complex.zero();
        },
      ),
    );
    final analysis = invalidCells.isEmpty ? analyzer.analyze(rows) : null;

    return state.copyWith(
      invalidCells: invalidCells,
      selectedCell: () => null,
      analysis: () => analysis,
    );
  }

  /// What to save of [state], or null when there is no analysis.
  static HistoryEntry? _historyEntryOf(MatrixState state) {
    final MatrixState(:size, :cells, :analysis) = state;
    if (analysis == null) {
      return null;
    }

    final rows = List.generate(
      size,
      (row) => List.generate(
        size,
        (column) => _read(cells[(row: row, column: column)]),
      ).nonNulls,
    );
    final values = rows.map(
      (row) => row
          .map((value) => value.format(digits: inputDigits, compact: true))
          .join(', '),
    );

    return HistoryEntry(
      tool: AppDestination.matrix.name,
      input: '[${values.join('; ')}]',
      result: 'det = ${analysis.determinant}',
      parameters: state.toParameters(),
    );
  }

  /// The value of a cell, which is zero when it is empty or was never edited,
  /// or null when it can't be used.
  static Complex? _read(String? text) {
    if (text == null || text.trim().isEmpty) {
      return const Complex.zero();
    }

    final value = text.toComplex();
    return value == null || value.abs() > MatrixAnalyzer.maxValue
        ? null
        : value;
  }
}
