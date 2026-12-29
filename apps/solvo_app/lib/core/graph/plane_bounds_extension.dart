import 'dart:ui' show Rect;

import 'package:solvo_solvers_repository/solvo_solvers_repository.dart';

/// Extension method on [PlaneBounds].
extension PlaneBoundsExtension on PlaneBounds {
  /// Converts these bounds to what the graphs need, where the `top` is the
  /// smallest y value.
  Rect toRect() => Rect.fromLTRB(left, bottom, right, top);
}
