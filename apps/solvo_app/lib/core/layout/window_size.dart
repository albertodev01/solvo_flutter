import 'package:flutter/widgets.dart';

/// {@template window_size}
/// The kind of layout that fits the width of the window.
/// {@endtemplate}
enum WindowSize {
  /// Phones: one column and a bottom bar.
  compact,

  /// Tablets and small windows: a navigation rail.
  medium,

  /// Desktops: a full sidebar.
  expanded;

  /// The size for a window that is [width] logical pixels wide.
  factory fromWidth(double width) => switch (width) {
    < mediumMinWidth => compact,
    < expandedMinWidth => medium,
    _ => expanded,
  };

  /// The size of the window that contains [context].
  factory of(BuildContext context) {
    return WindowSize.fromWidth(MediaQuery.widthOf(context));
  }

  /// The smallest width of a [medium] window.
  static const mediumMinWidth = 600.0;

  /// The smallest width of an [expanded] window.
  static const expandedMinWidth = 1200.0;
}
