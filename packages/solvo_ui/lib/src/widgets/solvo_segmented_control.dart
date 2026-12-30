import 'package:equatable/equatable.dart';
import 'package:material_ui/material_ui.dart';
import 'package:solvo_ui/src/extensions/build_context_theme.dart';
import 'package:solvo_ui/src/tokens/solvo_durations.dart';
import 'package:solvo_ui/src/tokens/solvo_radius.dart';
import 'package:solvo_ui/src/tokens/solvo_spacing.dart';

/// {@template solvo_segment}
/// One of the choices of a [SolvoSegmentedControl].
/// {@endtemplate}
class SolvoSegment<T> extends Equatable {
  /// {@macro solvo_segment}
  const new({
    required this.value,
    required this.label,
  });

  /// What the segment stands for. Must be unique within the control.
  final T value;

  /// The text shown on the segment.
  final String label;

  @override
  List<Object?> get props => [value, label];
}

/// {@template solvo_segmented_control}
/// A row of mutually exclusive choices, for a handful of short options.
///
/// The control doesn't keep its own state: it highlights [selected] and
/// reports taps on the other segments through [onChanged]. It is disabled
/// when [onChanged] is null.
///
/// By default it is as wide as its labels and scrolls sideways when they
/// don't fit. Set [expanded] to fill the available width with equal segments
/// instead.
///
/// ```dart
/// SolvoSegmentedControl<Rule>(
///   segments: const [
///     SolvoSegment(value: Rule.simpson, label: 'Simpson'),
///     SolvoSegment(value: Rule.midpoint, label: 'Midpoint'),
///   ],
///   selected: state.rule,
///   onChanged: (rule) => bloc.add(RuleChanged(rule)),
/// )
/// ```
/// {@endtemplate}
class SolvoSegmentedControl<T> extends StatelessWidget {
  /// {@macro solvo_segmented_control}
  const new({
    required this.segments,
    required this.selected,
    required this.onChanged,
    this.expanded = false,
    this.semanticsLabel,
    super.key,
  });

  /// The choices, in the order they are shown.
  final List<SolvoSegment<T>> segments;

  /// The value of the highlighted segment.
  final T selected;

  /// Called with the value of the tapped segment, unless it is already
  /// [selected].
  // ignore: unsafe_variance
  final ValueChanged<T>? onChanged;

  /// Whether the segments share the available width equally.
  ///
  /// The control must then have a bounded width.
  final bool expanded;

  /// What screen readers announce for the whole group, such as "Rule".
  final String? semanticsLabel;

  static const _disabledOpacity = 0.5;

  void _handleTap(T value) {
    if (value != selected) {
      onChanged?.call(value);
    }
  }

  @override
  Widget build(BuildContext context) {
    final enabled = onChanged != null;
    final row = Row(
      mainAxisSize: expanded ? MainAxisSize.max : MainAxisSize.min,
      spacing: SolvoSpacing.s4,
      children: segments.map((segment) {
        final child = _Segment(
          label: segment.label,
          selected: segment.value == selected,
          onTap: enabled ? () => _handleTap(segment.value) : null,
        );
        return expanded ? Expanded(child: child) : child;
      }).toList(),
    );

    return Semantics(
      container: true,
      explicitChildNodes: true,
      label: semanticsLabel,
      child: Opacity(
        opacity: enabled ? 1 : _disabledOpacity,
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: context.colors.surfaceMuted,
            borderRadius: SolvoBorderRadius.r12,
          ),
          child: Padding(
            padding: const EdgeInsets.all(SolvoSpacing.s4),
            child: expanded
                ? row
                : SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: row,
                  ),
          ),
        ),
      ),
    );
  }
}

class _Segment extends StatelessWidget {
  const new({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  static const _minHeight = 36.0;

  final String label;
  final bool selected;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return Semantics(
      container: true,
      button: true,
      selected: selected,
      enabled: onTap != null,
      inMutuallyExclusiveGroup: true,
      child: AnimatedContainer(
        duration: MediaQuery.disableAnimationsOf(context)
            ? Duration.zero
            : SolvoDurations.fast,
        curve: SolvoCurves.standard,
        decoration: BoxDecoration(
          color: selected
              ? colors.background
              : colors.background.withValues(alpha: 0),
          borderRadius: SolvoBorderRadius.r8,
          boxShadow: [
            if (selected)
              BoxShadow(
                color: colors.shadow.withValues(alpha: 0.12),
                offset: const Offset(0, 1),
              ),
          ],
        ),
        child: Material(
          type: MaterialType.transparency,
          child: InkWell(
            onTap: onTap,
            borderRadius: SolvoBorderRadius.r8,
            focusColor: colors.accentMuted,
            child: Container(
              constraints: const BoxConstraints(minHeight: _minHeight),
              padding: const EdgeInsets.symmetric(
                horizontal: SolvoSpacing.s12,
                vertical: SolvoSpacing.s8,
              ),
              child: Center(
                widthFactor: 1,
                heightFactor: 1,
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: context.textTheme.titleSmall?.copyWith(
                    color: selected ? colors.textHeading : colors.textPrimary,
                    fontWeight: selected ? FontWeight.w800 : FontWeight.w700,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
