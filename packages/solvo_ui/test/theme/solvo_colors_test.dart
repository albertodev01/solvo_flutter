import 'package:flutter/painting.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:solvo_ui/theme/solvo_colors.dart';
import 'package:solvo_ui/tokens/solvo_palette.dart';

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

  group('SolvoColors.light contrast', () {
    // WCAG 2 thresholds: 4.5:1 for body text, 3:1 for large or bold text.
    const bodyText = 4.5;
    const largeText = 3.0;

    final pairs = <String, (Color, Color, double)>{
      'textHeading on background': (
        light.background,
        light.textHeading,
        bodyText,
      ),
      'textHeading on surfaceMuted': (
        light.surfaceMuted,
        light.textHeading,
        bodyText,
      ),
      'onInverseSurface on inverseSurface': (
        light.inverseSurface,
        light.onInverseSurface,
        bodyText,
      ),
      'onInverseSurfaceMuted on inverseSurface': (
        light.inverseSurface,
        light.onInverseSurfaceMuted,
        bodyText,
      ),
      'textPrimary on background': (
        light.background,
        light.textPrimary,
        bodyText,
      ),
      'textPrimary on surfaceMuted': (
        light.surfaceMuted,
        light.textPrimary,
        bodyText,
      ),
      'textSecondary on background': (
        light.background,
        light.textSecondary,
        largeText,
      ),
      'onPrimary on primary': (light.primary, light.onPrimary, largeText),
      'onSecondary on secondary': (
        light.secondary,
        light.onSecondary,
        bodyText,
      ),
      'onAccent on accent': (light.accent, light.onAccent, bodyText),
      'onAccentMuted on accentMuted': (
        light.accentMuted,
        light.onAccentMuted,
        bodyText,
      ),
      'onSuccess on success': (light.success, light.onSuccess, bodyText),
      'onSuccessContainer on successContainer': (
        light.successContainer,
        light.onSuccessContainer,
        bodyText,
      ),
      'onWarning on warning': (light.warning, light.onWarning, bodyText),
      'onWarningContainer on warningContainer': (
        light.warningContainer,
        light.onWarningContainer,
        bodyText,
      ),
      'onError on error': (light.error, light.onError, largeText),
      'onErrorContainer on errorContainer': (
        light.errorContainer,
        light.onErrorContainer,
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

double _contrast(Color a, Color b) {
  final first = a.computeLuminance() + 0.05;
  final second = b.computeLuminance() + 0.05;

  return first > second ? first / second : second / first;
}
