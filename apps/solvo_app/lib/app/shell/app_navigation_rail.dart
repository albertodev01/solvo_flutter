import 'package:material_ui/material_ui.dart';
import 'package:solvo_app/app/shell/navigation_pill.dart';
import 'package:solvo_app/core/navigation/navigation.dart';
import 'package:solvo_app/core/theme/theme.dart';
import 'package:solvo_app/l10n/l10n.dart';
import 'package:solvo_ui/solvo_ui.dart';

/// {@template app_navigation_rail}
/// The navigation of tablets and small windows: a narrow column of icons.
/// {@endtemplate}
class AppNavigationRail extends StatelessWidget {
  /// {@macro app_navigation_rail}
  const new({
    required this.selected,
    required this.onSelected,
    super.key,
  });

  /// The destination on screen.
  final AppDestination selected;

  /// Called with the destination of the tapped item.
  final ValueChanged<AppDestination> onSelected;

  static const _width = 96.0;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    const edgePadding = EdgeInsets.symmetric(
      vertical: SolvoSpacing.s20,
    );

    return Material(
      color: context.colors.surface,
      child: SafeArea(
        right: false,
        child: SizedBox(
          width: _width,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                padding: edgePadding,
                child: SolvoIcons.logo.toWidget(
                  size: const Size.square(SolvoSpacing.s40),
                ),
              ),
              const _Divider(),
              Expanded(
                child: Center(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.symmetric(
                      horizontal: SolvoSpacing.s8,
                      vertical: SolvoSpacing.s20,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      spacing: SolvoSpacing.s8,
                      children: AppDestination.values.map(
                        (destination) {
                          return NavigationPill(
                            icon: destination.icon,
                            label: destination.shortLabel(l10n),
                            selected: destination == selected,
                            onTap: () => onSelected(destination),
                          );
                        },
                      ).toList(),
                    ),
                  ),
                ),
              ),
              const _Divider(),
              const Padding(
                padding: edgePadding,
                child: Center(child: ThemeModeToggle()),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Divider extends StatelessWidget {
  const new();

  @override
  Widget build(BuildContext context) {
    return const Padding(
      padding: EdgeInsets.symmetric(
        horizontal: SolvoSpacing.s16,
      ),
      child: Divider(
        height: 1,
      ),
    );
  }
}
