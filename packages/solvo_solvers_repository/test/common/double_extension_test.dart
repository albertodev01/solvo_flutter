import 'package:solvo_solvers_repository/solvo_solvers_repository.dart';
import 'package:test/test.dart';

void main() {
  group('DoubleExtension', () {
    test('writes whole numbers without decimals', () {
      expect(0.0.format(), '0');
      expect((-0.0).format(), '0');
      expect(3.0.format(), '3');
      expect((-2.0).format(), '-2');
      expect(1234567.0.format(), '1234567');
    });

    test('hides rounding errors', () {
      expect(3.0000000000000004.format(), '3');
      expect(82943.99999999999.format(), '82944');
      expect((0.1 + 0.2).format(), '0.3');
    });

    test('rounds to six significant digits, or two decimals', () {
      expect((1 / 3).format(), '0.333333');
      expect(0.00123456789.format(), '0.00123457');
      expect(1234.5678.format(), '1234.57');
      expect(1234567.891.format(), '1234567.89');
    });

    test('rounds to the given digits', () {
      expect(1234.5678.format(digits: inputDigits), '1234.5678');
      expect(0.99999999.format(digits: inputDigits), '0.99999999');
    });

    test('uses powers of ten for very large and very small numbers', () {
      expect(1.5e-7.format(), '1.5×10⁻⁷');
      expect((-3.1250000000000003e43).format(), '-3.125×10⁴³');
      expect(1e15.format(), '1×10¹⁵');
    });

    test('has symbols for what is not a finite number', () {
      expect(double.nan.format(), '—');
      expect(double.infinity.format(), '∞');
      expect(double.negativeInfinity.format(), '-∞');
    });
  });
}
