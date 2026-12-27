import 'package:flutter/widgets.dart';
import 'package:solvo_ui/solvo_ui.dart';

/// {@template solvo_matrix_frame_showcase}
/// A showcase of the [SolvoMatrixFrame] component in the Solvo UI design
/// system.
/// {@endtemplate}
class SolvoMatrixFrameShowcase extends StatelessWidget {
  /// {@macro solvo_matrix_frame_showcase}
  const new({super.key});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: SingleChildScrollView(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 240),
          child: const SolvoMatrixFrame(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              spacing: SolvoSpacing.s8,
              children: [
                _Row(number: 1),
                _Row(number: 2),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// A row with two cells that can be edited.
class _Row extends StatelessWidget {
  const new({required this.number});

  final int number;

  @override
  Widget build(BuildContext context) {
    return Row(
      spacing: SolvoSpacing.s8,
      children: List.generate(
        2,
        (column) => Expanded(
          child: SolvoTextField(
            label: 'Row $number, column ${column + 1}',
            showLabel: false,
            hintText: '0',
            textAlign: TextAlign.center,
            dense: true,
          ),
        ),
      ),
    );
  }
}
