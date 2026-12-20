import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import 'package:solvo_ui/extensions/build_context_theme.dart';

/// {@template solvo_loading_indicator}
/// A spinning ring that is used when an operation is in progress.
///
/// Unlike Material's indicator, the arc keeps a fixed length and only
/// rotates, which reads as calmer and more playful. When the platform asks
/// for reduced motion, the ring stops spinning but stays visible.
///
/// ```dart
/// const SolvoLoadingIndicator(
///   size: 18,
/// ),
/// ```
/// {@endtemplate}
class SolvoLoadingIndicator extends StatefulWidget {
  /// {@macro solvo_loading_indicator}
  const new({
    this.size = 40,
    this.color,
    this.semanticsLabel,
    super.key,
  });

  /// The diameter of the ring, in logical pixels.
  ///
  /// The stroke scales with it, so the ring keeps its proportions.
  final double size;

  /// The color of the spinning arc.
  ///
  /// Defaults to `context.colors.accent`.
  final Color? color;

  /// What screen readers announce, such as "Loading level".
  ///
  /// Leave it null when a nearby text already says what is loading.
  final String? semanticsLabel;

  @override
  State<SolvoLoadingIndicator> createState() => _SolvoLoadingIndicatorState();
}

class _SolvoLoadingIndicatorState extends State<SolvoLoadingIndicator>
    with SingleTickerProviderStateMixin {
  late final _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 900),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();

    if (MediaQuery.disableAnimationsOf(context)) {
      _controller.stop();
    } else if (!_controller.isAnimating) {
      _controller.repeat();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: widget.semanticsLabel,
      child: SizedBox.square(
        dimension: widget.size,
        child: RotationTransition(
          turns: _controller,
          child: CustomPaint(
            painter: RingPainter(
              trackColor: context.colors.surfaceMuted,
              arcColor: widget.color ?? context.colors.accent,
              strokeWidth: widget.size / 8,
            ),
          ),
        ),
      ),
    );
  }
}

/// {@template ring_painter}
/// Used by [SolvoLoadingIndicator] for painting a full track with a quarter arc
/// on top.
/// {@endtemplate}
class RingPainter extends CustomPainter {
  /// {@macro ring_painter}
  const new({
    required this.trackColor,
    required this.arcColor,
    required this.strokeWidth,
  });

  /// Track color.
  final Color trackColor;

  /// Arc color.
  final Color arcColor;

  /// Stroke width.
  final double strokeWidth;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = (Offset.zero & size).deflate(strokeWidth / 2);
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..color = trackColor;

    canvas.drawCircle(rect.center, rect.width / 2, paint);

    paint
      ..color = arcColor
      ..strokeCap = StrokeCap.round;

    canvas.drawArc(rect, -math.pi / 2, math.pi / 2, false, paint);
  }

  @override
  bool shouldRepaint(RingPainter oldDelegate) {
    return trackColor != oldDelegate.trackColor ||
        arcColor != oldDelegate.arcColor ||
        strokeWidth != oldDelegate.strokeWidth;
  }
}
