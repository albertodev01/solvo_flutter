import 'package:flutter_test/flutter_test.dart';
import 'package:solvo_app/features/system/system.dart';
import 'package:solvo_app/l10n/generated/app_localizations_en.dart';
import 'package:solvo_solvers_repository/solvo_solvers_repository.dart';

void main() {
  final l10n = AppLocalizationsEn();

  SystemFailure build([
    SystemFailureReason reason = SystemFailureReason.notConverged,
  ]) {
    return SystemFailure(
      method: SystemMethod.jacobi,
      reason: reason,
      stepCount: 50,
    );
  }

  group('SystemFailureExtension', () {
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
        build(SystemFailureReason.zeroOnDiagonal).title(l10n),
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
