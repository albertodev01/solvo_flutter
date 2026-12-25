import 'dart:ui' show PointerDeviceKind;

import 'package:material_ui/material_ui.dart';
import 'package:solvo_app/features/plot/plot.dart';
import 'package:solvo_app/l10n/l10n.dart';
import 'package:solvo_ui/solvo_ui.dart';

/// {@template functions_sheet}
/// The functions of the plot in a sheet over the graph, on phones.
///
/// It can be dragged up when there are many functions. It never gets smaller
/// than [minSize], because the graph only uses the space above it.
/// {@endtemplate}
class FunctionsSheet extends StatelessWidget {
  /// {@macro functions_sheet}
  const new({
    required this.list,
    required this.onAdd,
    super.key,
  });

  /// {@macro function_list}
  final FunctionList list;

  /// Called when the user wants to type a new function.
  final VoidCallback onAdd;

  /// The part of the available height the sheet starts from.
  static const minSize = 0.25;

  /// The radius of the top corners.
  static const double cornerRadius = SolvoRadius.r24;

  /// The maximum height of the sheet.
  static const _maxSize = 0.90;

  static final Set<PointerDeviceKind> _kDeviceTypes = PointerDeviceKind.values
      .toSet();

  @override
  Widget build(BuildContext context) {
    final scrollBehavior = ScrollConfiguration.of(context);

    return DraggableScrollableSheet(
      initialChildSize: minSize,
      maxChildSize: _maxSize,
      snap: true,
      builder: (context, scrollController) => Material(
        color: context.colors.surface,
        clipBehavior: Clip.antiAlias,
        borderRadius: const BorderRadius.vertical(
          top: Radius.circular(cornerRadius),
        ),
        child: ScrollConfiguration(
          behavior: scrollBehavior.copyWith(
            dragDevices: _kDeviceTypes,
          ),
          child: SingleChildScrollView(
            controller: scrollController,
            padding: const EdgeInsets.fromLTRB(
              SolvoSpacing.s16,
              SolvoSpacing.s8,
              SolvoSpacing.s16,
              SolvoSpacing.s16,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: SolvoSpacing.s12,
              children: [
                const _DragHandle(),
                _Header(onAdd: onAdd),
                list,
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _DragHandle extends StatelessWidget {
  const new();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Container(
        width: SolvoSpacing.s40,
        height: SolvoSpacing.s4,
        decoration: BoxDecoration(
          color: context.colors.border,
          borderRadius: SolvoBorderRadius.rFull,
        ),
      ),
    );
  }
}

class _Header extends StatelessWidget {
  const new({
    required this.onAdd,
  });

  final VoidCallback onAdd;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;

    return Row(
      spacing: SolvoSpacing.s12,
      children: [
        Expanded(
          child: Semantics(
            header: true,
            child: Text(
              l10n.plotFunctionsTitle,
              style: context.textTheme.titleLarge,
            ),
          ),
        ),
        SolvoButton(
          label: l10n.plotAddActionShort,
          icon: Icons.add,
          variant: SolvoButtonVariant.accent,
          onPressed: onAdd,
        ),
      ],
    );
  }
}
