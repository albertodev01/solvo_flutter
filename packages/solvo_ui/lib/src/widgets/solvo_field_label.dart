import 'package:material_ui/material_ui.dart';
import 'package:solvo_ui/src/extensions/build_context_theme.dart';
import 'package:solvo_ui/src/tokens/solvo_font_sizes.dart';

/// {@template solvo_field_label}
/// The name above an input, such as a text field, a slider or a group of
/// options.
///
/// `SolvoTextField` already has one. Use this for the inputs that don't, so
/// that all the labels of a form look the same.
/// {@endtemplate}
class SolvoFieldLabel extends StatelessWidget {
  /// {@macro solvo_field_label}
  const new(
    this.text, {
    super.key,
  });

  /// The name of the input.
  final String text;

  /// The style of the label, for texts beside it that must match.
  static TextStyle? styleOf(BuildContext context) {
    return context.textTheme.labelMedium?.copyWith(
      fontSize: SolvoFontSizes.f13,
      fontWeight: FontWeight.w800,
    );
  }

  @override
  Widget build(BuildContext context) => Text(
    text,
    style: styleOf(context),
  );
}
