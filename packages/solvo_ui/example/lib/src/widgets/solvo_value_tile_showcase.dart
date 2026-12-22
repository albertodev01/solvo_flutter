import 'package:flutter/widgets.dart';
import 'package:solvo_ui/solvo_ui.dart';

/// {@template solvo_value_tile_showcase}
/// A showcase of the [SolvoValueTile] component in the Solvo UI design system.
/// {@endtemplate}
class SolvoValueTileShowcase extends StatelessWidget {
  /// {@macro solvo_value_tile_showcase}
  const new({super.key});

  @override
  Widget build(BuildContext context) {
    return const Center(
      child: SingleChildScrollView(
        child: SolvoSectionCard(
          title: 'Values',
          child: Wrap(
            spacing: SolvoSpacing.s8,
            runSpacing: SolvoSpacing.s8,
            children: [
              SolvoValueTile(
                label: 'Root',
                value: '0.7390851332',
                highlighted: true,
              ),
              SolvoValueTile(label: 'Steps', value: '4'),
              SolvoValueTile(
                label: 'Determinant',
                value: '43',
                size: SolvoValueTileSize.medium,
              ),
              SolvoValueTile(
                label: 'x₁',
                value: '-2',
                size: SolvoValueTileSize.large,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
