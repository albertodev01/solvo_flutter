import 'package:material_ui/material_ui.dart';
import 'package:solvo_ui/extensions/build_context_theme.dart';
import 'package:solvo_ui/tokens/solvo_durations.dart';
import 'package:solvo_ui/tokens/solvo_palette.dart';
import 'package:solvo_ui/tokens/solvo_radius.dart';
import 'package:solvo_ui/tokens/solvo_spacing.dart';

/// {@template solvo_toggle}
/// An on/off switch for settings such as sound or vibration.
///
/// The toggle doesn't keep its own state: it shows [value] and reports taps
/// through [onChanged], so the parent widget's state stay the single source of
/// truth. It is disabled when [onChanged] is null.
///
/// ```dart
/// SolvoToggle(
///   value: settings.sound,
///   onChanged: (value) => settings.sound = value,
///   semanticsLabel: 'Sound effects',
/// )
/// ```
/// {@endtemplate}
class SolvoToggle extends StatefulWidget {
  /// {@macro solvo_toggle}
  const new({
    required this.value,
    required this.onChanged,
    this.semanticsLabel,
    super.key,
  });

  /// Whether the toggle is on.
  final bool value;

  /// Called with the new value when the player flips the toggle.
  ///
  /// When `null`, this component is in the disabled state.
  final ValueChanged<bool>? onChanged;

  /// What screen readers announce, such as "Sound effects".
  ///
  /// Leave it null when the toggle is merged with a visible label, for
  /// example inside a `MergeSemantics` row.
  final String? semanticsLabel;

  @override
  State<SolvoToggle> createState() => _SolvoToggleState();
}

class _SolvoToggleState extends State<SolvoToggle> {
  static const _trackWidth = 52.0;
  static const _trackHeight = 30.0;
  static const _disabledOpacity = 0.5;

  var _showFocus = false;

  bool get enabled => widget.onChanged != null;

  void toggle() => widget.onChanged?.call(!widget.value);

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final duration = MediaQuery.disableAnimationsOf(context)
        ? Duration.zero
        : SolvoDurations.medium;

    return Semantics(
      container: true,
      toggled: widget.value,
      enabled: enabled,
      label: widget.semanticsLabel,
      onTap: enabled ? toggle : null,
      child: FocusableActionDetector(
        enabled: enabled,
        mouseCursor: enabled
            ? SystemMouseCursors.click
            : SystemMouseCursors.basic,
        onShowFocusHighlight: (show) => setState(() => _showFocus = show),
        actions: {
          ActivateIntent: CallbackAction<ActivateIntent>(
            onInvoke: (_) {
              toggle();
              return null;
            },
          ),
        },
        child: GestureDetector(
          onTap: enabled ? toggle : null,
          child: AnimatedOpacity(
            duration: duration,
            opacity: enabled ? 1 : _disabledOpacity,
            child: AnimatedContainer(
              duration: duration,
              curve: SolvoCurves.standard,
              width: _trackWidth,
              height: _trackHeight,
              padding: const EdgeInsets.all(SolvoSpacing.s4),
              decoration: BoxDecoration(
                color: widget.value ? colors.accent : colors.border,
                borderRadius: SolvoBorderRadius.rFull,
                boxShadow: [
                  if (_showFocus)
                    BoxShadow(
                      color: colors.accentMuted,
                      spreadRadius: SolvoSpacing.s4,
                    ),
                ],
              ),
              child: AnimatedAlign(
                duration: duration,
                curve: SolvoCurves.bounce,
                alignment: widget.value
                    ? Alignment.centerRight
                    : Alignment.centerLeft,
                child: const _ToggleThumb(),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _ToggleThumb extends StatelessWidget {
  const new();

  static const _size = 22.0;

  @override
  Widget build(BuildContext context) {
    return SizedBox.square(
      dimension: _size,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: SolvoPalette.white,
          shape: BoxShape.circle,
          boxShadow: [
            BoxShadow(
              color: context.colors.textPrimary.withValues(alpha: 0.3),
              offset: const Offset(0, 1),
              blurRadius: SolvoSpacing.s2,
            ),
          ],
        ),
      ),
    );
  }
}
