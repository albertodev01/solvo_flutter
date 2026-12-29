import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:solvo_app/app/error_view.dart';
import 'package:solvo_app/app/shell/app_shell.dart';
import 'package:solvo_app/core/navigation/navigation.dart';
import 'package:solvo_app/features/home/home.dart';
import 'package:solvo_app/features/integral/integral.dart';
import 'package:solvo_app/features/matrix/matrix.dart';
import 'package:solvo_app/features/nonlinear/nonlinear.dart';
import 'package:solvo_app/features/plot/plot.dart';
import 'package:solvo_app/features/polynomial/polynomial.dart';
import 'package:solvo_app/features/system/system.dart';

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
          builder: (context, state) => switch (destination) {
            AppDestination.home => HomeView(
              onToolSelected: (tool) {
                StatefulNavigationShell.of(context).goBranch(tool.index);
              },
              onHistoryItemOpened: (item) => _open(context, item),
            ),
            AppDestination.polynomial => PolynomialView(
              key: _keyOf(state),
              parameters: state.uri.queryParameters,
            ),
            AppDestination.nonlinear => NonlinearView(
              key: _keyOf(state),
              parameters: state.uri.queryParameters,
            ),
            AppDestination.plot => const PlotView(),
            AppDestination.matrix => MatrixView(
              key: _keyOf(state),
              parameters: state.uri.queryParameters,
            ),
            AppDestination.integral => IntegralView(
              key: _keyOf(state),
              parameters: state.uri.queryParameters,
            ),
            AppDestination.system => SystemView(
              key: _keyOf(state),
              parameters: state.uri.queryParameters,
            ),
          },
        ),
      ],
    );
  }

  /// Opens a past calculation in its tool, in place of what is there.
  ///
  /// The time tells apart two openings of the same calculation, whose links
  /// are equal: see [_keyOf].
  static void _open(BuildContext context, HistoryItem item) {
    final HistoryItem(:tool, :entry) = item;

    context.go(
      Uri(path: tool.path, queryParameters: entry.parameters).toString(),
      extra: DateTime.now().microsecondsSinceEpoch,
    );
  }

  /// A key that changes when another calculation is opened, because the tools
  /// only read their parameters when they are created.
  ///
  /// It stays the same when the user goes to another tool and comes back.
  static Key _keyOf(GoRouterState state) {
    return ValueKey((state.uri, state.extra));
  }
}
