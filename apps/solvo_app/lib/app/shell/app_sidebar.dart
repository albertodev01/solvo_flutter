import 'package:material_ui/material_ui.dart';
import 'package:solvo_app/core/layout/layout.dart';
import 'package:solvo_app/core/navigation/navigation.dart';
import 'package:solvo_app/core/theme/theme.dart';
import 'package:solvo_app/l10n/l10n.dart';
import 'package:solvo_ui/solvo_ui.dart';

/// {@template app_sidebar}
/// The navigation of desktop windows: every destination with its full name,
/// under the name of its group.
/// {@endtemplate}
class AppSidebar extends StatelessWidget {
  /// {@macro app_sidebar}
  const new({
    required this.selected,
    required this.onSelected,
    super.key,
  });

  /// The destination on screen.
  final AppDestination selected;

  /// Called with the destination of the tapped item.
  final ValueChanged<AppDestination> onSelected;

  static const _width = 264.0;

  @override
  Widget build(BuildContext context) {
    const edgePadding = EdgeInsets.symmetric(
      vertical: SolvoSpacing.s20,
    );

    return SizedBox(
      width: _width,
      child: Material(
        color: context.colors.surface,
        borderRadius: SolvoBorderRadius.r16,
        clipBehavior: Clip.antiAlias,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const _Brand(),
            const _Divider(),
            Expanded(
              child: Center(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.symmetric(
                    horizontal: SolvoSpacing.s16,
                    vertical: SolvoSpacing.s20,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    spacing: SolvoSpacing.s32,
                    children: DestinationGroup.values.map(
                      (group) {
                        return _SidebarSection(
                          group: group,
                          selected: selected,
                          onSelected: onSelected,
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
              child: Center(
                child: ThemeModeToggle(),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Brand extends StatelessWidget {
  const new();

  static const _logoSize = 36.0;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: SolvoSpacing.s16,
        vertical: SolvoSpacing.s16,
      ),
      child: Row(
        spacing: SolvoSpacing.s12,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          SolvoIcons.logo.toWidget(
            size: const Size.square(_logoSize),
          ),
          Flexible(
            child: Text(
              context.l10n.appName,
              style: context.textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.w900,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _SidebarSection extends StatelessWidget {
  const new({
    required this.group,
    required this.selected,
    required this.onSelected,
  });

  final DestinationGroup group;
  final AppDestination selected;
  final ValueChanged<AppDestination> onSelected;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: SolvoSpacing.s4,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: SolvoSpacing.s12),
          child: Eyebrow(group.label(context.l10n)),
        ),
        ...AppDestination.inGroup(group).map(
          (destination) => _SidebarItem(
            destination: destination,
            selected: destination == selected,
            onTap: () => onSelected(destination),
          ),
        ),
      ],
    );
  }
}

class _SidebarItem extends StatelessWidget {
  const new({
    required this.destination,
    required this.selected,
    required this.onTap,
  });

  final AppDestination destination;
  final bool selected;
  final VoidCallback onTap;

  static const _minHeight = 44.0;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return Semantics(
      container: true,
      button: true,
      selected: selected,
      child: Material(
        color: selected ? colors.background : Colors.transparent,
        borderRadius: SolvoBorderRadius.r12,
        child: InkWell(
          onTap: onTap,
          borderRadius: SolvoBorderRadius.r12,
          focusColor: colors.accentMuted,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: _minHeight),
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: SolvoSpacing.s12,
                vertical: SolvoSpacing.s8,
              ),
              child: Row(
                spacing: SolvoSpacing.s12,
                children: [
                  destination.icon.toWidget(
                    size: const Size.square(SolvoSpacing.s20),
                    color: selected ? colors.accent : colors.textPrimary,
                  ),
                  Expanded(
                    child: Text(
                      destination.label(context.l10n),
                      style: context.textTheme.titleSmall?.copyWith(
                        fontSize: 15,
                        color: selected
                            ? colors.textHeading
                            : colors.textPrimary,
                        fontWeight: selected
                            ? FontWeight.w800
                            : FontWeight.w700,
                      ),
                    ),
                  ),
                ],
              ),
            ),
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
