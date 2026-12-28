import 'package:material_ui/material_ui.dart';
import 'package:solvo_app/features/polynomial/polynomial.dart';
import 'package:solvo_app/l10n/l10n.dart';
import 'package:solvo_ui/solvo_ui.dart';

/// Called with a new [degree], and with whether the user wants to change it
/// one at a time.
typedef DegreeCallback = void Function(
  int degree, {
  required bool isAnyDegree,
});

/// {@template degree_selector}
/// Chooses the degree of the equation: by its name up to four, or one at a
/// time with the last option, which starts from the current degree.
/// {@endtemplate}
class DegreeSelector extends StatelessWidget {
  /// {@macro degree_selector}
  const new({
    required this.degree,
    required this.isAnyDegree,
    required this.isWide,
    required this.onChanged,
    super.key,
  });

  /// The current degree.
  final int degree;

  /// Whether the last option is selected.
  final bool isAnyDegree;

  /// Whether the options fit in a single row. Otherwise, they are chips.
  final bool isWide;

  /// Called with the new degree.
  final DegreeCallback onChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    // The last option has no degree of its own.
    final options = <int?, String>{
      1: l10n.polynomialLinear,
      2: l10n.polynomialQuadratic,
      3: l10n.polynomialCubic,
      4: l10n.polynomialQuartic,
      null: l10n.polynomialAnyDegree,
    };
    final selected = isAnyDegree ? null : degree;

    void select(int? option) {
      onChanged(option ?? degree, isAnyDegree: option == null);
    }

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: SolvoSpacing.s16,
      children: [
        if (isWide)
          SolvoSegmentedControl<int?>(
            segments: options.entries.map((option) {
              return SolvoSegment(value: option.key, label: option.value);
            }).toList(),
            selected: selected,
            onChanged: select,
            expanded: true,
            semanticsLabel: l10n.polynomialDegreeLabel,
          )
        else
          Semantics(
            container: true,
            explicitChildNodes: true,
            label: l10n.polynomialDegreeLabel,
            child: Wrap(
              spacing: SolvoSpacing.s8,
              runSpacing: SolvoSpacing.s8,
              children: options.entries.map((option) {
                return SolvoChip(
                  label: option.value,
                  selected: option.key == selected,
                  onPressed: () => select(option.key),
                );
              }).toList(),
            ),
          ),
        if (isAnyDegree)
          _DegreeStepper(
            degree: degree,
            onChanged: (degree) => onChanged(degree, isAnyDegree: true),
          ),
      ],
    );
  }
}

/// The buttons that change the degree by one.
class _DegreeStepper extends StatelessWidget {
  const new({
    required this.degree,
    required this.onChanged,
  });

  /// Wide enough for the degree not to move the buttons.
  static const _valueWidth = 32.0;

  final int degree;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final textTheme = context.textTheme;

    return Row(
      spacing: SolvoSpacing.s8,
      children: [
        Expanded(
          child: Text(
            l10n.polynomialDegreeLabel,
            style: textTheme.titleSmall?.copyWith(
              color: context.colors.textHeading,
              fontWeight: FontWeight.w800,
            ),
          ),
        ),
        _StepButton(
          icon: Icons.remove_rounded,
          tooltip: l10n.polynomialLowerDegreeAction,
          onPressed: degree > PolynomialState.minDegree
              ? () => onChanged(degree - 1)
              : null,
        ),
        ConstrainedBox(
          constraints: const BoxConstraints(minWidth: _valueWidth),
          child: Semantics(
            liveRegion: true,
            child: Text(
              '$degree',
              textAlign: TextAlign.center,
              style: textTheme.titleLarge?.copyWith(
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
          ),
        ),
        _StepButton(
          icon: Icons.add_rounded,
          tooltip: l10n.polynomialRaiseDegreeAction,
          onPressed: degree < PolynomialState.maxDegree
              ? () => onChanged(degree + 1)
              : null,
        ),
      ],
    );
  }
}

class _StepButton extends StatelessWidget {
  const new({
    required this.icon,
    required this.tooltip,
    required this.onPressed,
  });

  static const _size = 44.0;

  final IconData icon;
  final String tooltip;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return IconButton(
      icon: Icon(icon),
      tooltip: tooltip,
      onPressed: onPressed,
      style: IconButton.styleFrom(
        backgroundColor: colors.surfaceMuted,
        disabledBackgroundColor: colors.surfaceMuted.withValues(alpha: 0.5),
        foregroundColor: colors.textHeading,
        disabledForegroundColor: colors.textDisabled,
        fixedSize: const Size.square(_size),
        shape: const RoundedRectangleBorder(
          borderRadius: SolvoBorderRadius.r12,
        ),
      ),
    );
  }
}
