import 'package:flutter/widgets.dart';
import 'package:solvo_app/features/app/app.dart';
import 'package:solvo_app/features/system/system.dart';
import 'package:solvo_app/l10n/l10n.dart';
import 'package:solvo_solvers_repository/solvo_solvers_repository.dart';

/// {@template step_table}
/// The values of the unknowns after each step of an iterative method. The last
/// ones, which are the solution, stand out.
/// {@endtemplate}
class StepTable extends StatelessWidget {
  /// {@macro step_table}
  const new({
    required this.steps,
    this.scrollable = false,
    super.key,
  });

  /// The steps, after the starting values.
  final List<IterationStep> steps;

  /// Whether the steps scroll below the header when they don't fit, which
  /// needs a limited height.
  final bool scrollable;

  /// The largest number of unknowns whose values have the usual size.
  static const _maxWideSize = 3;

  /// How many digits the values have, to be readable without shrinking.
  static int _digitsFor({required bool isCompact, required bool isDense}) {
    return switch ((isCompact, isDense)) {
      (false, false) => resultDigits,
      (true, true) => 3,
      _ => 5,
    };
  }

  @override
  Widget build(BuildContext context) {
    final size = steps.first.values.length;
    final isCompact = WindowSize.of(context) == WindowSize.compact;
    final isDense = size > _maxWideSize;
    final digits = _digitsFor(isCompact: isCompact, isDense: isDense);

    return ResultTable(
      columnFlexes: [3, ...List.filled(size + 1, 5)],
      headers: [
        'n',
        ...List.generate(size, formatUnknown),
        context.l10n.systemChangeHeader,
      ],
      rows: steps.indexed.map((entry) {
        final (index, step) = entry;
        final isLast = index == steps.length - 1;

        return [
          '$index',
          ...step.formatValues(digits: digits),
          step.changeText,
        ].map((text) => (text: text, emphasized: isLast)).toList();
      }).toList(),
      scrollable: scrollable,
      dense: isCompact || isDense,
    );
  }
}
