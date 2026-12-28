import 'package:material_ui/material_ui.dart';
import 'package:solvo_app/l10n/l10n.dart';
import 'package:solvo_ui/solvo_ui.dart';

/// {@template coefficient_field}
/// The field of one coefficient.
///
/// It shows [text] also when something other than typing changes it, such as
/// clearing the equation.
/// {@endtemplate}
class CoefficientField extends StatefulWidget {
  /// {@macro coefficient_field}
  const new({
    required this.label,
    required this.text,
    required this.hintText,
    required this.isInvalid,
    required this.onEdited,
    required this.onSubmitted,
    super.key,
  });

  /// Which coefficient it is.
  final String label;

  /// What the user typed so far.
  final String text;

  /// The value used while the field is empty, or null when it can't be empty.
  final String? hintText;

  /// Whether the text couldn't be used. The form explains why.
  final bool isInvalid;

  /// Called with the new text on every edit.
  final ValueChanged<String> onEdited;

  /// Called when the user confirms from the keyboard.
  final VoidCallback onSubmitted;

  @override
  State<CoefficientField> createState() => _CoefficientFieldState();
}

class _CoefficientFieldState extends State<CoefficientField> {
  late final _controller = TextEditingController(text: widget.text);

  /// A size that fits texts of the current length, also complex values.
  /// Longer ones scroll.
  double get _fontSize => switch (widget.text.length) {
    <= 5 => 18,
    <= 8 => 15,
    _ => 12,
  };

  @override
  void didUpdateWidget(CoefficientField oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.text != _controller.text) {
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
      controller: _controller,
      hintText: widget.hintText,
      errorText: widget.isInvalid
          ? context.l10n.polynomialInvalidCoefficient
          : null,
      textAlign: TextAlign.center,
      textInputAction: TextInputAction.done,
      dense: true,
      fontSize: _fontSize,
      onChanged: widget.onEdited,
      onSubmitted: (_) => widget.onSubmitted(),
    );
  }
}
