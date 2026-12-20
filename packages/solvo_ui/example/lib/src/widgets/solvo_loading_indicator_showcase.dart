import 'package:flutter/widgets.dart';
import 'package:solvo_ui/solvo_ui.dart';

/// {@template solvo_loading_indicator_showcase}
/// A showcase of the [SolvoLoadingIndicator] component in the Solvo UI
/// design system.
/// {@endtemplate}
class SolvoLoadingIndicatorShowcase extends StatelessWidget {
  /// {@macro solvo_loading_indicator_showcase}
  const new({super.key});

  @override
  Widget build(BuildContext context) {
    return const Center(
      child: SolvoLoadingIndicator(),
    );
  }
}
