import 'package:flutter/widgets.dart';
import 'package:solvo_ui/solvo_ui.dart';

/// {@template solvo_note_showcase}
/// A showcase of the [SolvoNote] component in the Solvo UI design
/// system.
/// {@endtemplate}
class SolvoNoteShowcase extends StatelessWidget {
  /// {@macro solvo_note_showcase}
  const new({super.key});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: SingleChildScrollView(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 480),
          child: const SolvoSectionCard(
            title: 'Notes',
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: SolvoSpacing.s24,
              children: [
                SolvoNote(
                  'The function must have opposite signs at the ends of the '
                  'interval.',
                ),
                SolvoNote(
                  'You can also type complex values, such as 3+2i.',
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
