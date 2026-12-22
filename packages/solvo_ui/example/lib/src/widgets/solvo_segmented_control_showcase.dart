import 'package:flutter/widgets.dart';
import 'package:solvo_ui/solvo_ui.dart';

/// {@template solvo_segmented_control_showcase}
/// A showcase of the [SolvoSegmentedControl] component in the Solvo UI design
/// system.
/// {@endtemplate}
class SolvoSegmentedControlShowcase extends StatefulWidget {
  /// {@macro solvo_segmented_control_showcase}
  const new({super.key});

  @override
  State<SolvoSegmentedControlShowcase> createState() =>
      _SolvoSegmentedControlShowcaseState();
}

class _SolvoSegmentedControlShowcaseState
    extends State<SolvoSegmentedControlShowcase> {
  static const List<SolvoSegment<int>> _segments = [
    SolvoSegment(value: 0, label: 'Simpson'),
    SolvoSegment(value: 1, label: 'Midpoint'),
    SolvoSegment(value: 2, label: 'Trapezoid'),
  ];

  var _selected = 0;
  void _select(int value) {
    setState(
      () => _selected = value,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 480),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          spacing: SolvoSpacing.s24,
          children: [
            SolvoSegmentedControl(
              segments: _segments,
              selected: _selected,
              onChanged: _select,
              semanticsLabel: 'Rule',
            ),
            SolvoSegmentedControl(
              segments: _segments,
              selected: _selected,
              expanded: true,
              onChanged: _select,
              semanticsLabel: 'Rule, full width',
            ),
            SolvoSegmentedControl(
              segments: _segments,
              selected: _selected,
              onChanged: null,
              semanticsLabel: 'Rule, disabled',
            ),
          ],
        ),
      ),
    );
  }
}
