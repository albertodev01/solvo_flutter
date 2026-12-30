import 'package:material_ui/material_ui.dart';
import 'package:solvo_ui/src/extensions/build_context_theme.dart';
import 'package:solvo_ui/src/tokens/solvo_spacing.dart';

/// {@template solvo_matrix_frame}
/// The square brackets around the values of a matrix.
///
/// They are as tall as [child], which lays out the rows and the columns.
///
/// ```dart
/// const SolvoMatrixFrame(
///   child: Text('1  0\n0  1'),
/// )
/// ```
/// {@endtemplate}
class SolvoMatrixFrame extends StatelessWidget {
  /// {@macro solvo_matrix_frame}
  const new({
    required this.child,
    super.key,
  });

  /// The values of the matrix.
  final Widget child;

  /// The space between the brackets and [child].
  static const padding = EdgeInsets.symmetric(
    horizontal: SolvoSpacing.s12,
    vertical: SolvoSpacing.s8,
  );

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      painter: BracketsPainter(color: context.colors.textHeading),
      child: Padding(padding: padding, child: child),
    );
  }
}

/// {@template brackets_painter}
/// Paints the brackets of a [SolvoMatrixFrame], with right angles.
/// {@endtemplate}
class BracketsPainter extends CustomPainter {
  /// {@macro brackets_painter}
  const new({required this.color});

  /// The color of the lines.
  final Color color;

  static const _strokeWidth = 3.0;

  /// How long the horizontal lines are.
  static const _armLength = 8.0;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = _strokeWidth
      ..strokeJoin = StrokeJoin.miter;
    final Rect(:left, :top, :right, :bottom) = (Offset.zero & size).deflate(
      _strokeWidth / 2,
    );

    canvas
      ..drawPath(
        Path()
          ..moveTo(_armLength, top)
          ..lineTo(left, top)
          ..lineTo(left, bottom)
          ..lineTo(_armLength, bottom),
        paint,
      )
      ..drawPath(
        Path()
          ..moveTo(size.width - _armLength, top)
          ..lineTo(right, top)
          ..lineTo(right, bottom)
          ..lineTo(size.width - _armLength, bottom),
        paint,
      );
  }

  @override
  bool shouldRepaint(BracketsPainter oldDelegate) {
    return color != oldDelegate.color;
  }
}
