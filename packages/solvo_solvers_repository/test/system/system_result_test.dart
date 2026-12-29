import 'package:solvo_solvers_repository/solvo_solvers_repository.dart';
import 'package:test/test.dart';

import '../utils/systems.dart';

void main() {
  group('SystemSolution', () {
    test('supports value equality', () {
      expect(solveSystem(), equals(solveSystem()));
      expect(
        solveSystem(),
        isNot(equals(solveSystem(method: SystemMethod.lu))),
      );
    });

    test('props are correct', () {
      final solution = solveSystem();

      expect(solution.props, [
        SystemMethod.gauss,
        solution.system,
        solution.values,
        solution.determinant,
        solution.residual,
        solution.work,
        solution.plot,
      ]);
    });

    test('has the unknowns with ten digits, and fewer in the summary', () {
      final solution = solveSystem(
        rows: [
          ['3', '0', '1'],
          ['0', '1', '2-i'],
        ],
      );

      expect(solution.texts, ['x₁ = 0.3333333333', 'x₂ = 2 - i']);
      expect(solution.summary, 'x = (0.333333, 2-i)');
      expect(solution.rank, 2);
    });

    test('has values that are not rounded, and their texts', () {
      final solution = solveSystem(
        rows: [
          ['1/3', '0', '1'],
          ['0', '2', '2'],
        ],
        method: SystemMethod.jacobi,
        settings: const IterationSettings(starts: [0, 0], tolerance: 1e-3),
      );

      expect(solution.determinant.real, closeTo(2 / 3, 1e-15));
      expect(solution.determinantText, '0.666667');
      expect(solution.residual, 0);
      expect(solution.residualText, '0');
    });

    test('rounds the residual to three digits', () {
      final solution = solveSystem(
        method: SystemMethod.jacobi,
        settings: const IterationSettings(starts: [0, 0], tolerance: 1e-3),
      );

      expect(solution.residual, inExclusiveRange(0, 0.01));
      expect(solution.residualText, solution.residual.format(digits: 3));
    });
  });

  group('SystemFailure', () {
    SystemFailure build([
      SystemFailureReason reason = SystemFailureReason.notConverged,
    ]) {
      return SystemFailure(
        method: SystemMethod.jacobi,
        reason: reason,
        stepCount: 50,
      );
    }

    test('supports value equality', () {
      expect(build(), equals(build()));
    });

    test('props are correct', () {
      expect(build().props, [
        SystemMethod.jacobi,
        SystemFailureReason.notConverged,
        50,
      ]);
    });
  });
}
