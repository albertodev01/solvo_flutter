import 'package:flutter/widgets.dart';
import 'package:solvo_ui/solvo_ui.dart';

/// {@template solvo_text_field_showcase}
/// A showcase of the [SolvoTextField] component in the Solvo UI design system.
/// {@endtemplate}
class SolvoTextFieldShowcase extends StatelessWidget {
  /// {@macro solvo_text_field_showcase}
  const new({super.key});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: SingleChildScrollView(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 480),
          child: const Column(
            mainAxisSize: MainAxisSize.min,
            spacing: SolvoSpacing.s24,
            children: [
              SolvoTextField(
                label: 'Equation',
                prefix: 'f(x) =',
                suffix: '= 0',
                hintText: 'cos(x) - x',
              ),
              SolvoTextField(
                label: 'With an error',
                errorText: 'Check the expression',
              ),
              SolvoTextField(
                label: 'Disabled',
                prefix: 'n =',
                enabled: false,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
