import 'package:material_ui/material_ui.dart';
import 'package:solvo_ui/src/extensions/build_context_theme.dart';
import 'package:solvo_ui/src/tokens/solvo_durations.dart';
import 'package:solvo_ui/src/tokens/solvo_palette.dart';
import 'package:solvo_ui/src/tokens/solvo_radius.dart';
import 'package:solvo_ui/src/tokens/solvo_spacing.dart';

/// {@template solvo_toggle}
/// An on/off switch for settings such as the dark theme.
///
/// The toggle doesn't keep its own state: it shows [value] and reports taps
/// through [onChanged], so the parent widget's state stay the single source of
/// truth. It is disabled when [onChanged] is null.
///
/// Set [offIcon] and [onIcon] when the two sides are alternatives, such as
/// the light and the dark theme, rather than off and on. The knob slides
/// under the icon of the current one.
///
/// ```dart
/// SolvoToggle(
///   value: settings.isDark,
///   onChanged: (value) => settings.isDark = value,
///   semanticsLabel: 'Dark theme',
/// )
/// ```
/// {@endtemplate}
class SolvoToggle extends StatefulWidget {
  /// {@macro solvo_toggle}
  const new({
    required this.value,
    required this.onChanged,
    this.offIcon,
    this.onIcon,
    this.semanticsLabel,
    super.key,
  });

  /// Whether the toggle is on.
  final bool value;

  /// Called with the new value when the user flips the toggle.
  ///
  /// When `null`, this component is in the disabled state.
  final ValueChanged<bool>? onChanged;

  /// The icon on the left side, where the knob is when [value] is false.
  final IconData? offIcon;

  /// The icon on the right side, where the knob is when [value] is true.
  final IconData? onIcon;

  /// What screen readers announce, such as "Dark theme".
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

  /// The knob is white in every theme, so what is on it is always dark.
  static const Color _onThumb = SolvoPalette.stone800;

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
              child: Stack(
                children: [
                  AnimatedAlign(
                    duration: duration,
                    curve: SolvoCurves.bounce,
                    alignment: widget.value
                        ? Alignment.centerRight
                        : Alignment.centerLeft,
                    child: const _ToggleThumb(),
                  ),
                  if (widget.offIcon case final icon?)
                    _ToggleIcon(
                      icon: icon,
                      alignment: Alignment.centerLeft,
                      color: widget.value ? colors.onAccent : _onThumb,
                      duration: duration,
                    ),
                  if (widget.onIcon case final icon?)
                    _ToggleIcon(
                      icon: icon,
                      alignment: Alignment.centerRight,
                      color: widget.value ? _onThumb : colors.textPrimary,
                      duration: duration,
                    ),
                ],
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

  static const size = 22.0;

  @override
  Widget build(BuildContext context) {
    return SizedBox.square(
      dimension: size,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: SolvoPalette.white,
          shape: BoxShape.circle,
          boxShadow: [
            BoxShadow(
              color: context.colors.shadow.withValues(alpha: 0.3),
              offset: const Offset(0, 1),
              blurRadius: SolvoSpacing.s2,
            ),
          ],
        ),
      ),
    );
  }
}

/// An icon centered where the knob stops, on one [alignment] of the track.
class _ToggleIcon extends StatelessWidget {
  const new({
    required this.icon,
    required this.alignment,
    required this.color,
    required this.duration,
  });

  final IconData icon;
  final Alignment alignment;
  final Color color;
  final Duration duration;

  static const _size = 14.0;

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: alignment,
      child: SizedBox.square(
        dimension: _ToggleThumb.size,
        child: TweenAnimationBuilder<Color?>(
          duration: duration,
          tween: ColorTween(end: color),
          builder: (_, color, _) => Icon(icon, size: _size, color: color),
        ),
      ),
    );
  }
}
