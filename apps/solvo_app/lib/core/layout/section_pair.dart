import 'package:flutter/widgets.dart';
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
    this.firstFlex = 1,
    this.secondFlex = 1,
    super.key,
  });

  /// The section on the left, or above.
  final Widget first;

  /// The section on the right, or below.
  final Widget second;

  /// How wide [first] is compared to [second], when they are side by side.
  final int firstFlex;

  /// How wide [second] is compared to [first], when they are side by side.
  final int secondFlex;

  /// The smallest width with the sections side by side.
  static const minWidth = 760.0;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        if (constraints.maxWidth >= minWidth) {
          return IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: SolvoSpacing.s16,
              children: [
                Expanded(flex: firstFlex, child: first),
                Expanded(flex: secondFlex, child: second),
              ],
            ),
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
