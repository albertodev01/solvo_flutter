import 'package:flutter/widgets.dart';
import 'package:solvo_ui/solvo_ui.dart';

/// {@template solvo_section_card_showcase}
/// A showcase of the [SolvoSectionCard] component in the Solvo UI design
/// system.
/// {@endtemplate}
class SolvoSectionCardShowcase extends StatelessWidget {
  /// {@macro solvo_section_card_showcase}
  const new({super.key});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: SingleChildScrollView(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 480),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            spacing: SolvoSpacing.s24,
            children: [
              const SolvoSectionCard(
                title: 'Title only',
                child: Text('The content of the section.'),
              ),
              SolvoSectionCard(
                title: 'With a trailing widget',
                trailing: SolvoChip(label: 'Action', onPressed: () {}),
                child: const Text('The content of the section.'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
