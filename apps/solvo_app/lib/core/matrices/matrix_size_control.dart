import 'package:flutter/widgets.dart';
import 'package:solvo_app/l10n/l10n.dart';
import 'package:solvo_ui/solvo_ui.dart';

/// {@template matrix_size_control}
/// Chooses the number of rows and columns of a square matrix.
/// {@endtemplate}
class MatrixSizeControl extends StatelessWidget {
  /// {@macro matrix_size_control}
  const new({
    required this.size,
    required this.minSize,
    required this.maxSize,
    required this.onChanged,
    super.key,
  });

  /// The current number of rows and columns.
  final int size;

  /// The smallest size to choose from.
  final int minSize;

  /// The largest size to choose from.
  final int maxSize;

  /// Called with the tapped size.
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    return SolvoSegmentedControl<int>(
      segments: List.generate(
        maxSize - minSize + 1,
        (index) {
          final value = minSize + index;
          return SolvoSegment(value: value, label: '$value x $value');
        },
      ),
      selected: size,
      onChanged: onChanged,
      expanded: true,
      semanticsLabel: context.l10n.matrixSizeLabel,
    );
  }
}
