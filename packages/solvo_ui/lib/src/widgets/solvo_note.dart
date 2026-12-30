import 'package:material_ui/material_ui.dart';
import 'package:solvo_ui/src/extensions/build_context_theme.dart';

/// {@template solvo_note}
/// A short text that helps to use or to read what is near it, such as an
/// example of what to type or why a result is missing.
///
/// Use `SolvoFeedback` instead for what the user must not miss, such as an
/// error.
///
/// ```dart
/// const SolvoNote(
///   'You can also type complex values, such as 3+2i.',
///   textAlign: TextAlign.center,
/// )
/// ```
/// {@endtemplate}
class SolvoNote extends StatelessWidget {
  /// {@macro solvo_note}
  const new(
    this.text, {
    this.textAlign,
    super.key,
  });

  /// The text to show. It goes to a new line when it is long.
  final String text;

  /// How the text is aligned. When null, it is at the start.
  final TextAlign? textAlign;

  @override
  Widget build(BuildContext context) => Text(
    text,
    textAlign: textAlign,
    style: context.textTheme.bodyMedium?.copyWith(
      fontWeight: FontWeight.w600,
    ),
  );
}
