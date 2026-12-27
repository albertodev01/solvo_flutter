import 'package:equations/equations.dart' show Complex;
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:solvo_app/features/app/extensions/string_extension.dart';
import 'package:solvo_app/features/matrix/bloc/matrix_event.dart';
import 'package:solvo_app/features/matrix/bloc/matrix_state.dart';
import 'package:solvo_app/features/matrix/model/matrix_analyzer.dart';
import 'package:solvo_app/features/matrix/model/matrix_position.dart';

/// {@template matrix_bloc}
/// Reads a square matrix typed by the user and analyzes it.
///
/// Editing a cell or changing the size removes the analysis, so the results on
/// screen always belong to the matrix above them.
/// {@endtemplate}
class MatrixBloc extends Bloc<MatrixEvent, MatrixState> {
  /// {@macro matrix_bloc}
  new({
    this._analyzer = const MatrixAnalyzer(),
  }) : super(const MatrixState()) {
    on<MatrixSizeChanged>(_onSizeChanged);
    on<MatrixCellEdited>(_onCellEdited);
    on<MatrixCellSelected>(_onCellSelected);
    on<MatrixDecompositionSelected>(_onDecompositionSelected);
    on<MatrixSubmitted>(_onSubmitted);
  }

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

  void _onSubmitted(MatrixSubmitted event, Emitter<MatrixState> emit) {
    final invalidCells = <MatrixPosition>{};

    final rows = List.generate(
      state.size,
      (row) => List<Complex>.generate(
        state.size,
        (column) {
          final position = (row: row, column: column);
          final value = _read(state.cells[position] ?? '');
          if (value == null) {
            invalidCells.add(position);
          }
          return value ?? const Complex.zero();
        },
      ),
    );

    emit(
      state.copyWith(
        invalidCells: invalidCells,
        selectedCell: () => null,
        analysis: () => invalidCells.isEmpty ? _analyzer.analyze(rows) : null,
      ),
    );
  }

  /// The value of a cell, which is zero when it is empty, or null when it
  /// can't be used.
  Complex? _read(String text) {
    if (text.trim().isEmpty) {
      return const Complex.zero();
    }

    final value = text.toComplex();
    return value == null || value.abs() > MatrixAnalyzer.maxValue
        ? null
        : value;
  }
}
