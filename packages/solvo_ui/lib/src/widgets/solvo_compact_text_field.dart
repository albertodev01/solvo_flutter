import 'package:material_ui/material_ui.dart';
import 'package:solvo_ui/src/tokens/solvo_font_sizes.dart';
import 'package:solvo_ui/src/widgets/solvo_text_field.dart';

/// {@template solvo_compact_text_field}
/// A field for one short value, such as a coefficient or a cell of a matrix,
/// to put beside others like it.
///
/// The value is in the middle, and gets smaller as it gets longer. The field
/// follows [text], so it also shows the changes that don't come from typing,
/// such as clearing a form: update it after each call to [onChanged].
///
/// ```dart
/// SolvoCompactTextField(
///   label: 'x²',
///   text: state.coefficient,
///   hintText: '0',
///   errorText: state.isValid ? null : 'Not a valid value',
///   onChanged: (text) => bloc.add(CoefficientEdited(text)),
/// )
/// ```
/// {@endtemplate}
class SolvoCompactTextField extends StatefulWidget {
  /// {@macro solvo_compact_text_field}
  const new({
    required this.label,
    required this.text,
    this.showLabel = true,
    this.isNarrow = false,
    this.hintText,
    this.errorText,
    this.fillColor,
    this.onChanged,
    this.onSubmitted,
    super.key,
  });

  /// What the value is. Screen readers always announce it.
  final String label;

  /// The value to show.
  final String text;

  /// Whether [label] is visible above the field.
  final bool showLabel;

  /// Whether there is little room, as in the cells of a large matrix: the text
  /// gets smaller sooner.
  final bool isNarrow;

  /// An example shown while the field is empty.
  final String? hintText;

  /// Why the value is not valid, for screen readers. When it isn't null, the
  /// border is red.
  final String? errorText;

  /// The background while the field doesn't have the focus. When null, it is
  /// the one of all the other fields.
  final Color? fillColor;

  /// Called with the new text on every edit.
  final ValueChanged<String>? onChanged;

  /// Called with the text when the user confirms it from the keyboard.
  final ValueChanged<String>? onSubmitted;

  @override
  State<SolvoCompactTextField> createState() => _SolvoCompactTextFieldState();
}

class _SolvoCompactTextFieldState extends State<SolvoCompactTextField> {
  late final _controller = TextEditingController(text: widget.text);

  /// A size that fits the current text, also when it is a complex value.
  /// Longer ones scroll.
  double get _fontSize {
    final length = widget.text.length + (widget.isNarrow ? 1 : 0);

    return switch (length) {
      <= 5 => SolvoFontSizes.f18,
      <= 8 => SolvoFontSizes.f15,
      _ => SolvoFontSizes.f12,
    };
  }

  @override
  void didUpdateWidget(SolvoCompactTextField oldWidget) {
    super.didUpdateWidget(oldWidget);
    // While the user types, the controller already has the new text: setting it
    // again would move the cursor.
    if (widget.text != oldWidget.text && widget.text != _controller.text) {
      _controller.text = widget.text;
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SolvoTextField(
      label: widget.label,
      showLabel: widget.showLabel,
      controller: _controller,
      hintText: widget.hintText,
      errorText: widget.errorText,
      textAlign: TextAlign.center,
      textInputAction: TextInputAction.done,
      dense: true,
      fontSize: _fontSize,
      fillColor: widget.fillColor,
      onChanged: widget.onChanged,
      onSubmitted: widget.onSubmitted,
    );
  }
}
