import 'package:flutter_test/flutter_test.dart';
import 'package:solvo_app/features/system/system.dart';
import 'package:solvo_app/l10n/generated/app_localizations_en.dart';

import '../../../utils/systems.dart';

void main() {
  final l10n = AppLocalizationsEn();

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
      expect(solution.rank, '2');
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

    test('has a different explanation for each reason', () {
      final messages = SystemFailureReason.values.map(
        (reason) => build(reason).message(l10n),
      );

      expect(messages.toSet(), hasLength(SystemFailureReason.values.length));
    });

    test('names the method, unless it is a problem of the system', () {
      expect(build().title(l10n), 'Jacobi does not converge');
      expect(
        build().message(l10n),
        'The values still change after 50 steps. Try a direct method.',
      );
      expect(
        build(SystemFailureReason.notReal).title(l10n),
        'Jacobi unavailable',
      );
      expect(
        build(SystemFailureReason.noSolution).title(l10n),
        l10n.systemNoSolutionTitle,
      );
      expect(
        build(SystemFailureReason.manySolutions).title(l10n),
        l10n.systemManySolutionsTitle,
      );
    });
  });
}
