import 'package:material_ui/material_ui.dart';
import 'package:solvo_app/core/input/input.dart';
import 'package:solvo_app/features/integral/integral.dart';
import 'package:solvo_app/l10n/l10n.dart';
import 'package:solvo_ui/solvo_ui.dart';

/// Called when the user types [text] in [field].
typedef IntegralFieldCallback = void Function(IntegralField field, String text);

/// {@template integral_form}
/// The function to integrate, its bounds and the number of intervals.
///
/// The fields start from the given texts, and then keep their own.
/// {@endtemplate}
class IntegralForm extends StatefulWidget {
  /// {@macro integral_form}
  const new({
    required this.functionText,
    required this.lowerText,
    required this.upperText,
    required this.invalidFields,
    required this.intervals,
    required this.onEdited,
    required this.onIntervalsChanged,
    required this.onSubmitted,
    this.ruleSelector,
    super.key,
  });

  /// The function, as typed by the user.
  final String functionText;

  /// The lower bound, as typed by the user.
  final String lowerText;

  /// The upper bound, as typed by the user.
  final String upperText;

  /// The fields that show an error.
  final Set<IntegralField> invalidFields;

  /// The number of intervals.
  final int intervals;

  /// Called on every edit of a field.
  final IntegralFieldCallback onEdited;

  /// Called with the new number of intervals.
  final ValueChanged<int> onIntervalsChanged;

  /// Called when the user asks for the result.
  final VoidCallback onSubmitted;

  /// The [RuleSelector], on desktops.
  ///
  /// When null, the form is for smaller windows, where the rules are in a
  /// [RuleList] and the button is below the slider.
  final Widget? ruleSelector;

  @override
  State<IntegralForm> createState() => _IntegralFormState();
}

class _IntegralFormState extends State<IntegralForm> {
  late final _function = TextEditingController(text: widget.functionText);
  late final _lower = TextEditingController(text: widget.lowerText);
  late final _upper = TextEditingController(text: widget.upperText);

  @override
  void dispose() {
    _function.dispose();
    _lower.dispose();
    _upper.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final ruleSelector = widget.ruleSelector;
    final slider = IntervalsSlider(
      intervals: widget.intervals,
      onChanged: widget.onIntervalsChanged,
    );
    final button = SolvoButton(
      label: l10n.integralSubmitAction,
      variant: SolvoButtonVariant.accent,
      onPressed: widget.onSubmitted,
    );

    return SolvoSectionCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: SolvoSpacing.s16,
        children: [
          _FormField(
            field: IntegralField.function,
            label: l10n.integralFunctionLabel,
            hintText: l10n.integralFunctionHint,
            errorText: l10n.integralInvalidFunction,
            prefix: 'f(x) =',
            controller: _function,
            form: widget,
          ),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: SolvoSpacing.s8,
            children: [
              Expanded(
                child: _FormField(
                  field: IntegralField.lowerBound,
                  label: l10n.integralLowerBoundLabel,
                  hintText: '0',
                  errorText: l10n.integralInvalidBound,
                  controller: _lower,
                  form: widget,
                ),
              ),
              Expanded(
                child: _FormField(
                  field: IntegralField.upperBound,
                  label: l10n.integralUpperBoundLabel,
                  hintText: 'pi',
                  errorText: l10n.integralInvalidBound,
                  controller: _upper,
                  form: widget,
                ),
              ),
            ],
          ),
          if (ruleSelector == null) ...[
            slider,
            button,
          ] else ...[
            ruleSelector,
            Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              spacing: SolvoSpacing.s16,
              children: [
                Expanded(child: slider),
                button,
              ],
            ),
          ],
        ],
      ),
    );
  }
}

/// One of the text fields of an [IntegralForm].
class _FormField extends StatelessWidget {
  const new({
    required this.field,
    required this.label,
    required this.hintText,
    required this.errorText,
    required this.controller,
    required this.form,
    this.prefix,
  });

  final IntegralField field;
  final String label;
  final String hintText;
  final String errorText;
  final String? prefix;
  final TextEditingController controller;
  final IntegralForm form;

  @override
  Widget build(BuildContext context) {
    return SolvoTextField(
      label: label,
      hintText: hintText,
      prefix: prefix,
      errorText: form.invalidFields.contains(field)
          ? context.l10n.inputErrorOf(controller.text, otherwise: errorText)
          : null,
      controller: controller,
      textInputAction: TextInputAction.done,
      onChanged: (text) => form.onEdited(field, text),
      onSubmitted: (_) => form.onSubmitted(),
    );
  }
}
