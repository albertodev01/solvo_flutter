import 'dart:math' as math;

import 'package:flutter/widgets.dart';
import 'package:solvo_app/core/layout/layout.dart';
import 'package:solvo_app/core/navigation/navigation.dart';
import 'package:solvo_app/features/home/home.dart';
import 'package:solvo_app/l10n/generated/app_localizations.dart';
import 'package:solvo_app/l10n/l10n.dart';
import 'package:solvo_ui/solvo_ui.dart';
import 'package:solvo_ui/tokens/solvo_palette.dart';

/// {@template tool_grid}
/// The cards of every tool, in as many columns as they fit.
/// {@endtemplate}
class ToolGrid extends StatelessWidget {
  /// {@macro tool_grid}
  const new({
    required this.compact,
    required this.onToolSelected,
    super.key,
  });

  /// Whether the page is on a phone, where the cards are smaller and there are
  /// two columns at most.
  final bool compact;

  /// Called with the tool of the tapped card.
  final ValueChanged<AppDestination> onToolSelected;

  static const _maxColumns = 3;
  static const _minCardWidth = 260.0;
  static const _compactMaxColumns = 2;
  static const _compactMinCardWidth = 150.0;

  int _columnsFor(double width, double gap) {
    final (maxColumns, minCardWidth) = compact
        ? (_compactMaxColumns, _compactMinCardWidth)
        : (_maxColumns, _minCardWidth);

    final fitting = (width + gap) ~/ (minCardWidth + gap);
    return math.max(1, math.min(fitting, maxColumns));
  }

  /// Every tool with its tint, description and description for phones.
  static List<(AppDestination, Color, String, String)> _toolsOf(
    AppLocalizations l10n,
  ) => [
    (
      AppDestination.polynomial,
      SolvoPalette.terracotta100,
      l10n.polynomialDescription,
      l10n.polynomialDescriptionShort,
    ),
    (
      AppDestination.nonlinear,
      SolvoPalette.gold100,
      l10n.nonlinearDescription,
      l10n.nonlinearDescriptionShort,
    ),
    (
      AppDestination.system,
      SolvoPalette.sage100,
      l10n.systemDescription,
      l10n.systemDescriptionShort,
    ),
    (
      AppDestination.plot,
      SolvoPalette.cream,
      l10n.plotDescription,
      l10n.plotDescriptionShort,
    ),
    (
      AppDestination.matrix,
      SolvoPalette.wheat,
      l10n.matrixDescription,
      l10n.matrixDescriptionShort,
    ),
    (
      AppDestination.integral,
      SolvoPalette.sand200,
      l10n.integralDescription,
      l10n.integralDescriptionShort,
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final gap = compact ? SolvoSpacing.s12 : SolvoSpacing.s16;
    final cards = _toolsOf(context.l10n).map((entry) {
      final (tool, tint, description, shortDescription) = entry;

      return ToolCard(
        tool: tool,
        tint: tint,
        description: compact ? shortDescription : description,
        compact: compact,
        onTap: () => onToolSelected(tool),
      );
    }).toList();

    return LayoutBuilder(
      builder: (context, constraints) => EqualHeightGrid(
        columns: _columnsFor(constraints.maxWidth, gap),
        gap: gap,
        children: cards,
      ),
    );
  }
}
