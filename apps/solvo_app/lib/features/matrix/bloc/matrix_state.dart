import 'package:equatable/equatable.dart';
import 'package:solvo_app/features/matrix/bloc/matrix_bloc.dart';
import 'package:solvo_app/features/matrix/model/decomposition.dart';
import 'package:solvo_app/features/matrix/model/matrix_analysis.dart';
import 'package:solvo_app/features/matrix/model/matrix_position.dart';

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

  /// {@macro matrix_analysis}
  ///
  /// It is null until the user asks for it, and after every change of the
  /// matrix.
  final MatrixAnalysis? analysis;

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
