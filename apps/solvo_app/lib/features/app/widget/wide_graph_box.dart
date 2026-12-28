import 'dart:math' as math;

import 'package:flutter/widgets.dart';

/// {@template wide_graph_box}
/// Makes a graph that takes the whole width of a page half as tall as wide.
///
/// Both axes of a graph have the same scale, so in a wide and short one the
/// curve would be small, with empty space on its sides.
/// {@endtemplate}
class WideGraphBox extends StatelessWidget {
  /// {@macro wide_graph_box}
  const new({
    required this.child,
    super.key,
  });

  /// The graph.
  final Widget child;

  /// The height in narrow windows, where half of the width is too short.
  static const minHeight = 320.0;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) => SizedBox(
        height: math.max(constraints.maxWidth / 2, minHeight),
        child: child,
      ),
    );
  }
}
