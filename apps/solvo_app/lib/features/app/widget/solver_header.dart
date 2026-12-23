import 'package:material_ui/material_ui.dart';
import 'package:solvo_app/features/app/model/app_destination.dart';
import 'package:solvo_app/l10n/l10n.dart';
import 'package:solvo_ui/solvo_ui.dart';

/// {@template solver_header}
/// The title and the tabs above every solver on phones, where the solvers
/// share a single item of the bottom bar.
/// {@endtemplate}
class SolverHeader extends StatelessWidget {
  /// {@macro solver_header}
  const new({
    required this.selected,
    required this.onSelected,
    super.key,
  });

  /// The solver on screen.
  final AppDestination selected;

  /// Called with the solver of the tapped tab.
  final ValueChanged<AppDestination> onSelected;

  @override
  Widget build(BuildContext context) {
    final title = DestinationGroup.solve.label(context.l10n);

    return Padding(
      padding: const EdgeInsets.fromLTRB(
        SolvoSpacing.s16,
        SolvoSpacing.s16,
        SolvoSpacing.s16,
        0,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: SolvoSpacing.s12,
        children: [
          Semantics(
            header: true,
            child: Text(title, style: context.textTheme.headlineMedium),
          ),
          SolvoSegmentedControl(
            segments: [
              SolvoSegment(
                value: AppDestination.polynomial,
                label: context.l10n.solverTabPolynomial,
              ),
              SolvoSegment(
                value: AppDestination.nonlinear,
                label: context.l10n.solverTabNonlinear,
              ),
              SolvoSegment(
                value: AppDestination.system,
                label: context.l10n.solverTabSystem,
              ),
            ],
            selected: selected,
            onChanged: onSelected,
            expanded: true,
            semanticsLabel: title,
          ),
        ],
      ),
    );
  }
}
