import 'package:material_ui/material_ui.dart';
import 'package:solvo_app/core/layout/layout.dart';
import 'package:solvo_ui/solvo_ui.dart';

/// The text of a cell of a [ResultTable], and whether it stands out.
typedef ResultCell = ({String text, bool emphasized});

/// {@template result_table}
/// Numbers in rows and columns below a header.
///
/// Texts never wrap: they shrink when they are wider than their column. The
/// first column is aligned to the start and the others to the end, so that
/// numbers are easy to compare.
/// {@endtemplate}
class ResultTable extends StatelessWidget {
  /// {@macro result_table}
  const new({
    required this.columnFlexes,
    required this.headers,
    required this.rows,
    this.scrollable = false,
    this.dense = false,
    super.key,
  });

  /// How wide each column is, relative to the others.
  final List<int> columnFlexes;

  /// The name of each column.
  final List<String> headers;

  /// The cells, row by row.
  final List<List<ResultCell>> rows;

  /// Whether the rows scroll below the header when they don't fit, which needs
  /// a limited height.
  ///
  /// When false, the table is as tall as its content.
  final bool scrollable;

  /// Whether the text is smaller, to fit many columns.
  final bool dense;

  @override
  Widget build(BuildContext context) {
    final body = _Rows(columnFlexes: columnFlexes, rows: rows, dense: dense);

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _Rows(
          columnFlexes: columnFlexes,
          rows: [
            headers.map((text) => (text: text, emphasized: false)).toList(),
          ],
          isHeader: true,
          dense: dense,
        ),
        if (scrollable) Flexible(child: ScrollPanel(child: body)) else body,
      ],
    );
  }
}

/// The header or the body of a [ResultTable]. They are two tables, so that the
/// header stays in place, and have the same columns.
class _Rows extends StatelessWidget {
  const new({
    required this.columnFlexes,
    required this.rows,
    required this.dense,
    this.isHeader = false,
  });

  final List<int> columnFlexes;
  final List<List<ResultCell>> rows;
  final bool dense;
  final bool isHeader;

  @override
  Widget build(BuildContext context) {
    final line = BoxDecoration(
      border: Border(
        bottom: BorderSide(
          color: context.colors.border,
          width: isHeader ? SolvoSpacing.s2 : 1,
        ),
      ),
    );

    return Table(
      columnWidths: columnFlexes
          .map((flex) => FlexColumnWidth(flex.toDouble()))
          .toList()
          .asMap(),
      defaultVerticalAlignment: TableCellVerticalAlignment.middle,
      children: rows.indexed.map((row) {
        final (rowIndex, cells) = row;
        final hasLine = isHeader || rowIndex < rows.length - 1;

        return TableRow(
          decoration: hasLine ? line : null,
          children: cells.indexed.map((entry) {
            final (columnIndex, cell) = entry;

            return _Cell(
              cell: cell,
              isHeader: isHeader,
              isFirst: columnIndex == 0,
              dense: dense,
            );
          }).toList(),
        );
      }).toList(),
    );
  }
}

/// One line of text, which shrinks when it is wider than its column.
class _Cell extends StatelessWidget {
  const new({
    required this.cell,
    required this.isHeader,
    required this.isFirst,
    required this.dense,
  });

  final ResultCell cell;
  final bool isHeader;
  final bool isFirst;
  final bool dense;

  @override
  Widget build(BuildContext context) {
    final (:text, :emphasized) = cell;
    final isStrong = isHeader || emphasized;

    return Padding(
      padding: EdgeInsets.symmetric(
        horizontal: dense ? SolvoSpacing.s4 : SolvoSpacing.s8,
        vertical: SolvoSpacing.s8,
      ),
      child: FittedBox(
        fit: BoxFit.scaleDown,
        alignment: isFirst
            ? AlignmentDirectional.centerStart
            : AlignmentDirectional.centerEnd,
        child: Text(
          text,
          style: context.textTheme.titleSmall?.copyWith(
            color: emphasized ? context.colors.textHeading : null,
            fontSize: isHeader || dense
                ? SolvoFontSizes.f12
                : SolvoFontSizes.f15,
            fontWeight: isStrong ? FontWeight.w800 : FontWeight.w700,
            fontFeatures: const [FontFeature.tabularFigures()],
          ),
        ),
      ),
    );
  }
}
