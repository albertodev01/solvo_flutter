import 'package:flutter/widgets.dart';

/// {@template equal_height_grid}
/// Rows of equally wide children, each as tall as the tallest of its row.
///
/// Unlike with a `GridView`, the height follows the content, so longer
/// translations and larger fonts still fit.
///
/// It measures its children twice and builds them all at once, so it's meant
/// for a few small ones. They must support intrinsic sizes, which excludes
/// `LayoutBuilder` and lazy lists.
/// {@endtemplate}
class EqualHeightGrid extends StatelessWidget {
  /// {@macro equal_height_grid}
  const new({
    required this.columns,
    required this.gap,
    required this.children,
    super.key,
  }) : assert(columns > 0, 'columns must be positive');

  /// How many children there are in a row.
  final int columns;

  /// The space between rows and between columns.
  final double gap;

  /// The children, row by row.
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final rowCount = (children.length / columns).ceil();

    return Column(
      mainAxisSize: MainAxisSize.min,
      spacing: gap,
      children: List.generate(rowCount, (row) {
        return IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: gap,
            children: List.generate(columns, (column) {
              final index = row * columns + column;

              return Expanded(
                child: index < children.length
                    ? children[index]
                    : const SizedBox.shrink(),
              );
            }),
          ),
        );
      }),
    );
  }
}
