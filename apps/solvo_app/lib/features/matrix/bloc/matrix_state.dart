/// @docImport 'package:solvo_app/features/matrix/bloc/matrix_bloc.dart';
library;

import 'package:equatable/equatable.dart';
import 'package:solvo_app/core/matrices/matrix_position.dart';
import 'package:solvo_solvers_repository/solvo_solvers_repository.dart';

/// {@template matrix_state}
/// The state of the [MatrixBloc] bloc.
/// {@endtemplate}
class MatrixState extends Equatable {
  /// {@macro matrix_state}
  const new({
    this.size = minSize,
    this.cells = const {},
    this.invalidCells = const {},
    this.selectedCell,
    this.decomposition = Decomposition.lu,
    this.analysis,
  });

  /// Reads what [toParameters] wrote, or returns null when [parameters] has no
  /// valid size or no cells.
  ///
  /// The parameters can come from a link that anyone can edit: cells outside
  /// the matrix are ignored.
  static MatrixState? tryFromParameters(Map<String, String> parameters) {
    final size = int.tryParse(parameters[_sizeKey] ?? '');
    final texts = parameters[_cellsKey]?.split(_cellSeparator);
    if (size == null || size < minSize || size > maxSize || texts == null) {
      return null;
    }

    final cells = texts.take(size * size).indexed.map((cell) {
      final (index, text) = cell;
      return MapEntry((row: index ~/ size, column: index % size), text);
    });

    return MatrixState(
      size: size,
      cells: Map.fromEntries(cells.where((cell) => cell.value.isNotEmpty)),
    );
  }

  // These are in saved calculations and in links: changing them breaks both.
  static const _sizeKey = 'size';
  static const _cellsKey = 'cells';

  /// No valid cell has it, while a comma can be the decimal separator.
  static const _cellSeparator = ';';

  /// The smallest number of rows and columns.
  static const minSize = 2;

  /// The largest number of rows and columns.
  static const maxSize = 5;

  /// The number of rows and columns.
  final int size;

  /// What the user typed in each cell. Those never edited are missing.
  ///
  /// It keeps the cells outside a matrix that was made smaller, so they are
  /// still there when it grows again.
  final Map<MatrixPosition, String> cells;

  /// The cells that couldn't be read when the user asked for the analysis.
  final Set<MatrixPosition> invalidCells;

  /// The cell being edited on phones, or null when there is none.
  final MatrixPosition? selectedCell;

  /// The decomposition on screen.
  final Decomposition decomposition;

  /// Everything the tool found out about the matrix.
  ///
  /// It is null until the user asks for it, and after every change of the
  /// matrix.
  final MatrixAnalysis? analysis;

  /// The places of all the cells, row by row.
  List<MatrixPosition> get positions {
    return List.generate(
      size * size,
      (index) => (row: index ~/ size, column: index % size),
    );
  }

  /// This state without the results: all that the form shows.
  ///
  /// It is equal to the one of another state when the form doesn't change, so
  /// the page can select it to not build the form again.
  MatrixState get input => copyWith(
    decomposition: const MatrixState().decomposition,
    analysis: () => null,
  );

  /// The matrix typed by the user, row by row, in a form that can go in a link.
  Map<String, String> toParameters() {
    final texts = positions.map((position) => cells[position] ?? '');

    return {
      _sizeKey: '$size',
      _cellsKey: texts.join(_cellSeparator),
    };
  }

  /// Creates a copy of this object with the given fields replaced.
  ///
  /// [selectedCell] and [analysis] are functions so that they can be replaced
  /// with null.
  MatrixState copyWith({
    int? size,
    Map<MatrixPosition, String>? cells,
    Set<MatrixPosition>? invalidCells,
    MatrixPosition? Function()? selectedCell,
    Decomposition? decomposition,
    MatrixAnalysis? Function()? analysis,
  }) {
    return MatrixState(
      size: size ?? this.size,
      cells: cells ?? this.cells,
      invalidCells: invalidCells ?? this.invalidCells,
      selectedCell: selectedCell == null ? this.selectedCell : selectedCell(),
      decomposition: decomposition ?? this.decomposition,
      analysis: analysis == null ? this.analysis : analysis(),
    );
  }

  @override
  List<Object?> get props => [
    size,
    cells,
    invalidCells,
    selectedCell,
    decomposition,
    analysis,
  ];
}
