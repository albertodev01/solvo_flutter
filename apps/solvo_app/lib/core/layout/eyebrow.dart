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

  @override
  Widget build(BuildContext context) {
    const fontSize = SolvoFontSizes.f13;

    return Text(
      text.toUpperCase(),
      semanticsLabel: text,
      style: context.textTheme.labelMedium?.copyWith(
        fontSize: fontSize,
        fontWeight: FontWeight.w800,
        letterSpacing: fontSize * 0.08,
      ),
    );
  }
}
