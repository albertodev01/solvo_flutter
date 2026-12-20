import 'package:flutter_test/flutter_test.dart';
import 'package:solvo_ui/tokens/solvo_palette.dart';

void main() {
  const palette = [
    SolvoPalette.sand50,
    SolvoPalette.sand100,
    SolvoPalette.sand200,
    SolvoPalette.sand300,
    SolvoPalette.stone300,
    SolvoPalette.stone500,
    SolvoPalette.stone600,
    SolvoPalette.stone700,
    SolvoPalette.stone800,
    SolvoPalette.cream,
    SolvoPalette.wheat,
    SolvoPalette.apricot,
    SolvoPalette.coral,
    SolvoPalette.sage100,
    SolvoPalette.sage400,
    SolvoPalette.sage700,
    SolvoPalette.gold100,
    SolvoPalette.gold400,
    SolvoPalette.gold700,
    SolvoPalette.terracotta100,
    SolvoPalette.terracotta400,
    SolvoPalette.terracotta700,
    SolvoPalette.white,
  ];

  group('SolvoPalette', () {
    test('every color is fully opaque', () {
      for (final color in palette) {
        expect(color.a, 1, reason: '$color should be opaque');
      }
    });

    test('every color is distinct', () {
      expect(palette.toSet(), hasLength(palette.length));
    });

    test('neutral ramps get darker as the step grows', () {
      const sand = [
        SolvoPalette.sand50,
        SolvoPalette.sand100,
        SolvoPalette.sand200,
        SolvoPalette.sand300,
      ];
      const stone = [
        SolvoPalette.stone300,
        SolvoPalette.stone500,
        SolvoPalette.stone600,
        SolvoPalette.stone700,
        SolvoPalette.stone800,
      ];

      for (final ramp in [sand, stone]) {
        final luminances = ramp.map((color) => color.computeLuminance());

        expect(
          luminances,
          orderedEquals(luminances.toList()..sort((a, b) => b.compareTo(a))),
        );
      }
    });
  });
}
