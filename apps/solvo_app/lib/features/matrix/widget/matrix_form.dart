import 'package:material_ui/material_ui.dart';
import 'package:solvo_app/core/matrices/matrices.dart';
import 'package:solvo_app/features/matrix/matrix.dart';
import 'package:solvo_app/l10n/l10n.dart';
import 'package:solvo_ui/solvo_ui.dart';

/// {@template matrix_form}
/// The size and the cells of the matrix, with the button that analyzes it.
/// {@endtemplate}
class MatrixForm extends StatelessWidget {
  /// {@macro matrix_form}
  const new({
    required this.size,
    required this.cells,
    required this.invalidCells,
    required this.onSizeChanged,
    required this.onCellEdited,
    required this.onSubmitted,
    this.selectedCell,
    this.onCellSelected,
    super.key,
  });

  /// The number of rows and columns.
  final int size;

  /// What the user typed in each cell.
  final Map<MatrixPosition, String> cells;

  /// The cells that show an error.
  final Set<MatrixPosition> invalidCells;

  /// The cell in the [MatrixEntryBar], on phones.
  final MatrixPosition? selectedCell;

  /// Called with the new number of rows and columns.
  final ValueChanged<int> onSizeChanged;

  /// Called on every edit of a cell.
  final MatrixCellCallback onCellEdited;

  /// Called with the tapped cell, on phones.
  ///
  /// When null, the user types directly in the cells.
  final ValueChanged<MatrixPosition>? onCellSelected;

  /// Called when the user asks for the analysis.
  final VoidCallback onSubmitted;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final hasButtons = onCellSelected != null;

    return SolvoSectionCard(
      title: l10n.matrixFormTitle,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        spacing: SolvoSpacing.s16,
        children: [
          MatrixSizeControl(
            size: size,
            minSize: MatrixState.minSize,
            maxSize: MatrixState.maxSize,
            onChanged: onSizeChanged,
          ),
          MatrixGrid(
            columnCount: size,
            gap: hasButtons ? SolvoSpacing.s4 : SolvoSpacing.s8,
            cells: List.generate(size * size, (index) {
              final position = (row: index ~/ size, column: index % size);
              return _Cell(
                key: ValueKey(position),
                position: position,
                form: this,
              );
            }),
          ),
          MatrixInputMessage(
            invalidTexts: invalidCells.map((cell) => cells[cell] ?? ''),
            hasButtons: hasButtons,
          ),
          SolvoButton(
            label: l10n.matrixSubmitAction,
            variant: SolvoButtonVariant.accent,
            onPressed: onSubmitted,
          ),
        ],
      ),
    );
  }
}

/// One of the cells of a [MatrixForm].
class _Cell extends StatelessWidget {
  const new({
    required this.position,
    required this.form,
    super.key,
  });

  final MatrixPosition position;
  final MatrixForm form;

  @override
  Widget build(BuildContext context) {
    final onCellSelected = form.onCellSelected;

    return MatrixCell(
      label: context.l10n.matrixCellLabel(
        position.row + 1,
        position.column + 1,
      ),
      text: form.cells[position] ?? '',
      isSelected: position == form.selectedCell,
      isInvalid: form.invalidCells.contains(position),
      onEdited: (text) => form.onCellEdited(position, text),
      onSelected: onCellSelected == null
          ? null
          : () => onCellSelected(position),
      onSubmitted: form.onSubmitted,
    );
  }
}
