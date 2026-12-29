import 'package:material_ui/material_ui.dart';
import 'package:solvo_app/app/shell/app_bottom_bar.dart';
import 'package:solvo_app/app/shell/app_navigation_rail.dart';
import 'package:solvo_app/app/shell/app_sidebar.dart';
import 'package:solvo_app/app/shell/solver_header.dart';
import 'package:solvo_app/core/layout/layout.dart';
import 'package:solvo_app/core/navigation/navigation.dart';
import 'package:solvo_ui/solvo_ui.dart';

/// {@template app_shell}
/// The frame around every page, with the navigation that suits the
/// [WindowSize]: [AppBottomBar], [AppNavigationRail] or [AppSidebar].
/// {@endtemplate}
class AppShell extends StatefulWidget {
  /// {@macro app_shell}
  const new({
    required this.selected,
    required this.onSelected,
    required this.child,
    super.key,
  });

  /// The destination on screen.
  final AppDestination selected;

  /// Called with the destination picked from the navigation.
  final ValueChanged<AppDestination> onSelected;

  /// The page of the [selected] destination.
  ///
  /// It needs a [GlobalKey] to keep its state when the window is resized,
  /// because each layout has it in a different place.
  final Widget child;

  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  AppDestination _lastSolver = AppDestination.polynomial;

  bool get _isSolver => widget.selected.group == DestinationGroup.solve;

  void _rememberSolver() {
    if (_isSolver) {
      _lastSolver = widget.selected;
    }
  }

  @override
  void initState() {
    super.initState();
    _rememberSolver();
  }

  @override
  void didUpdateWidget(AppShell oldWidget) {
    super.didUpdateWidget(oldWidget);
    _rememberSolver();
  }

  @override
  Widget build(BuildContext context) {
    final AppShell(:selected, :onSelected, :child) = widget;

    return switch (WindowSize.of(context)) {
      WindowSize.compact => Scaffold(
        body: SafeArea(
          bottom: false,
          child: Column(
            children: [
              if (_isSolver)
                SolverHeader(
                  selected: selected,
                  onSelected: onSelected,
                ),
              Expanded(
                child: child,
              ),
            ],
          ),
        ),
        bottomNavigationBar: AppBottomBar(
          selected: selected,
          lastSolver: _lastSolver,
          onSelected: onSelected,
        ),
      ),
      WindowSize.medium => Scaffold(
        body: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            AppNavigationRail(
              selected: selected,
              onSelected: onSelected,
            ),
            Expanded(
              child: SafeArea(
                left: false,
                child: child,
              ),
            ),
          ],
        ),
      ),
      WindowSize.expanded => Scaffold(
        body: SafeArea(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(
                  SolvoSpacing.s16,
                  SolvoSpacing.s16,
                  0,
                  SolvoSpacing.s16,
                ),
                child: AppSidebar(
                  selected: selected,
                  onSelected: onSelected,
                ),
              ),
              Expanded(child: child),
            ],
          ),
        ),
      ),
    };
  }
}
