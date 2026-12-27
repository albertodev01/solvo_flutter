import 'package:flutter/widgets.dart';
import 'package:solvo_app/features/app/app.dart';
import 'package:solvo_ui/solvo_ui.dart';

/// {@template section_pair}
/// Two sections of a tool, usually the input and the results: side by side
/// with the same height where there is room, or one above the other.
/// {@endtemplate}
class SectionPair extends StatelessWidget {
  /// {@macro section_pair}
  const new({
    required this.first,
    required this.second,
    super.key,
  });

  /// The section on the left, or above.
  final Widget first;

  /// The section on the right, or below.
  final Widget second;

  /// The smallest width with the sections side by side.
  static const minWidth = 760.0;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        if (constraints.maxWidth >= minWidth) {
          return EqualHeightGrid(
            columns: 2,
            gap: SolvoSpacing.s16,
            children: [first, second],
          );
        }
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: SolvoSpacing.s16,
          children: [first, second],
        );
      },
    );
  }
}
