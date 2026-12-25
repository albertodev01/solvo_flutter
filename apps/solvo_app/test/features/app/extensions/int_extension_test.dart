import 'package:flutter_test/flutter_test.dart';
import 'package:solvo_app/features/app/app.dart';

void main() {
  group('IntExtension', () {
    test('toSuperscript translates the sign and the digits', () {
      expect((-1234567890).toSuperscript(), '⁻¹²³⁴⁵⁶⁷⁸⁹⁰');
    });

    test('toSubscript translates the sign and the digits', () {
      expect((-1234567890).toSubscript(), '₋₁₂₃₄₅₆₇₈₉₀');
    });
  });
}
