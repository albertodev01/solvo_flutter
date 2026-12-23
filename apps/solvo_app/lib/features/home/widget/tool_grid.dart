import 'dart:math' as math;

import 'package:flutter/widgets.dart';
import 'package:solvo_app/features/app/app.dart';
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
  static const _compactMinCardWidth = 170.0;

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
      builder: (context, constraints) => _EqualHeightRows(
        columns: _columnsFor(constraints.maxWidth, gap),
        gap: gap,
        children: cards,
      ),
    );
  }
}

/// Rows of equally wide children, each as tall as the tallest of its row.
///
/// Unlike with a `GridView`, the height follows the content, so longer
/// translations and larger fonts still fit.
class _EqualHeightRows extends StatelessWidget {
  const new({
    required this.columns,
    required this.gap,
    required this.children,
  });

  final int columns;
  final double gap;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final rowCount = (children.length / columns).ceil();

    return Column(
      spacing: gap,
      children: List.generate(rowCount, (row) {
        return IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: gap,
            children: List.generate(columns, (column) {
              final index = row * columns + column;

              return Expanded(
                child: index < children.length
                    ? children[index]
                    : const SizedBox.shrink(),
              );
            }),
          ),
        );
      }),
    );
  }
}
