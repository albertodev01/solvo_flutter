import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:solvo_app/features/app/app.dart';
import 'package:solvo_solvers_repository/solvo_solvers_repository.dart';

void main() {
  group('PlaneBoundsExtension', () {
    test('has the smallest y value at the top', () {
      const bounds = PlaneBounds(left: 1, right: 2, bottom: -3, top: 4);

      expect(bounds.toRect(), const Rect.fromLTRB(1, -3, 2, 4));
    });
  });
}
