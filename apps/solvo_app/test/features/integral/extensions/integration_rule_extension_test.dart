import 'package:flutter_test/flutter_test.dart';
import 'package:solvo_app/features/integral/integral.dart';
import 'package:solvo_app/l10n/generated/app_localizations_en.dart';
import 'package:solvo_solvers_repository/solvo_solvers_repository.dart';

void main() {
  group('IntegrationRule', () {
    test('has a localized name for each rule', () {
      final l10n = AppLocalizationsEn();

      expect(
        IntegrationRule.values.map((rule) => rule.label(l10n)),
        ['Simpson', 'Midpoint', 'Trapezoid', 'Adaptive'],
      );
    });
  });
}
