import 'dart:math';

import 'package:flutter/widgets.dart';
import 'package:solvo_ui/solvo_ui.dart';

/// {@template solvo_feedback_showcase}
/// A showcase of the [SolvoFeedback] component in the Solvo UI design
/// system.
/// {@endtemplate}
class SolvoFeedbackShowcase extends StatelessWidget {
  /// {@macro solvo_feedback_showcase}
  const new({super.key});

  @override
  Widget build(BuildContext context) {
    return const Center(
      child: SingleChildScrollView(
        child: Padding(
          padding: EdgeInsets.symmetric(
            vertical: SolvoSpacing.s12,
          ),
          child: _Content(),
        ),
      ),
    );
  }
}

class _Content extends StatelessWidget {
  const new();

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        return ConstrainedBox(
          constraints: BoxConstraints(
            maxWidth: min<double>(800, constraints.maxWidth),
          ),
          child: const Column(
            spacing: SolvoSpacing.s24,
            mainAxisSize: MainAxisSize.min,
            children: [
              SolvoFeedback(
                variant: SolvoFeedbackVariant.success,
                title: 'Success',
                message: 'All is good',
              ),
              SolvoFeedback(
                variant: SolvoFeedbackVariant.warning,
                title: 'Warning',
                message: 'Something is not quite ok',
              ),
              SolvoFeedback(
                variant: SolvoFeedbackVariant.error,
                title: 'Error',
                message: 'There is something wrong',
              ),
            ],
          ),
        );
      },
    );
  }
}
