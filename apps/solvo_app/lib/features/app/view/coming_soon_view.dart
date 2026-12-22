import 'package:flutter/widgets.dart';
import 'package:solvo_app/features/app/app.dart';
import 'package:solvo_app/l10n/l10n.dart';
import 'package:solvo_ui/solvo_ui.dart';

/// {@template coming_soon_view}
/// Stands in for the page of a tool that is not implemented yet.
/// {@endtemplate}
class ComingSoonView extends StatelessWidget {
  /// {@macro coming_soon_view}
  const new({
    required this.destination,
    super.key,
  });

  /// The tool this page stands in for.
  final AppDestination destination;

  @override
  Widget build(BuildContext context) {
    return ToolPage(
      destination: destination,
      child: SolvoSectionCard(
        title: context.l10n.comingSoonTitle,
        child: Text(context.l10n.comingSoonMessage),
      ),
    );
  }
}
