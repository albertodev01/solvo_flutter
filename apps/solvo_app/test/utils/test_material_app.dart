import 'package:material_ui/material_ui.dart';
import 'package:solvo_app/l10n/generated/app_localizations.dart';
import 'package:solvo_ui/solvo_ui.dart';

/// A [MaterialApp] with the theme and the strings of the real application,
/// for testing a single page or widget.
class TestMaterialApp extends StatelessWidget {
  /// Creates an application that shows [child].
  const new({
    required this.child,
    this.locale = const Locale('en'),
    super.key,
  });

  /// The widget to test.
  final Widget child;

  /// The language of the application.
  final Locale locale;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      locale: locale,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      theme: const SolvoTheme().toThemeData(),
      home: Scaffold(body: child),
    );
  }
}
