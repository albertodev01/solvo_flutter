/// @docImport 'package:solvo_app/core/theme/app_theme_bloc.dart';
library;

import 'package:equatable/equatable.dart';
import 'package:material_ui/material_ui.dart';

/// {@template app_theme_event}
/// Base event class for the [AppThemeBloc] bloc.
/// {@endtemplate}
sealed class AppThemeEvent extends Equatable {
  /// {@macro app_theme_event}
  const new();
}

/// {@template app_theme_mode_changed}
/// Event called when the user picks the light or the dark theme.
/// {@endtemplate}
class AppThemeModeChanged extends AppThemeEvent {
  /// {@macro app_theme_mode_changed}
  const new({
    required this.themeMode,
  });

  /// The theme to use from now on.
  final ThemeMode themeMode;

  @override
  List<Object?> get props => [themeMode];
}
