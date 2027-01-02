import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:solvo_ui/src/theme/solvo_colors.dart';
import 'package:solvo_ui/src/theme/solvo_theme.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  const colors = SolvoColors.light();
  final theme = const SolvoTheme().toThemeData();

  group('SolvoTheme', () {
    test('defaults to the light color roles', () {
      expect(const SolvoTheme().colors, colors);
    });

    test('registers its colors as a theme extension', () {
      expect(theme.extension<SolvoColors>(), colors);
    });

    test('maps the roles onto the Material color scheme', () {
      final scheme = theme.colorScheme;

      expect(scheme.brightness, Brightness.light);
      expect(scheme.primary, colors.primary);
      expect(scheme.onPrimary, colors.onPrimary);
      expect(scheme.tertiary, colors.accent);
      expect(scheme.error, colors.error);
      expect(scheme.surface, colors.background);
      expect(scheme.onSurface, colors.textPrimary);
      expect(theme.scaffoldBackgroundColor, colors.background);
    });

    test('carries custom colors through to the theme', () {
      const accent = Color(0xFF123456);
      final custom = SolvoTheme(
        colors: colors.copyWith(accent: accent),
      ).toThemeData();

      expect(custom.colorScheme.tertiary, accent);
      expect(custom.extension<SolvoColors>()?.accent, accent);
    });

    test('sets every text style in the bundled Nunito', () {
      const family =
          'packages/${SolvoTheme.fontPackage}/'
          '${SolvoTheme.fontFamily}';
      final fallback = SolvoTheme.fontFamilyFallback
          .map((font) => 'packages/${SolvoTheme.fontPackage}/$font')
          .toList();
      final styles = [
        theme.textTheme.displayLarge,
        theme.textTheme.headlineMedium,
        theme.textTheme.titleLarge,
        theme.textTheme.bodyMedium,
        theme.textTheme.labelLarge,
      ];

      for (final style in styles) {
        expect(style?.fontFamily, family);
        expect(style?.fontFamilyFallback, fallback);
      }
    });

    test('sets headings darker than body text', () {
      final headings = [
        theme.textTheme.displayLarge,
        theme.textTheme.headlineLarge,
        theme.textTheme.headlineSmall,
        theme.textTheme.titleLarge,
      ];

      for (final style in headings) {
        expect(style?.color, colors.textHeading);
      }
      expect(theme.textTheme.bodyMedium?.color, colors.textPrimary);
    });

    test('has a tap effect without shaders on every platform', () {
      for (final platform in TargetPlatform.values) {
        debugDefaultTargetPlatformOverride = platform;
        addTearDown(() => debugDefaultTargetPlatformOverride = null);

        expect(
          const SolvoTheme().toThemeData().splashFactory,
          InkRipple.splashFactory,
        );
      }
    });

    test('greys out disabled filled buttons with the disabled role', () {
      final style = theme.filledButtonTheme.style;
      const disabled = {WidgetState.disabled};

      expect(style?.backgroundColor?.resolve(disabled), colors.disabled);
      expect(style?.foregroundColor?.resolve(disabled), colors.onDisabled);
      expect(style?.backgroundColor?.resolve({}), isNull);
    });

    test('switch track uses accent when selected and border when not', () {
      final trackColor = theme.switchTheme.trackColor;

      expect(
        trackColor?.resolve({WidgetState.selected}),
        colors.accent,
      );
      expect(trackColor?.resolve({}), colors.border);
    });
  });

  group('SolvoTheme.dark', () {
    const dark = SolvoColors.dark();
    final darkTheme = const SolvoTheme.dark().toThemeData();

    test('defaults to the dark color roles', () {
      expect(const SolvoTheme.dark().colors, dark);
      expect(darkTheme.extension<SolvoColors>(), dark);
    });

    test('maps the roles onto a dark Material color scheme', () {
      final scheme = darkTheme.colorScheme;

      expect(scheme.brightness, Brightness.dark);
      expect(scheme.surface, dark.background);
      expect(scheme.surfaceContainerLowest, dark.surfaceFocused);
      expect(scheme.onSurface, dark.textPrimary);
      expect(scheme.tertiaryContainer, dark.accentMuted);
      expect(scheme.onTertiaryContainer, dark.onAccentMuted);
      expect(scheme.shadow, dark.shadow);
      expect(darkTheme.scaffoldBackgroundColor, dark.background);
      expect(darkTheme.textTheme.titleLarge?.color, dark.textHeading);
    });

    test('stays dark with custom colors', () {
      const accent = Color(0xFF123456);
      final custom = SolvoTheme.dark(
        colors: dark.copyWith(accent: accent),
      ).toThemeData();

      expect(custom.colorScheme.brightness, Brightness.dark);
      expect(custom.colorScheme.tertiary, accent);
    });
  });

  group('Font assets', () {
    test('bundles the fonts and every file loads', () async {
      final manifest = jsonDecode(
        await rootBundle.loadString('FontManifest.json'),
      );
      final nunito = _assetsOf(SolvoTheme.fontFamily, manifest);
      final fallback = SolvoTheme.fontFamilyFallback
          .expand((family) => _assetsOf(family, manifest))
          .toList();

      expect(nunito, hasLength(8));
      expect(fallback, hasLength(2));

      for (final asset in [...nunito, ...fallback]) {
        final data = await rootBundle.load(asset);

        expect(data.lengthInBytes, greaterThan(0), reason: asset);
      }
    });
  });
}

/// Extracts the asset paths of a font [family] from a font manifest.
List<String> _assetsOf(String family, Object? manifest) => [
  if (manifest case final List<Object?> families)
    for (final entry in families)
      if (entry
          case {
            'family': final String name,
            'fonts': final List<Object?> fonts,
          }
          when name.endsWith(family))
        for (final font in fonts)
          if (font case {'asset': final String asset}) asset,
];
