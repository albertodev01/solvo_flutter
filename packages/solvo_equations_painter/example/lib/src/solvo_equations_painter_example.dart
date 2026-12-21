import 'package:material_ui/material_ui.dart';
import 'package:solvo_equations_painter_example/src/widgets/widgets.dart';
import 'package:solvo_ui/solvo_ui.dart';

/// {@template solvo_equations_painter_example}
/// The showcase app of `solvo_equations_painter`, styled with the Solvo UI
/// design system.
/// {@endtemplate}
class SolvoEquationsPainterExample extends StatelessWidget {
  /// {@macro solvo_equations_painter_example}
  const new({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Solvo Equations Painter',
      debugShowCheckedModeBanner: false,
      theme: const SolvoTheme().toThemeData(),
      home: const EquationsPage(),
    );
  }
}
