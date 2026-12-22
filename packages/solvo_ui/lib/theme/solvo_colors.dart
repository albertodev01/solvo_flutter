import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:solvo_ui/tokens/solvo_palette.dart';

/// {@template solvo_colors}
/// The semantic color roles of the Solvo UI design language.
///
/// Widgets read these through `context.colors` rather than using [SolvoPalette]
/// directly, so a palette change only touches [SolvoColors.light]. For example:
///
/// ```dart
/// DecoratedBox(
///   decoration: BoxDecoration(
///     color: context.colors.accent,
///   ),
///   child: Text(
///     'Play',
///     style: TextStyle(
///       color: context.colors.onAccent,
///     ),
///   ),
/// ),
/// ```
/// {@endtemplate}
@immutable
final class SolvoColors extends ThemeExtension<SolvoColors> {
  /// {@macro solvo_colors}
  const new({
    required this.background,
    required this.surface,
    required this.surfaceMuted,
    required this.border,
    required this.primary,
    required this.onPrimary,
    required this.secondary,
    required this.onSecondary,
    required this.accent,
    required this.onAccent,
    required this.accentMuted,
    required this.onAccentMuted,
    required this.textHeading,
    required this.textPrimary,
    required this.textSecondary,
    required this.textDisabled,
    required this.disabled,
    required this.onDisabled,
    required this.success,
    required this.onSuccess,
    required this.successContainer,
    required this.onSuccessContainer,
    required this.warning,
    required this.onWarning,
    required this.warningContainer,
    required this.onWarningContainer,
    required this.error,
    required this.onError,
    required this.errorContainer,
    required this.onErrorContainer,
    required this.inverseSurface,
    required this.onInverseSurface,
    required this.onInverseSurfaceMuted,
  });

  /// The roles of the light theme, the only theme the games ship with.
  const new light()
    : this(
        background: SolvoPalette.sand50,
        surface: SolvoPalette.sand100,
        surfaceMuted: SolvoPalette.sand200,
        border: SolvoPalette.sand300,
        primary: SolvoPalette.stone500,
        onPrimary: SolvoPalette.white,
        secondary: SolvoPalette.stone300,
        onSecondary: SolvoPalette.stone800,
        accent: SolvoPalette.coral,
        onAccent: SolvoPalette.stone800,
        accentMuted: SolvoPalette.apricot,
        onAccentMuted: SolvoPalette.stone800,
        textHeading: SolvoPalette.stone800,
        textPrimary: SolvoPalette.stone700,
        textSecondary: SolvoPalette.stone600,
        textDisabled: SolvoPalette.stone300,
        disabled: SolvoPalette.sand300,
        onDisabled: SolvoPalette.white,
        success: SolvoPalette.sage400,
        onSuccess: SolvoPalette.stone800,
        successContainer: SolvoPalette.sage100,
        onSuccessContainer: SolvoPalette.sage700,
        warning: SolvoPalette.gold400,
        onWarning: SolvoPalette.stone800,
        warningContainer: SolvoPalette.gold100,
        onWarningContainer: SolvoPalette.gold700,
        error: SolvoPalette.terracotta400,
        onError: SolvoPalette.white,
        errorContainer: SolvoPalette.terracotta100,
        onErrorContainer: SolvoPalette.terracotta700,
        inverseSurface: SolvoPalette.stone800,
        onInverseSurface: SolvoPalette.sand50,
        onInverseSurfaceMuted: SolvoPalette.wheat,
      );

  /// The color behind every screen.
  final Color background;

  /// The fill of raised areas such as cards and panels.
  final Color surface;

  /// The fill of subtle containers such as score boxes and toolbars.
  final Color surfaceMuted;

  /// The color of outlines and dividers.
  final Color border;

  /// The fill of the main action on a screen, such as "New game".
  final Color primary;

  /// The color of text and icons on [primary].
  ///
  /// Readable at large or bold sizes only, which is how buttons are set.
  final Color onPrimary;

  /// The fill of secondary controls such as icon buttons.
  final Color secondary;

