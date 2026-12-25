import 'package:flutter_test/flutter_test.dart';
import 'package:solvo_app/features/integral/integral.dart';

void main() {
  group('IntegralField', () {
    test('has the function and its bounds, in the order of the form', () {
      expect(IntegralField.values, [
        IntegralField.function,
        IntegralField.lowerBound,
        IntegralField.upperBound,
      ]);
    });
  });
}
