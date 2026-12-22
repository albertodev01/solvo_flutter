import 'package:material_ui/material_ui.dart';
import 'package:solvo_equations_painter_example/src/widgets/widgets.dart';
import 'package:solvo_ui/solvo_ui.dart';

/// {@template solvo_equations_painter_example}
/// The showcase app of `solvo_equations_painter`, styled with the Solvo UI
/// design system.
/// {@endtemplate}
class SolvoEquationsPainterExample extends StatefulWidget {
  /// {@macro solvo_equations_painter_example}
  const new({super.key});

  @override
  State<SolvoEquationsPainterExample> createState() =>
      _SolvoEquationsPainterExampleState();
}

class _SolvoEquationsPainterExampleState
    extends State<SolvoEquationsPainterExample> {
  final themeMode = ValueNotifier<ThemeMode>(ThemeMode.light);

  @override
  void dispose() {
    themeMode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<ThemeMode>(
      valueListenable: themeMode,
      builder: (context, value, child) {
        return MaterialApp(
          title: 'Solvo Equations Painter',
          theme: const SolvoTheme().toThemeData(),
          darkTheme: const SolvoTheme.dark().toThemeData(),
          themeMode: value,
          debugShowCheckedModeBanner: false,
          home: child,
        );
      },
      child: EquationsPage(
        themeMode: themeMode,
      ),
    );
  }
}
