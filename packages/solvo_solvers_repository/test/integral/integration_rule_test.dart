import 'package:solvo_solvers_repository/solvo_solvers_repository.dart';
import 'package:test/test.dart';

void main() {
  group('IntegrationRule', () {
    test('keeps the names that are in the saved calculations', () {
      expect(IntegrationRule.values.map((rule) => rule.name), [
        'simpson',
        'midpoint',
        'trapezoid',
        'adaptive',
      ]);
    });
  });
}
