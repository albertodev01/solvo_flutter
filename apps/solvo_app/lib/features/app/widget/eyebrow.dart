import 'package:flutter/widgets.dart';
import 'package:solvo_ui/solvo_ui.dart';

/// {@template eyebrow}
/// A short line in small capitals that introduces what comes below it, such
/// as the group of a tool above its title.
/// {@endtemplate}
class Eyebrow extends StatelessWidget {
  /// {@macro eyebrow}
  const new(this.text, {super.key});

  /// The text, in its normal case.
  final String text;

  static const _fontSize = 13.0;

  @override
  Widget build(BuildContext context) {
    return Text(
      text.toUpperCase(),
      // Screen readers may spell out words that are all in capitals.
      semanticsLabel: text,
      style: context.textTheme.labelMedium?.copyWith(
        fontSize: _fontSize,
        fontWeight: FontWeight.w800,
        letterSpacing: _fontSize * 0.08,
      ),
    );
  }
}
