import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:solvo_app/app/app.dart';
import 'package:solvo_app/core/theme/theme.dart';
import 'package:solvo_app/l10n/generated/app_localizations.dart';
import 'package:solvo_history_repository/solvo_history_repository.dart';
import 'package:solvo_ui/solvo_ui.dart';

/// A [MaterialApp] with the theme, the strings, the [AppThemeBloc] and the
/// [HistoryRepository] of the real application, for testing a single page or
/// widget.
///
/// It always uses the light theme, whatever the state of the bloc is.
class TestMaterialApp extends StatelessWidget {
  /// Creates an application that shows [child].
  const new({
    required this.child,
    this.locale = const Locale('en'),
    this.historyRepository,
    super.key,
  });

  /// The widget to test.
  final Widget child;

  /// The language of the application.
  final Locale locale;

  /// The past calculations. When null, there are none.
  final HistoryRepository? historyRepository;

  @override
  Widget build(BuildContext context) {
    return RepositoryProvider<HistoryRepository>(
      create: (_) =>
          historyRepository ??
          HistoryRepository(
            storage: MemoryStorage(),
            onSaveError: Error.throwWithStackTrace,
          ),
      child: BlocProvider<AppThemeBloc>(
        create: (_) => AppThemeBloc(storage: MemoryStorage()),
        child: MaterialApp(
          debugShowCheckedModeBanner: false,
          locale: locale,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          theme: const SolvoTheme().toThemeData(),
          home: Scaffold(body: child),
        ),
      ),
    );
  }
}
