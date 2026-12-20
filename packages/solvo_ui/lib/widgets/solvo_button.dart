import 'package:material_ui/material_ui.dart';
import 'package:solvo_ui/extensions/build_context_theme.dart';
import 'package:solvo_ui/theme/solvo_colors.dart';
import 'package:solvo_ui/tokens/solvo_durations.dart';
import 'package:solvo_ui/tokens/solvo_radius.dart';
import 'package:solvo_ui/tokens/solvo_spacing.dart';

/// {@template solvo_button_variant}
/// The visual styles of a [SolvoButton], from loudest to quietest.
/// {@endtemplate}
enum SolvoButtonVariant {
  /// The action that should draw the eye.
  accent,

  /// The main action on a screen.
  primary,

  /// A quieter action on a muted fill.
  secondary,

  /// The quietest action: an outline with no fill.
  outline,
}

/// {@template solvo_button}
/// A button with a label, an optional icon and a press animation.
///
/// The button is disabled when [onPressed] is null: it then switches to the
/// disabled colors whatever its [variant], so a locked action always looks
/// the same across games.
///
/// ```dart
/// SolvoButton(
///   label: 'Play again',
///   variant: SolvoButtonVariant.accent,
///   onPressed: restart,
/// )
/// ```
/// {@endtemplate}
class SolvoButton extends StatefulWidget {
  /// {@macro solvo_button}
  const new({
    required this.label,
    required this.onPressed,
    this.variant = SolvoButtonVariant.primary,
    this.icon,
    super.key,
  });

  /// The text shown on the button.
  final String label;

  /// Called when the button is tapped; `null` disables the button.
  final VoidCallback? onPressed;

  /// {@macro solvo_button_variant}
  final SolvoButtonVariant variant;

  /// An optional icon shown before [label].
  final IconData? icon;

  @override
  State<SolvoButton> createState() => _SolvoButtonState();
}

class _SolvoButtonState extends State<SolvoButton> {
  /// How far the button shrinks while held down, for a tactile feel.
  static const _pressedScale = 0.97;

  final _states = WidgetStatesController();
  var _pressed = false;

  @override
  void initState() {
    super.initState();
    _states.addListener(_onStatesChanged);
  }

  @override
  void dispose() {
    _states
      ..removeListener(_onStatesChanged)
      ..dispose();
    super.dispose();
  }

  void _onStatesChanged() {
    final pressed = _states.value.contains(WidgetState.pressed);

    if (pressed != _pressed) {
      setState(() => _pressed = pressed);
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final look = _ButtonLook.resolve(
      colors,
      widget.variant,
      enabled: widget.onPressed != null,
    );
    final boxShadow = look.raised
        ? [
            BoxShadow(
              color: colors.textPrimary.withValues(alpha: 0.18),
              offset: const Offset(0, SolvoSpacing.s2),
            ),
          ]
        : null;

    return AnimatedScale(
      scale: _pressed ? _pressedScale : 1,
      duration: MediaQuery.disableAnimationsOf(context)
          ? Duration.zero
          : SolvoDurations.fast,
      curve: SolvoCurves.standard,
      child: DecoratedBox(
        decoration: BoxDecoration(
          borderRadius: SolvoBorderRadius.r12,
          boxShadow: boxShadow,
        ),
        child: FilledButton.icon(
          onPressed: widget.onPressed,
          statesController: _states,
          style: look.toButtonStyle(),
          icon: widget.icon == null ? null : Icon(widget.icon),
          label: Text(widget.label),
        ),
      ),
    );
  }
}

@immutable
final class _ButtonLook {
  const new({
    required this.background,
    required this.foreground,
    this.side = BorderSide.none,
    this.raised = false,
  });

  factory resolve(
    SolvoColors colors,
    SolvoButtonVariant variant, {
    required bool enabled,
  }) {
    if (!enabled) {
      return _ButtonLook(
        background: colors.disabled,
        foreground: colors.onDisabled,
      );
    }

    return switch (variant) {
      SolvoButtonVariant.accent => _ButtonLook(
        background: colors.accent,
        foreground: colors.onAccent,
        raised: true,
      ),
      SolvoButtonVariant.primary => _ButtonLook(
        background: colors.primary,
        foreground: colors.onPrimary,
        raised: true,
      ),
      SolvoButtonVariant.secondary => _ButtonLook(
        background: colors.surfaceMuted,
        foreground: colors.textPrimary,
      ),
      SolvoButtonVariant.outline => _ButtonLook(
        background: Colors.transparent,
        foreground: colors.textPrimary,
        side: BorderSide(color: colors.border, width: 2),
      ),
    };
  }

  final Color background;
  final Color foreground;
  final BorderSide side;
  final bool raised;

  ButtonStyle toButtonStyle() => FilledButton.styleFrom(
    backgroundColor: background,
    foregroundColor: foreground,
    disabledBackgroundColor: background,
    disabledForegroundColor: foreground,
    side: side,
    elevation: 0,
    shape: const RoundedRectangleBorder(
      borderRadius: SolvoBorderRadius.r12,
    ),
  );
}
