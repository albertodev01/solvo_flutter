import 'package:flutter/widgets.dart';
import 'package:solvo_ui/solvo_ui.dart';

/// {@template solvo_compact_text_field_showcase}
/// A showcase of the [SolvoCompactTextField] component in the Solvo UI design
/// system.
/// {@endtemplate}
class SolvoCompactTextFieldShowcase extends StatefulWidget {
  /// {@macro solvo_compact_text_field_showcase}
  const new({super.key});

  @override
  State<SolvoCompactTextFieldShowcase> createState() =>
      _SolvoCompactTextFieldShowcaseState();
}

class _SolvoCompactTextFieldShowcaseState
    extends State<SolvoCompactTextFieldShowcase> {
  static const _labels = ['x³', 'x²', 'x', 'Constant'];

  final _texts = ['1', '-1.5+2i', '1.25+3.75i', ''];

  @override
  Widget build(BuildContext context) {
    return Center(
      child: SingleChildScrollView(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 480),
          child: SolvoSectionCard(
            title: 'Coefficients',
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: SolvoSpacing.s16,
              children: [
                Row(
                  spacing: SolvoSpacing.s8,
                  children: _labels.indexed.map((entry) {
                    final (index, label) = entry;
                    return Expanded(
                      child: SolvoCompactTextField(
                        label: label,
                        text: _texts[index],
                        hintText: '0',
                        onChanged: (text) {
                          setState(() => _texts[index] = text);
                        },
                      ),
                    );
                  }).toList(),
                ),
                const SolvoCompactTextField(
                  label: 'With an error',
                  text: '2+',
                  errorText: 'Not a valid value',
                ),
                SolvoButton(
                  label: 'Clear',
                  onPressed: () {
                    setState(() => _texts.fillRange(0, _texts.length, ''));
                  },
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
