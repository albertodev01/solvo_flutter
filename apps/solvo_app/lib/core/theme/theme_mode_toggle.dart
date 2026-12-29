import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:solvo_app/core/theme/app_theme_bloc.dart';
import 'package:solvo_app/core/theme/app_theme_event.dart';
import 'package:solvo_app/core/theme/app_theme_state.dart';
import 'package:solvo_app/l10n/l10n.dart';
import 'package:solvo_ui/solvo_ui.dart';

/// {@template theme_mode_toggle}
/// Switches between the light and the dark theme.
///
/// It reads and updates the [AppThemeBloc] on its own, so it can be placed in
/// any part of the shell or of a page.
/// {@endtemplate}
class ThemeModeToggle extends StatelessWidget {
  /// {@macro theme_mode_toggle}
  const new({super.key});

  @override
  Widget build(BuildContext context) {
    final deviceIsDark =
        MediaQuery.platformBrightnessOf(context) == Brightness.dark;

    return BlocSelector<AppThemeBloc, AppThemeState, ThemeMode>(
      selector: (state) => state.themeMode,
      builder: (context, themeMode) => SolvoToggle(
        value: switch (themeMode) {
          ThemeMode.system => deviceIsDark,
          ThemeMode.light => false,
          ThemeMode.dark => true,
        },
        onChanged: (isDark) => context.read<AppThemeBloc>().add(
          AppThemeModeChanged(
            themeMode: isDark ? ThemeMode.dark : ThemeMode.light,
          ),
        ),
        offIcon: Icons.light_mode,
        onIcon: Icons.dark_mode,
        semanticsLabel: context.l10n.darkMode,
      ),
    );
  }
}
