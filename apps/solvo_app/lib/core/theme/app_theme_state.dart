/// @docImport 'package:solvo_app/core/theme/app_theme_bloc.dart';
library;

import 'package:equatable/equatable.dart';
import 'package:material_ui/material_ui.dart';

/// {@template app_theme_state}
/// The state of the [AppThemeBloc] bloc.
/// {@endtemplate}
class AppThemeState extends Equatable {
  /// {@macro app_theme_state}
  const new({
    this.themeMode = ThemeMode.system,
  });

  /// The theme in use, which follows the device until the user picks one.
  final ThemeMode themeMode;

  /// Creates a copy of this object with the given fields replaced.
  AppThemeState copyWith({
    ThemeMode? themeMode,
  }) {
    return AppThemeState(
      themeMode: themeMode ?? this.themeMode,
    );
  }

  @override
  List<Object?> get props => [
    themeMode,
  ];
}
