import 'package:solvo_solvers_repository/solvo_solvers_repository.dart';
import 'package:test/test.dart';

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
