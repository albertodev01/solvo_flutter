import 'package:material_ui/material_ui.dart';
import 'package:solvo_app/features/integral/integral.dart';
import 'package:solvo_app/l10n/l10n.dart';
import 'package:solvo_ui/solvo_ui.dart';

/// {@template intervals_slider}
/// Chooses how many intervals the rules use.
///
/// It only stops at even numbers, because Simpson's rule needs them.
/// {@endtemplate}
class IntervalsSlider extends StatelessWidget {
  /// {@macro intervals_slider}
  const new({
    required this.intervals,
    required this.onChanged,
    super.key,
  });

  /// The current number of intervals.
  final int intervals;

  /// Called with the new number while the user drags the slider.
  final ValueChanged<int> onChanged;

  static const _step = 2;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final labelStyle = context.textTheme.labelMedium?.copyWith(
      fontSize: 13,
      fontWeight: FontWeight.w800,
    );

    return MergeSemantics(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: SolvoSpacing.s4,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  context.l10n.integralIntervalsLabel,
                  style: labelStyle,
                ),
              ),
              // The slider already announces its value.
              ExcludeSemantics(
                child: Text(
                  '$intervals',
                  style: labelStyle?.copyWith(
                    color: colors.textHeading,
                    fontSize: 15,
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
              ),
            ],
          ),
          Slider(
            value: intervals.toDouble(),
            min: IntegralState.minIntervals.toDouble(),
            max: IntegralState.maxIntervals.toDouble(),
            divisions:
                (IntegralState.maxIntervals - IntegralState.minIntervals) ~/
                _step,
            activeColor: colors.accent,
            inactiveColor: colors.border,
            padding: const EdgeInsets.symmetric(vertical: SolvoSpacing.s4),
            semanticFormatterCallback: (value) => '${value.round()}',
            onChanged: (value) => onChanged(value.round()),
          ),
        ],
      ),
    );
  }
}
