import 'package:material_ui/material_ui.dart';
import 'package:solvo_ui/src/theme/solvo_colors.dart';
import 'package:solvo_ui/src/tokens/solvo_font_sizes.dart';
import 'package:solvo_ui/src/tokens/solvo_palette.dart';
import 'package:solvo_ui/src/tokens/solvo_radius.dart';
import 'package:solvo_ui/src/tokens/solvo_spacing.dart';

/// {@template solvo_theme}
/// Builds the [ThemeData] object that can be shared by every application
/// that wants to adopt this design system. Pass the light and dark themes to
/// `MaterialApp` once at the root of the app:
///
/// ```dart
/// MaterialApp(
///   theme: const SolvoTheme().toThemeData(),
///   darkTheme: const SolvoTheme.dark().toThemeData(),
///   home: const MyHome()
/// ),
/// ```
///
/// The theme maps [colors] onto Material's [ColorScheme], so stock material
/// widgets come out in the Solvo UI design system palette without
/// per-widget styling. It also sets Nunito as the font and registers [colors]
/// as a theme extension, which `context.colors` reads.
/// {@endtemplate}
@immutable
final class SolvoTheme {
  /// {@macro solvo_theme}
  const new({
    this.colors = const SolvoColors.light(),
  }) : brightness = Brightness.light;

  /// The dark version of the theme, for `MaterialApp.darkTheme`.
  const new dark({
    this.colors = const SolvoColors.dark(),
  }) : brightness = Brightness.dark;

  /// The name of the bundled font family.
  static const fontFamily = 'Nunito';

  /// The bundled fonts for the characters that [fontFamily] doesn't have.
  ///
  /// Without them, the web downloads a font from Google when one of these
  /// characters is on screen. The files only contain `λ`, `ω`, `ᴴ`, `ᵀ`, `‖`,
  /// `⁻`, `₋`, `ₙ`, `→` and the word joiner.
  static const fontFamilyFallback = ['NotoSans'];

  /// The package that bundles [fontFamily] and [fontFamilyFallback].
  ///
  /// Pass it alongside them when building a [TextStyle] by hand, or Flutter
  /// will look for the fonts in the app instead of this package.
  static const fontPackage = 'solvo_ui';

  /// The color roles the theme is built from.
  final SolvoColors colors;

  /// Whether Material widgets should treat the theme as light or dark.
  final Brightness brightness;

  /// Converts this theme into the [ThemeData] that `MaterialApp` expects.
  ThemeData toThemeData() {
    final textTheme = _textTheme();

    return ThemeData(
      fontFamily: fontFamily,
      fontFamilyFallback: fontFamilyFallback,
      package: fontPackage,
      colorScheme: _colorScheme(),
      textTheme: textTheme,
      scaffoldBackgroundColor: colors.background,
      extensions: [colors],
      splashFactory: InkRipple.splashFactory,
      appBarTheme: _appBarTheme(textTheme),
      filledButtonTheme: FilledButtonThemeData(
        style: _filledButtonStyle(textTheme),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: _outlinedButtonStyle(textTheme),
      ),
      textButtonTheme: TextButtonThemeData(style: _textButtonStyle(textTheme)),
      iconButtonTheme: _iconButtonTheme(),
      progressIndicatorTheme: _progressIndicatorTheme(),
      switchTheme: _switchTheme(),
      dialogTheme: _dialogTheme(textTheme),
      cardTheme: _cardTheme(),
      snackBarTheme: _snackBarTheme(textTheme),
      dividerTheme: DividerThemeData(color: colors.surfaceMuted),
    );
  }

  ColorScheme _colorScheme() => ColorScheme(
    brightness: brightness,
    primary: colors.primary,
    onPrimary: colors.onPrimary,
    primaryContainer: colors.surfaceMuted,
    onPrimaryContainer: colors.textPrimary,
    secondary: colors.secondary,
    onSecondary: colors.onSecondary,
    secondaryContainer: colors.surfaceMuted,
    onSecondaryContainer: colors.textPrimary,
    tertiary: colors.accent,
    onTertiary: colors.onAccent,
    tertiaryContainer: colors.accentMuted,
    onTertiaryContainer: colors.onAccentMuted,
    error: colors.error,
    onError: colors.onError,
    errorContainer: colors.errorContainer,
    onErrorContainer: colors.onErrorContainer,
    surface: colors.background,
    onSurface: colors.textPrimary,
    onSurfaceVariant: colors.textSecondary,
    surfaceContainerLowest: colors.surfaceFocused,
    surfaceContainerLow: colors.background,
    surfaceContainer: colors.surface,
    surfaceContainerHigh: colors.surfaceMuted,
    surfaceContainerHighest: colors.border,
    outline: colors.secondary,
    outlineVariant: colors.border,
    shadow: colors.shadow,
    surfaceTint: Colors.transparent,
    inverseSurface: colors.textPrimary,
    onInverseSurface: colors.background,
    inversePrimary: colors.surfaceMuted,
  );

