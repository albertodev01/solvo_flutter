import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:solvo_app/app/router/app_router.dart';
import 'package:solvo_app/core/theme/theme.dart';
import 'package:solvo_app/l10n/generated/app_localizations.dart';
import 'package:solvo_app/l10n/l10n.dart';
import 'package:solvo_ui/solvo_ui.dart';

/// {@template solvo_app_view}
/// The root widget of the Solvo application.
///
/// The language follows the device, and falls back to English when the device
/// uses one that isn't supported. The theme follows the device too, until the
/// user picks one with the [ThemeModeToggle].
/// {@endtemplate}
class SolvoAppView extends StatelessWidget {
  /// {@macro solvo_app_view}
  const new({super.key});

  static final ThemeData _theme = const SolvoTheme().toThemeData();
  static final ThemeData _darkTheme = const SolvoTheme.dark().toThemeData();

  @override
  Widget build(BuildContext context) {
    return BlocProvider<AppThemeBloc>(
      create: (_) => AppThemeBloc(),
      child: BlocSelector<AppThemeBloc, AppThemeState, ThemeMode>(
        selector: (state) => state.themeMode,
        builder: (context, themeMode) => MaterialApp.router(
          routerConfig: context.read<AppRouter>().routerConfig,
          debugShowCheckedModeBanner: false,
          onGenerateTitle: (context) => context.l10n.appName,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          theme: _theme,
          darkTheme: _darkTheme,
          themeMode: themeMode,
        ),
      ),
    );
  }
}
