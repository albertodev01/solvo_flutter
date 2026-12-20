import 'package:material_ui/material_ui.dart';
import 'package:solvo_ui/solvo_ui.dart';

/// Extension method for reading the current theme from a [BuildContext].
extension SolvoThemeContext on BuildContext {
  /// The Material [ColorScheme] of the nearest [Theme].
  ColorScheme get colorScheme => Theme.of(this).colorScheme;

  /// The [TextTheme] of the nearest [Theme], set in Nunito by [SolvoTheme].
  TextTheme get textTheme => Theme.of(this).textTheme;

  /// The Solvo UI color roles of the nearest [Theme].
  ///
  /// Throws a [StateError] when the theme has no [SolvoColors] extension.
  SolvoColors get colors {
    final colors = Theme.of(this).extension<SolvoColors>();

    if (colors == null) {
      throw StateError(
        'No SolvoColors found in the current theme. Pass '
        'SolvoTheme().toThemeData() to MaterialApp.theme, or add SolvoColors '
        'to ThemeData.extensions.',
      );
    }

    return colors;
  }
}
