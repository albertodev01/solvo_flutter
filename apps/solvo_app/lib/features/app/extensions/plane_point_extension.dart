import 'dart:ui' show Offset;

import 'package:solvo_solvers_repository/solvo_solvers_repository.dart';

/// Extension method on [PlanePoint].
extension PlanePointExtension on PlanePoint {
  /// Converts this point to what the graphs need.
  Offset toOffset() => Offset(x, y);
}
