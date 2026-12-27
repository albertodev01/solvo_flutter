import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:solvo_app/features/app/app.dart';
import 'package:solvo_app/features/home/home.dart';
import 'package:solvo_app/features/integral/integral.dart';
import 'package:solvo_app/features/matrix/matrix.dart';
import 'package:solvo_app/features/plot/plot.dart';

/// {@template app_router}
/// The router of the Solvo application.
///
/// Every [AppDestination] has its own branch, which stays alive while another
/// one is on screen: what was typed in a tool is still there when coming back.
/// {@endtemplate}
class AppRouter {
  /// {@macro app_router}
  new({
    this.initialLocation = homePagePath,
  });

  /// The location opened first, unless the platform asks for another one.
  final String initialLocation;

  late final _router = GoRouter(
    initialLocation: initialLocation,
    routes: routes,
    errorBuilder: (_, _) => const ErrorView(),
  );

  /// The configuration for [MaterialApp.router].
  RouterConfig<Object> get routerConfig => _router;

  /// The routes of the application.
  final List<RouteBase> routes = [
    StatefulShellRoute.indexedStack(
      builder: (_, _, navigationShell) => AppShell(
        selected: AppDestination.values[navigationShell.currentIndex],
        onSelected: (destination) {
          navigationShell.goBranch(destination.index);
        },
        child: navigationShell,
      ),
      branches: AppDestination.values.map(_branchOf).toList(),
    ),
  ];

  static StatefulShellBranch _branchOf(AppDestination destination) {
    return StatefulShellBranch(
      routes: [
        GoRoute(
          path: destination.path,
          builder: (context, _) => switch (destination) {
            AppDestination.home => HomeView(
              // Nothing saves the calculations yet.
              history: const [],
              onToolSelected: (tool) {
                StatefulNavigationShell.of(context).goBranch(tool.index);
              },
            ),
            AppDestination.plot => const PlotView(),
            AppDestination.matrix => const MatrixView(),
            AppDestination.integral => const IntegralView(),
            _ => ComingSoonView(destination: destination),
          },
        ),
      ],
    );
  }
}