  /// Material 3 sizes, set in Nunito with heavier weights.
  TextTheme _textTheme() {
    final base = Typography.material2021().englishLike.apply(
      fontFamily: fontFamily,
      fontFamilyFallback: fontFamilyFallback,
      package: fontPackage,
      bodyColor: colors.textPrimary,
      displayColor: colors.textHeading,
    );

    return base.copyWith(
      displayLarge: base.displayLarge?.copyWith(fontWeight: FontWeight.w900),
      displayMedium: base.displayMedium?.copyWith(fontWeight: FontWeight.w900),
      displaySmall: base.displaySmall?.copyWith(fontWeight: FontWeight.w900),
      headlineLarge: base.headlineLarge?.copyWith(fontWeight: FontWeight.w800),
      headlineMedium: base.headlineMedium?.copyWith(
        fontWeight: FontWeight.w800,
      ),
      headlineSmall: base.headlineSmall?.copyWith(
        color: colors.textHeading,
        fontWeight: FontWeight.w800,
      ),
      titleLarge: base.titleLarge?.copyWith(
        color: colors.textHeading,
        fontWeight: FontWeight.w800,
      ),
      titleMedium: base.titleMedium?.copyWith(fontWeight: FontWeight.w700),
      titleSmall: base.titleSmall?.copyWith(fontWeight: FontWeight.w700),
      bodySmall: base.bodySmall?.copyWith(color: colors.textSecondary),
      labelLarge: base.labelLarge?.copyWith(
        fontSize: SolvoFontSizes.f16,
        fontWeight: FontWeight.w800,
      ),
      labelMedium: base.labelMedium?.copyWith(fontWeight: FontWeight.w700),
      labelSmall: base.labelSmall?.copyWith(fontWeight: FontWeight.w700),
    );
  }

  AppBarTheme _appBarTheme(TextTheme textTheme) {
    return AppBarTheme(
      backgroundColor: colors.background,
      foregroundColor: colors.textPrimary,
      elevation: 0,
      scrolledUnderElevation: 0,
      titleTextStyle: textTheme.titleLarge,
    );
  }

  /// The shape, size and label shared by every button type.
  ButtonStyle _baseButtonStyle(TextTheme textTheme) {
    return ButtonStyle(
      minimumSize: const WidgetStatePropertyAll(
        Size(64, SolvoSpacing.s48),
      ),
      padding: const WidgetStatePropertyAll(
        EdgeInsets.symmetric(
          horizontal: SolvoSpacing.s24,
          vertical: SolvoSpacing.s12,
        ),
      ),
      shape: const WidgetStatePropertyAll(
        RoundedRectangleBorder(borderRadius: SolvoBorderRadius.r12),
      ),
      textStyle: WidgetStatePropertyAll(textTheme.labelLarge),
    );
  }

  ButtonStyle _filledButtonStyle(TextTheme textTheme) {
    return _baseButtonStyle(textTheme).copyWith(
      backgroundColor: WidgetStateProperty.resolveWith(
        (s) => s.contains(WidgetState.disabled) ? colors.disabled : null,
      ),
      foregroundColor: WidgetStateProperty.resolveWith(
        (s) => s.contains(WidgetState.disabled) ? colors.onDisabled : null,
      ),
    );
  }

  ButtonStyle _outlinedButtonStyle(TextTheme textTheme) {
    return _baseButtonStyle(textTheme).copyWith(
      foregroundColor: WidgetStatePropertyAll(colors.textPrimary),
      side: WidgetStatePropertyAll(
        BorderSide(color: colors.border, width: 2),
      ),
    );
  }

  ButtonStyle _textButtonStyle(TextTheme textTheme) {
    return _baseButtonStyle(
      textTheme,
    ).copyWith(
      foregroundColor: WidgetStatePropertyAll(colors.textPrimary),
    );
  }

  IconButtonThemeData _iconButtonTheme() {
    return const IconButtonThemeData(
      style: ButtonStyle(
        shape: WidgetStatePropertyAll(
          RoundedRectangleBorder(borderRadius: SolvoBorderRadius.r12),
        ),
      ),
    );
  }

  ProgressIndicatorThemeData _progressIndicatorTheme() {
    return ProgressIndicatorThemeData(
      color: colors.accent,
      linearTrackColor: colors.surfaceMuted,
      circularTrackColor: colors.surfaceMuted,
      linearMinHeight: SolvoSpacing.s8,
      borderRadius: SolvoBorderRadius.rFull,
    );
  }

  SwitchThemeData _switchTheme() {
    return SwitchThemeData(
      thumbColor: const WidgetStatePropertyAll(SolvoPalette.white),
      trackColor: WidgetStateProperty.resolveWith(
        (states) => states.contains(WidgetState.selected)
            ? colors.accent
            : colors.border,
      ),
      trackOutlineColor: const WidgetStatePropertyAll(Colors.transparent),
    );
  }

  DialogThemeData _dialogTheme(TextTheme textTheme) {
    return DialogThemeData(
      backgroundColor: colors.background,
      shape: const RoundedRectangleBorder(borderRadius: SolvoBorderRadius.r24),
      titleTextStyle: textTheme.headlineSmall?.copyWith(
        fontWeight: FontWeight.w900,
      ),
      contentTextStyle: textTheme.bodyMedium?.copyWith(
        color: colors.textSecondary,
      ),
    );
  }

  CardThemeData _cardTheme() {
    return CardThemeData(
      color: colors.surface,
      elevation: 0,
      margin: EdgeInsets.zero,
      shape: const RoundedRectangleBorder(borderRadius: SolvoBorderRadius.r16),
    );
  }

  SnackBarThemeData _snackBarTheme(TextTheme textTheme) {
    return SnackBarThemeData(
      backgroundColor: colors.textPrimary,
      contentTextStyle: textTheme.bodyMedium?.copyWith(
        color: colors.background,
      ),
      behavior: SnackBarBehavior.floating,
      shape: const RoundedRectangleBorder(borderRadius: SolvoBorderRadius.r12),
    );
  }
}
