import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:solvo_app/features/app/router/routes.dart';
import 'package:solvo_app/l10n/l10n.dart';
import 'package:solvo_ui/solvo_ui.dart';

/// {@template error_view}
/// The page shown when a link doesn't match any page.
/// {@endtemplate}
class ErrorView extends StatelessWidget {
  /// {@macro error_view}
  const new({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;

    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(SolvoSpacing.s24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              spacing: SolvoSpacing.s16,
              children: [
                Semantics(
                  header: true,
                  child: Text(
                    l10n.errorPageTitle,
                    textAlign: TextAlign.center,
                    style: context.textTheme.headlineMedium,
                  ),
                ),
                Text(l10n.errorPageMessage, textAlign: TextAlign.center),
                SolvoButton(
                  label: l10n.errorPageAction,
                  variant: SolvoButtonVariant.accent,
                  onPressed: () => context.go(homePagePath),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
