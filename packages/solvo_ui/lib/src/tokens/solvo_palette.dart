/// @docImport 'package:solvo_ui/solvo_ui.dart';
library;

import 'package:flutter/painting.dart';

/// The raw colors of the Solvo UI design system.
///
/// `solvo_ui.dart` doesn't export this class because consumers should read
/// colors from [SolvoColors] via `context.colors`. The palette is warm and
/// deliberately avoids very bright or very dark values.
abstract final class SolvoPalette {
  /// Value: #FAF8F0
  static const sand50 = Color(0xFFFAF8F0);

  /// Value: #F1F0E5
  static const sand100 = Color(0xFFF1F0E5);

  /// Value: #E9E7D9
  static const sand200 = Color(0xFFE9E7D9);

  /// Value: #DBD5C5
  static const sand300 = Color(0xFFDBD5C5);

  /// Value: #BDAC97
  static const stone300 = Color(0xFFBDAC97);

  /// Value: #9C8978
  static const stone500 = Color(0xFF9C8978);

  /// Value: #8A7A69
  static const stone600 = Color(0xFF8A7A69);

  /// Value: #756452
  static const stone700 = Color(0xFF756452);

  /// Value: #594B3F
  static const stone750 = Color(0xFF594B3F);

  /// Value: #3F342B
  static const stone800 = Color(0xFF3F342B);

  /// Value: #2B241E
  static const stone900 = Color(0xFF2B241E);

  /// Value: #1F1915
  static const stone950 = Color(0xFF1F1915);

  /// Value: #EEE4DA
  static const cream = Color(0xFFEEE4DA);

  /// Value: #EBD8B6
  static const wheat = Color(0xFFEBD8B6);

  /// Value: #F1AE70
  static const apricot = Color(0xFFF1AE70);

  /// Value: #F58E5A
  static const coral = Color(0xFFF58E5A);

  /// Value: #A05F37
  static const ember = Color(0xFFA05F37);

  /// Value: #E3ECD9
  static const sage100 = Color(0xFFE3ECD9);

  /// Value: #8FAF7E
  static const sage400 = Color(0xFF8FAF7E);

  /// Value: #546F46
  static const sage700 = Color(0xFF546F46);

  /// Value: #2C3826
  static const sage900 = Color(0xFF2C3826);

  /// Value: #F7EBC8
  static const gold100 = Color(0xFFF7EBC8);

  /// Value: #E9C46A
  static const gold400 = Color(0xFFE9C46A);

  /// Value: #85641C
  static const gold700 = Color(0xFF85641C);

  /// Value: #43361A
  static const gold900 = Color(0xFF43361A);

  /// Value: #F6DDD3
  static const terracotta100 = Color(0xFFF6DDD3);

  /// Value: #D9705A
  static const terracotta400 = Color(0xFFD9705A);

  /// Value: #A14935
  static const terracotta700 = Color(0xFFA14935);

  /// Value: #4C281E
  static const terracotta900 = Color(0xFF4C281E);

  /// Value: #5B8DB8
  static const blue500 = Color(0xFF5B8DB8);

  /// Value: #9A6596
  static const plum500 = Color(0xFF9A6596);

  /// Value: #FFFFFF
  static const white = Color(0xFFFFFFFF);

  /// Value: #14100D
  static const ink = Color(0xFF14100D);
}
