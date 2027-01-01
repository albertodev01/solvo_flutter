import 'package:material_ui/material_ui.dart';
import 'package:solvo_ui/src/extensions/build_context_theme.dart';
import 'package:solvo_ui/src/tokens/solvo_font_sizes.dart';
import 'package:solvo_ui/src/tokens/solvo_radius.dart';
import 'package:solvo_ui/src/tokens/solvo_spacing.dart';
import 'package:solvo_ui/src/widgets/solvo_field_label.dart';

/// {@template solvo_text_field}
/// A single-line input for numbers and mathematical expressions.
///
/// Autocorrection, suggestions and smart punctuation are off because they
/// would silently change what was typed, for example `--` into a dash. The
/// field is disabled when [enabled] is false.
///
/// ```dart
/// SolvoTextField(
///   label: 'Equation',
///   prefix: 'f(x) =',
///   suffix: '= 0',
///   errorText: state.isValid ? null : 'Check the expression',
///   onChanged: (text) => bloc.add(EquationChanged(text)),
/// )
/// ```
/// {@endtemplate}
class SolvoTextField extends StatelessWidget {
  /// {@macro solvo_text_field}
  const new({
    required this.label,
    this.showLabel = true,
    this.controller,
    this.focusNode,
    this.onChanged,
    this.onSubmitted,
    this.prefix,
    this.suffix,
    this.hintText,
    this.errorText,
    this.keyboardType,
    this.textInputAction,
    this.textAlign = TextAlign.start,
    this.enabled = true,
    this.autofocus = false,
    this.dense = false,
    this.fontSize = _defaultFontSize,
    this.fillColor,
    super.key,
  });

  static const double _defaultFontSize = SolvoFontSizes.f18;

  /// What the field is for. Screen readers always announce it.
  final String label;

  /// Whether [label] is visible above the field.
  final bool showLabel;

  /// Holds the text; when null, the field manages its own.
  final TextEditingController? controller;

  /// Controls the focus; when null, the field manages its own.
  final FocusNode? focusNode;

  /// Called with the new text on every edit.
  final ValueChanged<String>? onChanged;

  /// Called with the text when the user confirms it from the keyboard.
  final ValueChanged<String>? onSubmitted;

  /// Fixed text before the input, such as `f(x) =`.
  final String? prefix;

  /// Fixed text after the input, such as `= 0`.
  final String? suffix;

  /// An example shown while the field is empty.
  final String? hintText;

  /// Why the text is not valid; when null, the field shows no error.
  final String? errorText;

  /// The on-screen keyboard to open.
  final TextInputType? keyboardType;

  /// The action button of the on-screen keyboard.
  final TextInputAction? textInputAction;

  /// How the text is aligned inside the field.
  final TextAlign textAlign;

  /// Whether the text can be edited.
  final bool enabled;

  /// Whether the field takes the focus as soon as it appears.
  final bool autofocus;

  /// Whether the field is one of many in a grid, such as a cell of a matrix.
  ///
  /// It leaves more room for the text, and [errorText] only turns the border
  /// red: it is announced by screen readers, but it isn't visible.
  final bool dense;

  /// The size of the text, to fit long ones in a [dense] field.
  ///
  /// The height of a [dense] field doesn't depend on it, so that all the cells
  /// of a row are equally tall.
  final double fontSize;

  /// The background while the field doesn't have the focus, to tell apart some
  /// of the fields in a grid.
  ///
  /// When null, it is the one of all the other fields.
  final Color? fillColor;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final inputStyle = context.textTheme.titleMedium?.copyWith(
      color: enabled ? colors.textHeading : colors.textDisabled,
      fontSize: fontSize,
      fontFeatures: const [FontFeature.tabularFigures()],
    );

    return MergeSemantics(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: SolvoSpacing.s4,
        children: [
          if (showLabel) SolvoFieldLabel(label),
          Semantics(
            label: showLabel ? null : label,
            hint: dense ? errorText : null,
            child: TextField(
              controller: controller,
              focusNode: focusNode,
              onChanged: onChanged,
              onSubmitted: onSubmitted,
              enabled: enabled,
              autofocus: autofocus,
              keyboardType: keyboardType,
              textInputAction: textInputAction,
              textAlign: textAlign,
              autocorrect: false,
              enableSuggestions: false,
              smartDashesType: SmartDashesType.disabled,
              smartQuotesType: SmartQuotesType.disabled,
              style: inputStyle,
              strutStyle: dense
                  ? StrutStyle.fromTextStyle(
                      inputStyle ?? const TextStyle(),
                      fontSize: _defaultFontSize,
                      forceStrutHeight: true,
                    )
                  : null,
              cursorColor: colors.accent,
              decoration: _decoration(context, inputStyle),
            ),
          ),
        ],
      ),
    );
  }

  InputDecoration _decoration(BuildContext context, TextStyle? inputStyle) {
    final colors = context.colors;
    final prefix = this.prefix;
    final suffix = this.suffix;
    final hasHiddenError = dense && errorText != null;

    return InputDecoration(
      filled: true,
      fillColor: WidgetStateColor.resolveWith(
        (states) => states.contains(WidgetState.focused)
            ? colors.surfaceFocused
            : fillColor ?? colors.background,
      ),
      hoverColor: Colors.transparent,
      isDense: true,
      constraints: const BoxConstraints(
        minHeight: SolvoSpacing.s48,
      ),
      contentPadding: EdgeInsets.symmetric(
        horizontal: dense ? SolvoSpacing.s4 : SolvoSpacing.s12,
        vertical: SolvoSpacing.s12,
      ),
      hintText: hintText,
      hintStyle: inputStyle?.copyWith(color: colors.textSecondary),
      errorText: dense ? null : errorText,
      errorMaxLines: 3,
      errorStyle: context.textTheme.bodySmall?.copyWith(
        color: colors.onErrorContainer,
        fontWeight: FontWeight.w700,
      ),
      prefixIcon: prefix == null
          ? null
          : _Affix(text: prefix, isPrefix: true, enabled: enabled),
      prefixIconConstraints: const BoxConstraints(),
      suffixIcon: suffix == null
          ? null
          : _Affix(text: suffix, isPrefix: false, enabled: enabled),
      suffixIconConstraints: const BoxConstraints(),
      enabledBorder: _border(hasHiddenError ? colors.error : colors.border),
      disabledBorder: _border(colors.surfaceMuted),
      focusedBorder: _border(hasHiddenError ? colors.error : colors.accent),
      errorBorder: _border(colors.error),
      focusedErrorBorder: _border(colors.error),
    );
  }

  OutlineInputBorder _border(Color color) => OutlineInputBorder(
    borderRadius: SolvoBorderRadius.r12,
    borderSide: BorderSide(color: color, width: SolvoSpacing.s2),
  );
}

/// The fixed text at the start or at the end of a [SolvoTextField].
class _Affix extends StatelessWidget {
  const new({
    required this.text,
    required this.isPrefix,
    required this.enabled,
  });

  final String text;
  final bool isPrefix;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return Padding(
      padding: EdgeInsetsDirectional.only(
        start: isPrefix ? SolvoSpacing.s16 : SolvoSpacing.s8,
        end: isPrefix ? SolvoSpacing.s8 : SolvoSpacing.s16,
      ),
      child: Text(
        text,
        style: context.textTheme.titleMedium?.copyWith(
          color: enabled ? colors.textPrimary : colors.textDisabled,
          fontSize: SolvoFontSizes.f18,
          fontWeight: FontWeight.w800,
        ),
      ),
    );
  }
}
