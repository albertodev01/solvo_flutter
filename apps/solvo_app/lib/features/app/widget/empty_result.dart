import 'package:flutter/widgets.dart';
import 'package:solvo_app/features/app/extensions/double_extension.dart';
import 'package:solvo_ui/solvo_ui.dart';

/// {@template empty_result}
/// Takes the place of the main result of a tool before the first calculation,
/// and says what to do.
/// {@endtemplate}
class EmptyResult extends StatelessWidget {
  /// {@macro empty_result}
  const new({
    required this.message,
    this.size = SolvoValueTileSize.medium,
    super.key,
  });

  /// What to do to get a result.
  final String message;

  /// {@macro solvo_value_tile_size}
  final SolvoValueTileSize size;

  @override
  Widget build(BuildContext context) {
    return SolvoValueTile(
      label: message,
      value: missingValue,
      size: size,
      highlighted: true,
    );
  }
}
