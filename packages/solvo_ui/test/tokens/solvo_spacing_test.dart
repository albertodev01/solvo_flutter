import 'package:flutter_test/flutter_test.dart';
import 'package:solvo_ui/src/tokens/solvo_spacing.dart';

void main() {
  group('SolvoSpacing', () {
    test('each token is named after its value', () {
      expect(SolvoSpacing.s2, 2);
      expect(SolvoSpacing.s4, 4);
      expect(SolvoSpacing.s8, 8);
      expect(SolvoSpacing.s12, 12);
      expect(SolvoSpacing.s16, 16);
      expect(SolvoSpacing.s20, 20);
      expect(SolvoSpacing.s24, 24);
      expect(SolvoSpacing.s32, 32);
      expect(SolvoSpacing.s40, 40);
      expect(SolvoSpacing.s48, 48);
      expect(SolvoSpacing.s64, 64);
    });

    test('every step from s4 up sits on the 4-point grid', () {
      const steps = [
        SolvoSpacing.s4,
        SolvoSpacing.s8,
        SolvoSpacing.s12,
        SolvoSpacing.s16,
        SolvoSpacing.s20,
        SolvoSpacing.s24,
        SolvoSpacing.s32,
        SolvoSpacing.s40,
        SolvoSpacing.s48,
        SolvoSpacing.s64,
      ];

      for (final step in steps) {
        expect(step % 4, 0, reason: '$step should be a multiple of 4');
      }
    });
  });
}
