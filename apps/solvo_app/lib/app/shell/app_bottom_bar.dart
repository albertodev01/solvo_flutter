/// @docImport 'package:solvo_app/app/shell/solver_header.dart';
library;

import 'package:material_ui/material_ui.dart';
import 'package:solvo_app/app/shell/navigation_pill.dart';
import 'package:solvo_app/core/navigation/navigation.dart';
import 'package:solvo_app/l10n/l10n.dart';
import 'package:solvo_ui/solvo_ui.dart';

/// {@template app_bottom_bar}
/// The navigation of phones.
///
/// All the solvers share one item, which opens [lastSolver]. The tabs of
/// [SolverHeader] switch between them.
/// {@endtemplate}
class AppBottomBar extends StatelessWidget {
  /// {@macro app_bottom_bar}
  const new({
    required this.selected,
    required this.lastSolver,
    required this.onSelected,
    super.key,
  });

  /// The destination on screen.
  final AppDestination selected;

  /// The solver that was on screen most recently.
  final AppDestination lastSolver;

  /// Called with the destination of the tapped item.
  final ValueChanged<AppDestination> onSelected;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final items = [
      AppDestination.home,
      lastSolver,
      ...AppDestination.inGroup(DestinationGroup.explore),
    ];

    return Material(
      color: context.colors.surface,
      borderRadius: const BorderRadius.vertical(
        top: Radius.circular(SolvoRadius.r16),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.all(SolvoSpacing.s8),
          child: Row(
            children: items.map((item) {
              final isSolver = item.group == DestinationGroup.solve;

              return Expanded(
                child: NavigationPill(
                  icon: isSolver ? SolvoIcons.polynomial : item.icon,
                  label: isSolver
                      ? item.group.label(l10n)
                      : item.shortLabel(l10n),
                  selected: isSolver
                      ? selected.group == DestinationGroup.solve
                      : item == selected,
                  onTap: () => onSelected(item),
                ),
              );
            }).toList(),
          ),
        ),
      ),
    );
  }
}
