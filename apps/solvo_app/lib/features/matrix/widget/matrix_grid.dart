import 'package:material_ui/material_ui.dart';
import 'package:solvo_ui/solvo_ui.dart';

/// {@template matrix_grid}
/// Lays out the cells of a square matrix between two brackets.
///
/// The cells share the available width, up to [maxCellWidth] each.
/// {@endtemplate}
class MatrixGrid extends StatelessWidget {
  /// {@macro matrix_grid}
  const new({
    required this.size,
    required this.gap,
    required this.cells,
    super.key,
  }) : assert(cells.length == size * size, 'The matrix must be square');

  /// The number of rows and columns.
  final int size;

  /// The space between rows and between columns.
  final double gap;

  /// The cells, row by row.
  final List<Widget> cells;

  /// The largest width of a cell.
  static const maxCellWidth = 96.0;

  @override
  Widget build(BuildContext context) {
    final maxWidth =
        size * maxCellWidth +
        (size - 1) * gap +
        SolvoMatrixFrame.padding.horizontal;

    return Center(
      heightFactor: 1,
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: maxWidth),
        child: SolvoMatrixFrame(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            spacing: gap,
            children: List.generate(
              size,
              (row) => Row(
                spacing: gap,
                children: cells
                    .skip(row * size)
                    .take(size)
                    .map((cell) => Expanded(child: cell))
                    .toList(),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
