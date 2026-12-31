import 'package:material_ui/material_ui.dart';
import 'package:solvo_app/core/matrices/matrices.dart';
import 'package:solvo_app/features/system/system.dart';
import 'package:solvo_app/l10n/generated/app_localizations.dart';
import 'package:solvo_app/l10n/l10n.dart';
import 'package:solvo_solvers_repository/solvo_solvers_repository.dart';
import 'package:solvo_ui/solvo_ui.dart';

/// {@template system_form}
/// The size and the cells of the augmented matrix, which has the coefficients
/// of the equations and, after a line, the known values.
/// {@endtemplate}
class SystemForm extends StatelessWidget {
  /// {@macro system_form}
  const new({
    required this.size,
    required this.positions,
    required this.cells,
    required this.invalidCells,
    required this.onSizeChanged,
    required this.onCellEdited,
    required this.onSubmitted,
    this.selectedCell,
    this.onCellSelected,
    super.key,
  });

  /// The number of equations and of unknowns.
  final int size;

  /// The places of the cells, row by row.
  final List<MatrixPosition> positions;

  /// What the user typed in each cell.
  final Map<MatrixPosition, String> cells;

  /// The cells that show an error.
  final Set<MatrixPosition> invalidCells;

  /// The cell in the [MatrixEntryBar], on phones.
  final MatrixPosition? selectedCell;

  /// Called with the new number of equations.
  final ValueChanged<int> onSizeChanged;

  /// Called on every edit of a cell.
  final MatrixCellCallback onCellEdited;

  /// Called with the tapped cell, on phones.
  ///
  /// When null, the user types directly in the cells.
  final ValueChanged<MatrixPosition>? onCellSelected;

  /// Called when the user confirms from the keyboard.
  final VoidCallback onSubmitted;

  /// The localized name of the cell at [position].
  static String labelOf(AppLocalizations l10n, MatrixPosition position) {
    final MatrixPosition(:row, :column) = position;

    return column == SystemState.knownColumn
        ? l10n.systemKnownValueLabel(row + 1)
        : l10n.matrixCellLabel(row + 1, column + 1);
  }

  @override
  Widget build(BuildContext context) {
    final hasButtons = onCellSelected != null;

    return SolvoSectionCard(
      title: context.l10n.systemFormTitle,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        spacing: SolvoSpacing.s16,
        children: [
          MatrixSizeControl(
            size: size,
            minSize: SystemState.minSize,
            maxSize: SystemState.maxSize,
            onChanged: onSizeChanged,
          ),
          MatrixGrid(
            columnCount: size + 1,
            gap: hasButtons ? SolvoSpacing.s4 : SolvoSpacing.s8,
            headers: [...List.generate(size, formatUnknown), 'b'],
            isAugmented: true,
            cells: positions.map((position) {
              return _Cell(
                key: ValueKey(position),
                position: position,
                form: this,
              );
            }).toList(),
          ),
          MatrixInputMessage(
            invalidTexts: invalidCells.map((cell) => cells[cell] ?? ''),
            hasButtons: hasButtons,
          ),
        ],
      ),
    );
  }
}

/// One of the cells of a [SystemForm].
class _Cell extends StatelessWidget {
  const new({
    required this.position,
    required this.form,
    super.key,
  });

  final MatrixPosition position;
  final SystemForm form;

  @override
  Widget build(BuildContext context) {
    final onCellSelected = form.onCellSelected;

    return MatrixCell(
      label: SystemForm.labelOf(context.l10n, position),
      text: form.cells[position] ?? '',
      isSelected: position == form.selectedCell,
      isInvalid: form.invalidCells.contains(position),
      onEdited: (text) => form.onCellEdited(position, text),
      onSelected: onCellSelected == null
          ? null
          : () => onCellSelected(position),
      onSubmitted: form.onSubmitted,
      fillColor: position.column == SystemState.knownColumn
          ? context.colors.surfaceFocused
          : null,
    );
  }
}
