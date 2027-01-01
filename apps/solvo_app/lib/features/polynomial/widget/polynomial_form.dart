import 'package:material_ui/material_ui.dart';
import 'package:solvo_app/core/input/input.dart';
import 'package:solvo_app/core/layout/layout.dart';
import 'package:solvo_app/features/polynomial/polynomial.dart';
import 'package:solvo_app/l10n/l10n.dart';
import 'package:solvo_solvers_repository/solvo_solvers_repository.dart';
import 'package:solvo_ui/solvo_ui.dart';

/// Called when the user types [text] for the coefficient of `x` to the
/// [power].
typedef CoefficientCallback = void Function(int power, String text);

/// {@template polynomial_form}
/// The degree and the coefficients of the equation, with the button that
/// solves it.
/// {@endtemplate}
class PolynomialForm extends StatelessWidget {
  /// {@macro polynomial_form}
  const new({
    required this.degree,
    required this.isAnyDegree,
    required this.equation,
    required this.texts,
    required this.invalidPowers,
    required this.isWide,
    required this.onDegreeChanged,
    required this.onCoefficientEdited,
    required this.onCleared,
    required this.onSubmitted,
    super.key,
  });

  /// The degree of the equation.
  final int degree;

  /// Whether the degree changes one at a time.
  final bool isAnyDegree;

  /// The equation typed so far.
  final String equation;

  /// What the user typed for the coefficient of each power of `x`. Those never
  /// edited are missing.
  final Map<int, String> texts;

  /// The powers whose coefficients show an error.
  final Set<int> invalidPowers;

  /// Whether the form has at least [wideWidth].
  final bool isWide;

  /// Called with the new degree.
  final DegreeCallback onDegreeChanged;

  /// Called on every edit of a coefficient.
  final CoefficientCallback onCoefficientEdited;

  /// Called to empty all the coefficients.
  final VoidCallback onCleared;

  /// Called when the user asks for the roots.
  final VoidCallback onSubmitted;

  /// The smallest width with the names of the degrees in a single row, in
  /// every language.
  static const wideWidth = 540.0;

  /// Long equations are smaller, so that they take fewer lines.
  double get _equationFontSize {
    final isShort = degree <= PolynomialState.maxNamedDegree;
    if (isWide) {
      return isShort ? SolvoFontSizes.f26 : SolvoFontSizes.f20;
    }
    return isShort ? SolvoFontSizes.f22 : SolvoFontSizes.f18;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;

    return SolvoSectionCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        spacing: SolvoSpacing.s16,
        children: [
          DegreeSelector(
            degree: degree,
            isAnyDegree: isAnyDegree,
            isWide: isWide,
            onChanged: onDegreeChanged,
          ),
          _EquationPreview(
            equation: equation,
            fontSize: _equationFontSize,
          ),
          _Coefficients(form: this),
          if (invalidPowers.isEmpty)
            SolvoNote(
              l10n.polynomialInputHint,
              textAlign: TextAlign.center,
            )
          else
            SolvoFeedback(
              variant: SolvoFeedbackVariant.error,
              title: l10n.polynomialInvalidTitle,
              message: l10n.inputMessageOf(
                invalidPowers.map((power) => texts[power] ?? ''),
                otherwise: l10n.polynomialInvalidMessage,
              ),
            ),
          Row(
            spacing: SolvoSpacing.s8,
            children: [
              SolvoButton(
                label: l10n.polynomialClearAction,
                variant: SolvoButtonVariant.outline,
                onPressed: onCleared,
              ),
              Expanded(
                child: SolvoButton(
                  label: l10n.polynomialSubmitAction,
                  variant: SolvoButtonVariant.accent,
                  onPressed: onSubmitted,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// The equation as it is written by hand.
class _EquationPreview extends StatelessWidget {
  const new({
    required this.equation,
    required this.fontSize,
  });

  final String equation;
  final double fontSize;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: context.colors.background,
        borderRadius: SolvoBorderRadius.r12,
      ),
      child: Padding(
        padding: const EdgeInsets.all(SolvoSpacing.s16),
        child: Text(
          equation,
          textAlign: TextAlign.center,
          style: context.textTheme.headlineSmall?.copyWith(
            fontSize: fontSize,
            fontWeight: FontWeight.w800,
            fontFeatures: const [FontFeature.tabularFigures()],
          ),
        ),
      ),
    );
  }
}

/// The fields of the coefficients of a [PolynomialForm], from the highest
/// power.
class _Coefficients extends StatelessWidget {
  const new({required this.form});

  /// How many fields there are in a row of a wide form.
  static const _wideColumns = 5;

  /// How many fields fit in a single row of a narrow form.
  static const _maxNarrowRow = 4;

  /// How many fields there are in each of several rows of a narrow form.
  static const _narrowColumns = 3;

  final PolynomialForm form;

  int _columnsFor(int count) {
    if (form.isWide) {
      return count < _wideColumns ? count : _wideColumns;
    }
    return count <= _maxNarrowRow ? count : _narrowColumns;
  }

  @override
  Widget build(BuildContext context) {
    final PolynomialForm(:degree, :texts, :invalidPowers) = form;
    final l10n = context.l10n;

    return EqualHeightGrid(
      columns: _columnsFor(degree + 1),
      gap: SolvoSpacing.s8,
      children: List.generate(degree + 1, (index) {
        final power = degree - index;
        final text = texts[power] ?? '';

        return SolvoCompactTextField(
          label: power == 0 ? l10n.polynomialConstantLabel : formatPower(power),
          text: text,
          // The first coefficient can't be zero.
          hintText: index == 0 ? '1' : '0',
          errorText: invalidPowers.contains(power)
              ? l10n.inputErrorOf(
                  text,
                  otherwise: l10n.polynomialInvalidCoefficient,
                )
              : null,
          onChanged: (text) => form.onCoefficientEdited(power, text),
          onSubmitted: (_) => form.onSubmitted(),
        );
      }),
    );
  }
}
