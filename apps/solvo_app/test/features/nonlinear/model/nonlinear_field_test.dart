import 'package:flutter_test/flutter_test.dart';
import 'package:solvo_app/features/nonlinear/nonlinear.dart';

void main() {
  group('NonlinearField', () {
    test('has the fields in the order of the form', () {
      expect(NonlinearField.values, [
        NonlinearField.function,
        NonlinearField.firstStart,
        NonlinearField.secondStart,
        NonlinearField.tolerance,
        NonlinearField.maxSteps,
      ]);
    });
  });
}
