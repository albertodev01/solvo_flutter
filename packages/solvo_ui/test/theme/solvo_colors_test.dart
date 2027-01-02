import 'package:flutter/painting.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:solvo_ui/src/theme/solvo_colors.dart';
import 'package:solvo_ui/src/tokens/solvo_palette.dart';

void main() {
  const light = SolvoColors.light();
  const black = Color(0xFF000000);

  group('SolvoColors', () {
    test('copyWith without arguments keeps every role', () {
      expect(light.copyWith(), light);
    });

    test('copyWith replaces only the given role', () {
      final custom = light.copyWith(accent: black);

      expect(custom.accent, black);
      expect(custom.copyWith(accent: light.accent), light);
    });

    test('lerp returns the start at 0 and the end at 1', () {
      final end = light.copyWith(accent: black, background: black);

      expect(light.lerp(end, 0), light);
      expect(light.lerp(end, 1), end);
    });

    test('lerp blends each role', () {
      final end = light.copyWith(accent: black);

      expect(light.lerp(end, 0.5).accent, Color.lerp(light.accent, black, 0.5));
    });

    test('lerp ignores anything that is not SolvoColors', () {
      expect(light.lerp(null, 0.5), same(light));
    });

    test('equal roles mean equal objects and hash codes', () {
      final copy = light.copyWith(accent: SolvoPalette.coral);

      expect(copy, light);
      expect(copy.hashCode, light.hashCode);
      expect(light.copyWith(accent: black), isNot(light));
    });
  });

  for (final (themeName, colors) in [
    ('light', light),
    ('dark', const SolvoColors.dark()),
  ]) {
    group('SolvoColors.$themeName contrast', () {
      // WCAG 2 thresholds
      const bodyText = 4.5;
      const largeText = 3.0;

      final pairs = <String, (Color, Color, double)>{
        'textHeading on background': (
          colors.background,
          colors.textHeading,
          bodyText,
        ),
        'textHeading on surfaceMuted': (
          colors.surfaceMuted,
          colors.textHeading,
          bodyText,
        ),
        'onInverseSurface on inverseSurface': (
          colors.inverseSurface,
          colors.onInverseSurface,
          bodyText,
        ),
        'onInverseSurfaceMuted on inverseSurface': (
          colors.inverseSurface,
          colors.onInverseSurfaceMuted,
          bodyText,
        ),
        'textPrimary on background': (
          colors.background,
          colors.textPrimary,
          bodyText,
        ),
        'textPrimary on surfaceMuted': (
          colors.surfaceMuted,
          colors.textPrimary,
          bodyText,
        ),
        'textPrimary on surface': (
          colors.surface,
          colors.textPrimary,
          bodyText,
        ),
        'textSecondary on surface': (
          colors.surface,
          colors.textSecondary,
          largeText,
        ),
        'textHeading on accentMuted': (
          colors.accentMuted,
          colors.textHeading,
          bodyText,
        ),
        'textSecondary on background': (
          colors.background,
          colors.textSecondary,
          largeText,
        ),
        'onPrimary on primary': (colors.primary, colors.onPrimary, largeText),
        'onSecondary on secondary': (
          colors.secondary,
          colors.onSecondary,
          bodyText,
        ),
        'onAccent on accent': (colors.accent, colors.onAccent, bodyText),
        'onAccentMuted on accentMuted': (
          colors.accentMuted,
          colors.onAccentMuted,
          bodyText,
        ),
        'onSuccess on success': (colors.success, colors.onSuccess, bodyText),
        'onSuccessContainer on successContainer': (
          colors.successContainer,
          colors.onSuccessContainer,
          bodyText,
        ),
        'onWarning on warning': (colors.warning, colors.onWarning, bodyText),
        'onWarningContainer on warningContainer': (
          colors.warningContainer,
          colors.onWarningContainer,
          bodyText,
        ),
        'onTint on tintSand': (colors.tintSand, colors.onTint, bodyText),
        'onTint on tintCream': (colors.tintCream, colors.onTint, bodyText),
        'onTint on tintWheat': (colors.tintWheat, colors.onTint, bodyText),
        'onTint on tintTerracotta': (
          colors.tintTerracotta,
          colors.onTint,
          bodyText,
        ),
        'onTint on tintGold': (colors.tintGold, colors.onTint, bodyText),
        'onTint on tintSage': (colors.tintSage, colors.onTint, bodyText),
        // WCAG asks for the same contrast for large texts and graphics.
        'curveBlue on background': (
          colors.background,
          colors.curveBlue,
          largeText,
        ),
        'curvePlum on background': (
          colors.background,
          colors.curvePlum,
          largeText,
        ),
        'onError on error': (colors.error, colors.onError, largeText),
        'onErrorContainer on errorContainer': (
          colors.errorContainer,
          colors.onErrorContainer,
          bodyText,
        ),
      };

      for (final MapEntry(key: name, value: (fill, text, minimum))
          in pairs.entries) {
        test('$name reaches $minimum:1', () {
          expect(_contrast(fill, text), greaterThanOrEqualTo(minimum));
        });
      }
    });
  }
}

double _contrast(Color a, Color b) {
  final first = a.computeLuminance() + 0.05;
  final second = b.computeLuminance() + 0.05;

  return first > second ? first / second : second / first;
}
