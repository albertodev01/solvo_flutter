import 'package:material_ui/material_ui.dart';
import 'package:solvo_app/features/plot/plot.dart';
import 'package:solvo_app/l10n/l10n.dart';
import 'package:solvo_ui/solvo_ui.dart';

/// {@template function_field}
/// One function of the plot: the color of its curve, the text to edit and the
/// buttons that hide and remove it.
///
/// A field that appears empty takes the focus, because the user has just
/// asked for a new function.
/// {@endtemplate}
class FunctionField extends StatefulWidget {
  /// {@macro function_field}
  const new({
    required this.function,
    required this.number,
    required this.onChanged,
    required this.onVisibilityToggled,
    required this.onRemoved,
    super.key,
  });

  /// {@macro plot_function}
  final PlotFunction function;

  /// The position in the list, starting from 1.
  final int number;

  /// Called with the new text on every edit.
  final ValueChanged<String> onChanged;

  /// Called when the user shows or hides the curve.
  final VoidCallback onVisibilityToggled;

  /// Called when the user removes the function.
  final VoidCallback onRemoved;

  @override
  State<FunctionField> createState() => _FunctionFieldState();
}

class _FunctionFieldState extends State<FunctionField> {
  late final _controller = TextEditingController(
    text: widget.function.text,
  );
  final _hasFocus = ValueNotifier<bool>(false);

  /// The height of the field without an error.
  static const double _lineHeight = SolvoSpacing.s48;

  @override
  void dispose() {
    _controller.dispose();
    _hasFocus.dispose();

    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final FunctionField(:function, :number) = widget;
    final l10n = context.l10n;

    return Row(
      // An error makes the field taller: the rest stays next to the text.
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          height: _lineHeight,
          child: Center(
            child: _ColorDot(
              color: PlotGraph.colorOf(context.colors, function.colorIndex),
              filled: function.isVisible,
            ),
          ),
        ),
        const SizedBox(width: SolvoSpacing.s8),
        Expanded(
          child: Focus(
            canRequestFocus: false,
            skipTraversal: true,
            onFocusChange: (hasFocus) => _hasFocus.value = hasFocus,
            child: ValueListenableBuilder<bool>(
              valueListenable: _hasFocus,
              builder: (context, value, child) {
                final showError = function.isInvalid && !value;

                return SolvoTextField(
                  label: l10n.plotFunctionLabel(number),
                  showLabel: false,
                  prefix: 'y =',
                  controller: _controller,
                  autofocus: function.text.isEmpty,
                  textInputAction: TextInputAction.done,
                  errorText: showError ? l10n.plotInvalidFunction : null,
                  onChanged: widget.onChanged,
                );
              },
            ),
          ),
        ),
        SizedBox(
          height: _lineHeight,
          child: Row(
            children: [
              IconButton(
                icon: Icon(
                  function.isVisible
                      ? Icons.visibility_outlined
                      : Icons.visibility_off_outlined,
                ),
                tooltip: function.isVisible
                    ? l10n.plotHideAction(number)
                    : l10n.plotShowAction(number),
                visualDensity: VisualDensity.compact,
                onPressed: widget.onVisibilityToggled,
              ),
              IconButton(
                icon: const Icon(Icons.close),
                tooltip: l10n.plotRemoveAction(number),
                visualDensity: VisualDensity.compact,
                onPressed: widget.onRemoved,
              ),
            ],
          ),
        ),
      ],
    );
  }
}

/// The color of a curve, or only its outline while the curve is hidden.
class _ColorDot extends StatelessWidget {
  const new({
    required this.color,
    required this.filled,
  });

  final Color color;
  final bool filled;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: SolvoSpacing.s12,
      height: SolvoSpacing.s12,
      decoration: BoxDecoration(
        color: filled ? color : null,
        shape: BoxShape.circle,
        border: Border.all(color: color, width: SolvoSpacing.s2),
      ),
    );
  }
}
