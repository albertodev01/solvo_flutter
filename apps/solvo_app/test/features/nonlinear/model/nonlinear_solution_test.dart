import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:solvo_app/features/nonlinear/nonlinear.dart';

import '../../../utils/nonlinear.dart';

void main() {
  final equation = createEquation();

  NonlinearSolution build({
    double? root = 0.7390851332151607,
    RootFailure? failure,
    double convergence = 2.0004,
    double efficiency = 1.1893,
    List<Offset> startPoints = const [Offset(2, -2.4)],
  }) {
    return NonlinearSolution(
      equation: equation,
      startPoints: startPoints,
      guesses: const [(index: 0, x: 2, y: -2.4)],
      steps: 4,
      root: root,
      failure: failure,
      convergence: convergence,
      efficiency: efficiency,
    );
  }

  group('NonlinearSolution', () {
    test('formats the results', () {
      final solution = build();

      expect(solution.rootText, '0.7390851332');
      expect(solution.shortRootText, '0.739085');
      expect(solution.convergenceText, '2');
      expect(solution.efficiencyText, '1.19');
    });

    test('formats the guesses', () {
      const guess = (index: 2, x: 0.73908972421, y: -7.6834e-6);

      expect(NonlinearSolution.formatX(guess), '0.7390897242');
      expect(NonlinearSolution.formatY(guess), '-7.68×10⁻⁶');
    });

    test('shows a dash in place of what is missing', () {
      final solution = build(
        root: null,
        failure: RootFailure.outOfSteps,
        convergence: double.nan,
        efficiency: double.infinity,
      );

      expect(solution.rootText, '—');
      expect(solution.shortRootText, '—');
      expect(solution.convergenceText, '—');
      expect(solution.efficiencyText, '—');
    });

    test('must have either a root or a failure', () {
      expect(() => build(root: null), throwsAssertionError);
      expect(
        () => build(failure: RootFailure.stopped),
        throwsAssertionError,
      );
    });

    test('has bounds with the root, the start and the x axis', () {
      expect(build(root: 0.5).bounds, const Rect.fromLTRB(0.5, -2.4, 2, 0));
    });

    test('has bounds around the start when there is no root', () {
      final solution = build(root: null, failure: RootFailure.stopped);

      expect(solution.bounds, const Rect.fromLTRB(2, -2.4, 2, 0));
    });

    test('ignores in the bounds what is undefined or too far', () {
      expect(
        build(root: 1000, startPoints: const [Offset(2, double.nan)]).bounds,
        const Rect.fromLTRB(950, 0, 1000, 0),
      );
    });

    test('supports value equality', () {
      expect(build(), build());
      expect(build(), isNot(build(root: 1)));
      expect(build().props, [
        equation,
        const [Offset(2, -2.4)],
        const [(index: 0, x: 2.0, y: -2.4)],
        4,
        0.7390851332151607,
        null,
        2.0004,
        1.1893,
      ]);
    });
  });
}
