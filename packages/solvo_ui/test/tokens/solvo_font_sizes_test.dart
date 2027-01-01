import 'package:flutter_test/flutter_test.dart';
import 'package:solvo_ui/src/tokens/solvo_font_sizes.dart';

void main() {
  group('SolvoFontSizes', () {
    test('each token is named after its value', () {
      expect(SolvoFontSizes.f12, 12);
      expect(SolvoFontSizes.f13, 13);
      expect(SolvoFontSizes.f15, 15);
      expect(SolvoFontSizes.f16, 16);
      expect(SolvoFontSizes.f18, 18);
      expect(SolvoFontSizes.f19, 19);
      expect(SolvoFontSizes.f20, 20);
      expect(SolvoFontSizes.f22, 22);
      expect(SolvoFontSizes.f26, 26);
    });
  });
}
