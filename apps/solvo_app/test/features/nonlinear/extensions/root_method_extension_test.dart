import 'package:flutter_test/flutter_test.dart';
import 'package:solvo_app/features/nonlinear/nonlinear.dart';
import 'package:solvo_app/l10n/generated/app_localizations_en.dart';
import 'package:solvo_solvers_repository/solvo_solvers_repository.dart';

void main() {
  final l10n = AppLocalizationsEn();

  group('RootMethodExtension', () {
    test('has a different name for each method', () {
      expect(RootMethod.values.map((method) => method.label(l10n)), [
        'Newton',
        'Secant',
        'Steffensen',
        'Bisection',
        'Brent',
        'Regula falsi',
        'Chords',
        'Ridders',
      ]);
    });

    test('describes what each kind of method needs', () {
      expect(RootMethod.newton.hint(l10n), l10n.nonlinearPointHint);
      expect(RootMethod.secant.hint(l10n), l10n.nonlinearTwoPointsHint);
      expect(RootMethod.brent.hint(l10n), l10n.nonlinearIntervalHint);
    });

    test('names the starting points', () {
      expect(RootMethod.newton.startLabels(l10n), ['Start x₀']);
      expect(RootMethod.secant.startLabels(l10n), ['Start x₀', 'Start x₁']);
      expect(
        RootMethod.chords.startLabels(l10n),
        ['Lower bound a', 'Upper bound b'],
      );
    });
  });
}
