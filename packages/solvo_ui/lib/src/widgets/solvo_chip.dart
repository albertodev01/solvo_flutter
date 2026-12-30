import 'package:material_ui/material_ui.dart';
import 'package:solvo_ui/src/extensions/build_context_theme.dart';
import 'package:solvo_ui/src/tokens/solvo_radius.dart';
import 'package:solvo_ui/src/tokens/solvo_spacing.dart';

/// {@template solvo_chip}
/// A small pill for picking one of many options or for a quick action.
///
/// The chip doesn't keep its own state: it shows [selected] and reports taps
/// through [onPressed]. When [onPressed] is null the chip is disabled and
/// gets a dashed outline, so an unavailable option stays visible.
///
/// ```dart
/// SolvoChip(
///   label: 'Newton',
///   selected: state.method == Method.newton,
///   onPressed: () => bloc.add(const MethodChanged(Method.newton)),
/// )
/// ```
/// {@endtemplate}
class SolvoChip extends StatelessWidget {
  /// {@macro solvo_chip}
  const new({
    required this.label,
    required this.onPressed,
    this.selected,
    super.key,
  });

  /// The text shown on the chip.
  final String label;

  /// Called when the chip is tapped; `null` disables the chip.
  final VoidCallback? onPressed;

  /// Whether the chip is the picked option, or null when it isn't an option
  /// but an action, such as "Transpose".
  final bool? selected;

  static const _minHeight = 36.0;

  /// Softens the focus color of a selected chip.
  static const _selectedFocusOpacity = 0.4;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final enabled = onPressed != null;
    final highlighted = enabled && (selected ?? false);
    final (background, foreground) = switch ((enabled, highlighted)) {
      (false, _) => (Colors.transparent, colors.textPrimary),
      (_, true) => (colors.inverseSurface, colors.onInverseSurface),
      (_, false) => (colors.surfaceMuted, colors.textHeading),
    };

    return Semantics(
      container: true,
      button: true,
      enabled: enabled,
      selected: selected,
      child: CustomPaint(
        foregroundPainter: enabled
            ? null
            : DashedPillPainter(color: colors.border),
        child: Material(
          color: background,
          borderRadius: SolvoBorderRadius.rFull,
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: onPressed,
            focusColor: highlighted
                ? colors.accentMuted.withValues(alpha: _selectedFocusOpacity)
                : colors.accentMuted,
            child: Container(
              constraints: const BoxConstraints(minHeight: _minHeight),
              padding: const EdgeInsets.symmetric(
                horizontal: SolvoSpacing.s12,
                vertical: SolvoSpacing.s8,
              ),
              child: Center(
                widthFactor: 1,
                heightFactor: 1,
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: context.textTheme.titleSmall?.copyWith(
                    color: foreground,
                    fontWeight: highlighted ? FontWeight.w800 : FontWeight.w700,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// {@template dashed_pill_painter}
/// Paints the dashed outline of a disabled [SolvoChip].
/// {@endtemplate}
class DashedPillPainter extends CustomPainter {
  /// {@macro dashed_pill_painter}
  const new({required this.color});

  /// The color of the dashes.
  final Color color;

  static const _strokeWidth = 2.0;
  static const _dash = 5.0;
  static const _gap = 4.0;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = _strokeWidth;
    final outline = Path()
      ..addRRect(
        RRect.fromRectAndRadius(
          (Offset.zero & size).deflate(_strokeWidth / 2),
          Radius.circular(size.shortestSide / 2),
        ),
      );

    for (final metric in outline.computeMetrics()) {
      for (var start = 0.0; start < metric.length; start += _dash + _gap) {
        canvas.drawPath(metric.extractPath(start, start + _dash), paint);
      }
    }
  }

  @override
  bool shouldRepaint(DashedPillPainter oldDelegate) {
    return color != oldDelegate.color;
  }
}
