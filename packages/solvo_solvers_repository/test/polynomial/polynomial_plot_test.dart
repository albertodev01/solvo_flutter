// Built without const so equality is tested rather than canonicalized.
// ignore_for_file: prefer_const_constructors
// ignore_for_file: prefer_const_literals_to_create_immutables

import 'package:solvo_solvers_repository/solvo_solvers_repository.dart';
import 'package:test/test.dart';

void main() {
  PolynomialPlot build() => PolynomialPlot(
    coefficients: [1, -2, -5, 6],
    roots: [],
    bounds: PlaneBounds(left: 0, right: 2, bottom: 1, top: 3),
  );

  group('PolynomialPlot', () {
    test('supports value equality', () {
      expect(build(), build());
      expect(build().props, [
        [1.0, -2.0, -5.0, 6.0],
        <PolynomialRoot>[],
        PlaneBounds(left: 0, right: 2, bottom: 1, top: 3),
      ]);
    });

    test('evaluates the polynomial', () {
      expect(build().evaluate(0), 6);
      expect(build().evaluate(2), -4);
      expect(build().evaluate(3), 0);
    });
  });
}
