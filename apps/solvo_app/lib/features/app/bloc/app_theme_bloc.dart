import 'package:hydrated_bloc/hydrated_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:solvo_app/features/app/bloc/app_theme_event.dart';
import 'package:solvo_app/features/app/bloc/app_theme_state.dart';

/// {@template app_theme_bloc}
/// Keeps track of the light or dark theme, and remembers it on the device.
/// {@endtemplate}
class AppThemeBloc extends HydratedBloc<AppThemeEvent, AppThemeState> {
  /// {@macro app_theme_bloc}
  ///
  /// The state is saved in `HydratedBloc.storage` when [storage] is null.
  new({super.storage}) : super(const AppThemeState()) {
    on<AppThemeModeChanged>(_onThemeModeChanged);
  }

  static const _themeModeKey = 'themeMode';

  void _onThemeModeChanged(
    AppThemeModeChanged event,
    Emitter<AppThemeState> emit,
  ) {
    emit(
      state.copyWith(themeMode: event.themeMode),
    );
  }

  /// The default is the name of the class, which changes in minified builds.
  @override
  String get storagePrefix => 'app_theme';

  @override
  AppThemeState fromJson(Map<String, dynamic> json) {
    final namesMap = ThemeMode.values.asNameMap();
    final themeMode = namesMap[json[_themeModeKey]];

    return AppThemeState(
      themeMode: themeMode ?? ThemeMode.system,
    );
  }

  @override
  Map<String, dynamic> toJson(AppThemeState state) {
    return {_themeModeKey: state.themeMode.name};
  }
}
