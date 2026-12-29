// Built without const so equality is tested rather than canonicalized.
// ignore_for_file: prefer_const_constructors

import 'package:solvo_solvers_repository/solvo_solvers_repository.dart';
import 'package:test/test.dart';

void main() {
  PlaneBounds build() => PlaneBounds(left: 1, right: 2, bottom: -3, top: 4);

  group('PlaneBounds', () {
    test('supports value equality', () {
      expect(build(), equals(build()));
    });

    test('props are correct', () {
      expect(build().props, [1, 2, -3, 4]);
    });

    test('is finite only when all the sides are', () {
      PlaneBounds withSides(List<double> sides) {
        final [left, right, bottom, top] = sides;
        return PlaneBounds(left: left, right: right, bottom: bottom, top: top);
      }

      expect(build().isFinite, isTrue);
      for (var side = 0; side < 4; side++) {
        for (final value in [double.infinity, double.nan]) {
          final sides = [0.0, 1.0, 0.0, 1.0]..[side] = value;
          expect(withSides(sides).isFinite, isFalse, reason: '$sides');
        }
      }
    });
  });
}
