import 'package:flutter_test/flutter_test.dart';
import 'package:solvo_app/features/app/app.dart';
import 'package:solvo_app/l10n/generated/app_localizations_en.dart';

void main() {
  final l10n = AppLocalizationsEn();

  group('DestinationGroup', () {
    test('has a localized name', () {
      expect(
        DestinationGroup.values.map((group) => group.label(l10n)),
        ['Overview', 'Solve', 'Explore'],
      );
    });
  });

  group('AppDestination', () {
    test('every destination has its own path and icon', () {
      const values = AppDestination.values;

      expect(values.map((value) => value.path).toSet(), hasLength(7));
      expect(values.map((value) => value.icon).toSet(), hasLength(7));
    });

    test('inGroup returns the destinations of a group in order', () {
      expect(AppDestination.inGroup(DestinationGroup.solve), [
        AppDestination.polynomial,
        AppDestination.nonlinear,
        AppDestination.system,
      ]);
    });

    test('has localized names and titles', () {
      const values = AppDestination.values;

      expect(values.map((value) => value.label(l10n)), [
        'Home',
        'Polynomials',
        'Nonlinear',
        'Linear systems',
        'Function plot',
        'Matrices',
        'Integrals',
      ]);
      expect(values.map((value) => value.shortLabel(l10n)), [
        'Home',
        'Poly',
        'Roots',
        'Systems',
        'Plot',
        'Matrix',
        'Integral',
      ]);
      expect(values.map((value) => value.title(l10n)), [
        'What would you like to explore?',
        'Polynomial equations',
        'Nonlinear equations',
        'Systems of equations',
        'Function plot',
        'Matrix analysis',
        'Definite integrals',
      ]);
    });
  });
}
