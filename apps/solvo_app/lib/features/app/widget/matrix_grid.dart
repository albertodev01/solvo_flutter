import 'package:material_ui/material_ui.dart';
import 'package:solvo_ui/solvo_ui.dart';

/// {@template matrix_grid}
/// Lays out the cells of a matrix between two brackets.
///
/// The cells share the available width, up to [maxCellWidth] each.
/// {@endtemplate}
class MatrixGrid extends StatelessWidget {
  /// {@macro matrix_grid}
  const new({
    required this.columnCount,
    required this.gap,
    required this.cells,
    this.headers,
    this.isAugmented = false,
    super.key,
  }) : assert(
         cells.length % columnCount == 0,
         'Every row must have the same number of cells',
       ),
       assert(
         headers == null || headers.length == columnCount,
         'Every column must have a header',
       );

  /// The number of columns.
  final int columnCount;

  /// The space between rows and between columns.
  final double gap;

  /// The cells, row by row.
  final List<Widget> cells;

  /// The name of each column, or null when they don't have one.
  final List<String>? headers;

  /// Whether the last column has the known values of a system of equations,
  /// which a line separates from the rest.
  final bool isAugmented;

  /// The largest width of a cell.
  static const maxCellWidth = 96.0;

  @override
  Widget build(BuildContext context) {
    final headers = this.headers;
    final lineWidth = isAugmented ? _GridRow.lineWidth + gap : 0.0;
    final maxWidth =
        columnCount * maxCellWidth +
        (columnCount - 1) * gap +
        lineWidth +
        SolvoMatrixFrame.padding.horizontal;

    return Center(
      heightFactor: 1,
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: maxWidth),
        child: SolvoMatrixFrame(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            spacing: gap,
            children: [
              if (headers != null)
                _GridRow(
                  gap: gap,
                  lineColor: isAugmented ? Colors.transparent : null,
                  children: headers.map(_Header.new).toList(),
                ),
              ...List.generate(
                cells.length ~/ columnCount,
                (row) => _GridRow(
                  gap: gap,
                  lineColor: isAugmented ? context.colors.textSecondary : null,
                  children: cells
                      .skip(row * columnCount)
                      .take(columnCount)
                      .toList(),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Equally wide [children] in a row, with a line before the last one when
/// [lineColor] isn't null.
class _GridRow extends StatelessWidget {
  const new({
    required this.gap,
    required this.lineColor,
    required this.children,
  });

  static const double lineWidth = SolvoSpacing.s2;

  final double gap;
  final Color? lineColor;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final lineColor = this.lineColor;
    final cells = children
        .map<Widget>((child) => Expanded(child: child))
        .toList();
    if (lineColor == null) {
      return Row(spacing: gap, children: cells);
    }

    // The line is as tall as the cells.
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: gap,
        children: [
          ...cells.take(cells.length - 1),
          SizedBox(
            width: lineWidth,
            child: ColoredBox(color: lineColor),
          ),
          cells.last,
        ],
      ),
    );
  }
}

/// The name of a column.
class _Header extends StatelessWidget {
  const new(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    // The cells already have a complete name.
    return ExcludeSemantics(
      child: Text(
        text,
        textAlign: TextAlign.center,
        style: SolvoFieldLabel.styleOf(context),
      ),
    );
  }
}