  /// The color of text and icons on [secondary].
  final Color onSecondary;

  /// The fill that draws the eye, such as "Play again" or a selected toggle.
  final Color accent;

  /// The color of text and icons on [accent].
  final Color onAccent;

  /// A softer version of [accent], for highlights and progress.
  final Color accentMuted;

  /// The color of text and icons on [accentMuted].
  final Color onAccentMuted;

  /// Headings, results and other text that should stand out.
  final Color textHeading;

  /// The color of headings and body text on [background] and [surface].
  final Color textPrimary;

  /// The color of supporting text such as captions and hints.
  final Color textSecondary;

  /// The color of text in disabled controls.
  final Color textDisabled;

  /// The fill of disabled controls.
  final Color disabled;

  /// The color of text and icons on [disabled].
  final Color onDisabled;

  /// The fill for positive outcomes, such as a bonus badge.
  final Color success;

  /// The color of text and icons on [success].
  final Color onSuccess;

  /// The soft background of success messages.
  final Color successContainer;

  /// The color of text and icons on [successContainer].
  final Color onSuccessContainer;

  /// The fill for situations that need attention, such as low fuel.
  final Color warning;

  /// The color of text and icons on [warning].
  final Color onWarning;

  /// The soft background of warning messages.
  final Color warningContainer;

  /// The color of text and icons on [warningContainer].
  final Color onWarningContainer;

  /// The fill for failures, such as "Game over" or a failed request.
  ///
  /// Like [primary], text on it is readable at large or bold sizes only.
  final Color error;

  /// The color of text and icons on [error].
  final Color onError;

  /// The soft background of error messages.
  final Color errorContainer;

  /// The color of text and icons on [errorContainer].
  final Color onErrorContainer;

  /// A dark fill for the most important value or the selected item.
  final Color inverseSurface;

  /// Text and icons on [inverseSurface].
  final Color onInverseSurface;

  /// Labels and other quieter text on [inverseSurface].
  final Color onInverseSurfaceMuted;

  @override
  SolvoColors copyWith({
    Color? background,
    Color? surface,
    Color? surfaceMuted,
    Color? border,
    Color? primary,
    Color? onPrimary,
    Color? secondary,
    Color? onSecondary,
    Color? accent,
    Color? onAccent,
    Color? accentMuted,
    Color? onAccentMuted,
    Color? textHeading,
    Color? textPrimary,
    Color? textSecondary,
    Color? textDisabled,
    Color? disabled,
    Color? onDisabled,
    Color? success,
    Color? onSuccess,
    Color? successContainer,
    Color? onSuccessContainer,
    Color? warning,
    Color? onWarning,
    Color? warningContainer,
    Color? onWarningContainer,
    Color? error,
    Color? onError,
    Color? errorContainer,
    Color? onErrorContainer,
    Color? inverseSurface,
    Color? onInverseSurface,
    Color? onInverseSurfaceMuted,
  }) {
    return SolvoColors(
      background: background ?? this.background,
      surface: surface ?? this.surface,
      surfaceMuted: surfaceMuted ?? this.surfaceMuted,
      border: border ?? this.border,
      primary: primary ?? this.primary,
      onPrimary: onPrimary ?? this.onPrimary,
      secondary: secondary ?? this.secondary,
      onSecondary: onSecondary ?? this.onSecondary,
      accent: accent ?? this.accent,
      onAccent: onAccent ?? this.onAccent,
      accentMuted: accentMuted ?? this.accentMuted,
      onAccentMuted: onAccentMuted ?? this.onAccentMuted,
      textHeading: textHeading ?? this.textHeading,
      textPrimary: textPrimary ?? this.textPrimary,
      textSecondary: textSecondary ?? this.textSecondary,
      textDisabled: textDisabled ?? this.textDisabled,
      disabled: disabled ?? this.disabled,
      onDisabled: onDisabled ?? this.onDisabled,
      success: success ?? this.success,
      onSuccess: onSuccess ?? this.onSuccess,
      successContainer: successContainer ?? this.successContainer,
      onSuccessContainer: onSuccessContainer ?? this.onSuccessContainer,
      warning: warning ?? this.warning,
      onWarning: onWarning ?? this.onWarning,
      warningContainer: warningContainer ?? this.warningContainer,
      onWarningContainer: onWarningContainer ?? this.onWarningContainer,
      error: error ?? this.error,
      onError: onError ?? this.onError,
      errorContainer: errorContainer ?? this.errorContainer,
      onErrorContainer: onErrorContainer ?? this.onErrorContainer,
      inverseSurface: inverseSurface ?? this.inverseSurface,
      onInverseSurface: onInverseSurface ?? this.onInverseSurface,
      onInverseSurfaceMuted:
          onInverseSurfaceMuted ?? this.onInverseSurfaceMuted,
    );
  }

