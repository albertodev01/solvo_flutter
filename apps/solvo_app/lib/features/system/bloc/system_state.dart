/// @docImport 'package:solvo_app/features/system/bloc/system_bloc.dart';
library;

import 'package:equatable/equatable.dart';
import 'package:solvo_app/core/matrices/matrix_position.dart';
import 'package:solvo_app/features/system/model/system_field.dart';
import 'package:solvo_solvers_repository/solvo_solvers_repository.dart';

/// {@template system_state}
/// The state of the [SystemBloc] bloc.
/// {@endtemplate}
class SystemState extends Equatable {
  /// {@macro system_state}
  const new({
    this.size = minSize,
    this.cells = const {},
    this.method = SystemMethod.gauss,
    this.texts = const {
      SystemField.relaxation: '1.1',
      SystemField.tolerance: '1e-10',
      SystemField.maxSteps: '50',
    },
    this.starts = const {},
    this.invalidCells = const {},
    this.invalidFields = const {},
    this.invalidStarts = const {},
    this.selectedCell,
    this.result,
  });

  /// Reads what [toParameters] wrote, or returns null when [parameters] has no
  /// valid size or no cells.
  ///
  /// The parameters can come from a link that anyone can edit. Those that are
  /// missing keep their default value, like a method that doesn't exist.
  static SystemState? tryFromParameters(Map<String, String> parameters) {
    final size = int.tryParse(parameters[_sizeKey] ?? '');
    final cells = parameters[_cellsKey]?.split(_separator);
    if (size == null || size < minSize || size > maxSize || cells == null) {
      return null;
    }

    const initial = SystemState();
    final positions = _positionsOf(size);
    final starts = parameters[_startsKey]?.split(_separator) ?? const [];

    return SystemState(
      size: size,
      cells: Map.fromEntries(
        cells
            .take(positions.length)
            .indexed
            .map((cell) => MapEntry(positions[cell.$1], cell.$2))
            .where((cell) => cell.value.isNotEmpty),
      ),
      method:
          SystemMethod.values.asNameMap()[parameters[_methodKey]] ??
          initial.method,
      texts: _fieldKeys.map(
        (field, key) => MapEntry(
          field,
          parameters[key] ?? initial.textOf(field),
        ),
      ),
      starts: Map.fromEntries(
        starts
            .take(size)
            .indexed
            .map((start) => MapEntry(start.$1, start.$2))
            .where((start) => start.value.isNotEmpty),
      ),
    );
  }

  // These are in saved calculations and in links: changing them breaks both.
  static const _sizeKey = 'size';
  static const _cellsKey = 'cells';
  static const _methodKey = 'method';
  static const _startsKey = 'x0';
  static const Map<SystemField, String> _fieldKeys = {
    SystemField.relaxation: 'w',
    SystemField.tolerance: 'tol',
    SystemField.maxSteps: 'n',
  };

  /// No valid value has it, while a comma can be the decimal separator.
  static const _separator = ';';

  /// The smallest number of equations.
  static const minSize = 2;

  /// The largest number of equations.
  static const maxSize = 5;

  /// The column of the known values in [cells], whatever the size is. This way,
  /// they are still beside their equation when the size changes.
  static const int knownColumn = maxSize;

  /// The number of equations and of unknowns.
  final int size;

  /// What the user typed in each cell of the augmented matrix. Those never
  /// edited are missing.
  ///
  /// It keeps the cells outside a matrix that was made smaller, so they are
  /// still there when it grows again.
  final Map<MatrixPosition, String> cells;

  /// How the system is solved.
  final SystemMethod method;

  /// What the user typed in each of the settings of the iterative methods.
  final Map<SystemField, String> texts;

  /// What the user typed as the starting value of each unknown, whose index
  /// starts from 0. Those never edited are missing.
  final Map<int, String> starts;

  /// The cells that couldn't be read when the user asked for the solution.
  final Set<MatrixPosition> invalidCells;

  /// The settings that couldn't be read when the user asked for the solution.
  final Set<SystemField> invalidFields;

  /// The unknowns whose starting value couldn't be read when the user asked for
  /// the solution.
  final Set<int> invalidStarts;

  /// The cell being edited on phones, or null when there is none.
  final MatrixPosition? selectedCell;

  /// What the method found.
  ///
  /// It is null until the user asks for it, and after every change.
  final SystemResult? result;

  /// The places of all the cells, row by row. The last one of each row is in
  /// the [knownColumn].
  List<MatrixPosition> get positions => _positionsOf(size);

  /// What the user typed in [field].
  String textOf(SystemField field) => texts[field] ?? '';

  static List<MatrixPosition> _positionsOf(int size) {
    final columnCount = size + 1;

    return List.generate(size * columnCount, (index) {
      final column = index % columnCount;
      return (
        row: index ~/ columnCount,
        column: column == size ? knownColumn : column,
      );
    });
  }

  /// This state with only what the form of the matrix shows.
  ///
  /// It is equal to the one of another state when that form doesn't change, so
  /// the page can select it to not build the form again.
  SystemState get matrixInput => SystemState(
    size: size,
    cells: cells,
    invalidCells: invalidCells,
    selectedCell: selectedCell,
  );

  /// This state with only what the form of the method shows, except for why the
  /// method failed.
  ///
  /// Like [matrixInput], it only changes with its form.
  SystemState get methodInput => SystemState(
    size: size,
    method: method,
    texts: texts,
    starts: starts,
    invalidFields: invalidFields,
    invalidStarts: invalidStarts,
  );

  /// The input of the user, in a form that can go in a link.
  ///
  /// The settings are there only when the method needs them.
  Map<String, String> toParameters() {
    final fields = _fieldKeys.entries.where(
      (entry) => entry.key != SystemField.relaxation || method.hasRelaxation,
    );
    final startTexts = List.generate(size, (index) => starts[index] ?? '');

    return {
      _sizeKey: '$size',
      _cellsKey: positions
          .map((position) => cells[position] ?? '')
          .join(_separator),
      _methodKey: method.name,
      if (method.isIterative) ...{
        ...Map<String, String>.fromEntries(
          fields.map((entry) => MapEntry(entry.value, textOf(entry.key))),
        ),
        _startsKey: startTexts.join(_separator),
      },
    };
  }

  /// Creates a copy of this object with the given fields replaced.
  ///
  /// [selectedCell] and [result] are functions so that they can be replaced
  /// with null.
  SystemState copyWith({
    int? size,
    Map<MatrixPosition, String>? cells,
    SystemMethod? method,
    Map<SystemField, String>? texts,
    Map<int, String>? starts,
    Set<MatrixPosition>? invalidCells,
    Set<SystemField>? invalidFields,
    Set<int>? invalidStarts,
    MatrixPosition? Function()? selectedCell,
    SystemResult? Function()? result,
  }) {
    return SystemState(
      size: size ?? this.size,
      cells: cells ?? this.cells,
      method: method ?? this.method,
      texts: texts ?? this.texts,
      starts: starts ?? this.starts,
      invalidCells: invalidCells ?? this.invalidCells,
      invalidFields: invalidFields ?? this.invalidFields,
      invalidStarts: invalidStarts ?? this.invalidStarts,
      selectedCell: selectedCell == null ? this.selectedCell : selectedCell(),
      result: result == null ? this.result : result(),
    );
  }

  @override
  List<Object?> get props => [
    size,
    cells,
    method,
    texts,
    starts,
    invalidCells,
    invalidFields,
    invalidStarts,
    selectedCell,
    result,
  ];
}
