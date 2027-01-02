/// @docImport 'package:solvo_app/features/plot/plot.dart';
library;

import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import 'package:solvo_app/l10n/l10n.dart';
import 'package:solvo_ui/solvo_ui.dart';

/// {@template functions_panel}
/// The functions of the plot in a panel over the graph, on phones and tablets.
///
/// It is as tall as the functions until it covers about half of the space above
/// the keyboard: then they scroll below the title and the buttons.
/// {@endtemplate}
class FunctionsPanel extends StatelessWidget {
  /// {@macro functions_panel}
  const new({
    required this.list,
    required this.onAdd,
    required this.onDone,
    super.key,
  });

  /// The [FunctionList].
  final Widget list;

  /// Called when the user wants to type a new function; null when there is no
  /// room for it.
  final VoidCallback? onAdd;

  /// Called when the user wants to go back to the graph.
  final VoidCallback onDone;

  /// The part of the space above the keyboard that the panel can cover.
  static const maxHeightFraction = 0.55;

  /// The height that the panel can always have, if there is enough space. On
  /// phones held sideways, the keyboard would leave no room for the functions.
  static const _minMaxHeight = 240.0;

  /// Creates the route that shows the panel returned by [builder].
  ///
  /// The graph behind it stays bright, because the curves change while the user
  /// types. The panel can't be dragged, because the same gesture scrolls the
  /// functions.
  static ModalBottomSheetRoute<void> createRoute(
    BuildContext context, {
    required WidgetBuilder builder,
  }) {
    final colors = context.colors;

    return ModalBottomSheetRoute<void>(
      builder: builder,
      isScrollControlled: true,
      enableDrag: false,
      modalBarrierColor: Colors.transparent,
      barrierLabel: context.l10n.plotDoneAction,
      backgroundColor: colors.surface,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        side: BorderSide(color: colors.border),
        borderRadius: const BorderRadius.vertical(
          top: Radius.circular(SolvoRadius.r24),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    // It is zero where the page is already smaller because of the keyboard.
    final keyboardHeight = MediaQuery.viewInsetsOf(context).bottom;

    return Padding(
      padding: EdgeInsets.only(bottom: keyboardHeight),
      child: LayoutBuilder(
        builder: (context, constraints) => ConstrainedBox(
          constraints: BoxConstraints(
            maxHeight: math.max(
              constraints.maxHeight * maxHeightFraction,
              math.min(constraints.maxHeight, _minMaxHeight),
            ),
          ),
          child: SafeArea(
            top: false,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(
                    SolvoSpacing.s16,
                    SolvoSpacing.s16,
                    SolvoSpacing.s16,
                    SolvoSpacing.s12,
                  ),
                  child: _Header(onAdd: onAdd, onDone: onDone),
                ),
                Flexible(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.fromLTRB(
                      SolvoSpacing.s16,
                      0,
                      SolvoSpacing.s16,
                      SolvoSpacing.s16,
                    ),
                    child: list,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// The buttons go below the title when a large text leaves no room for them.
class _Header extends StatelessWidget {
  const new({
    required this.onAdd,
    required this.onDone,
  });

  final VoidCallback? onAdd;
  final VoidCallback onDone;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;

    return Wrap(
      alignment: WrapAlignment.spaceBetween,
      crossAxisAlignment: WrapCrossAlignment.center,
      spacing: SolvoSpacing.s8,
      runSpacing: SolvoSpacing.s8,
      children: [
        Semantics(
          header: true,
          child: Text(
            l10n.plotFunctionsTitle,
            style: context.textTheme.titleLarge,
          ),
        ),
        Wrap(
          spacing: SolvoSpacing.s8,
          runSpacing: SolvoSpacing.s8,
          children: [
            SolvoButton(
              label: l10n.plotAddActionShort,
              variant: SolvoButtonVariant.outline,
              onPressed: onAdd,
            ),
            SolvoButton(
              label: l10n.plotDoneAction,
              variant: SolvoButtonVariant.accent,
              onPressed: onDone,
            ),
          ],
        ),
      ],
    );
  }
}