  /// Blends every role towards [other], so theme changes animate smoothly.
  ///
  /// Returns this instance unchanged when [other] is not a [SolvoColors].
  @override
  SolvoColors lerp(covariant ThemeExtension<SolvoColors>? other, double t) {
    if (other is! SolvoColors) {
      return this;
    }

    Color blend(Color from, Color to) => Color.lerp(from, to, t) ?? from;

    return SolvoColors(
      background: blend(background, other.background),
      surface: blend(surface, other.surface),
      surfaceMuted: blend(surfaceMuted, other.surfaceMuted),
      border: blend(border, other.border),
      primary: blend(primary, other.primary),
      onPrimary: blend(onPrimary, other.onPrimary),
      secondary: blend(secondary, other.secondary),
      onSecondary: blend(onSecondary, other.onSecondary),
      accent: blend(accent, other.accent),
      onAccent: blend(onAccent, other.onAccent),
      accentMuted: blend(accentMuted, other.accentMuted),
      onAccentMuted: blend(onAccentMuted, other.onAccentMuted),
      textHeading: blend(textHeading, other.textHeading),
      textPrimary: blend(textPrimary, other.textPrimary),
      textSecondary: blend(textSecondary, other.textSecondary),
      textDisabled: blend(textDisabled, other.textDisabled),
      disabled: blend(disabled, other.disabled),
      onDisabled: blend(onDisabled, other.onDisabled),
      success: blend(success, other.success),
      onSuccess: blend(onSuccess, other.onSuccess),
      successContainer: blend(successContainer, other.successContainer),
      onSuccessContainer: blend(onSuccessContainer, other.onSuccessContainer),
      warning: blend(warning, other.warning),
      onWarning: blend(onWarning, other.onWarning),
      warningContainer: blend(warningContainer, other.warningContainer),
      onWarningContainer: blend(onWarningContainer, other.onWarningContainer),
      error: blend(error, other.error),
      onError: blend(onError, other.onError),
      errorContainer: blend(errorContainer, other.errorContainer),
      onErrorContainer: blend(onErrorContainer, other.onErrorContainer),
      inverseSurface: blend(inverseSurface, other.inverseSurface),
      onInverseSurface: blend(onInverseSurface, other.onInverseSurface),
      onInverseSurfaceMuted: blend(
        onInverseSurfaceMuted,
        other.onInverseSurfaceMuted,
      ),
    );
  }

  /// Every role in declaration order, so equality and hashing can't drift
  /// out of sync with the fields.
  List<Color> get _roles => [
    background,
    surface,
    surfaceMuted,
    border,
    primary,
    onPrimary,
    secondary,
    onSecondary,
    accent,
    onAccent,
    accentMuted,
    onAccentMuted,
    textHeading,
    textPrimary,
    textSecondary,
    textDisabled,
    disabled,
    onDisabled,
    success,
    onSuccess,
    successContainer,
    onSuccessContainer,
    warning,
    onWarning,
    warningContainer,
    onWarningContainer,
    error,
    onError,
    errorContainer,
    onErrorContainer,
    inverseSurface,
    onInverseSurface,
    onInverseSurfaceMuted,
  ];

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    return other is SolvoColors && listEquals(_roles, other._roles);
  }

  @override
  int get hashCode => Object.hashAll(_roles);
}
