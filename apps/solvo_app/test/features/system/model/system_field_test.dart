import 'package:flutter_test/flutter_test.dart';
import 'package:solvo_app/features/system/system.dart';

void main() {
  group('SystemField', () {
    test('has the settings in the order of the page', () {
      expect(SystemField.values, [
        SystemField.relaxation,
        SystemField.tolerance,
        SystemField.maxSteps,
      ]);
    });
  });
}
