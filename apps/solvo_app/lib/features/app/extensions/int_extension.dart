/// Extension method on [int].
extension IntExtension on int {
  /// Writes this number with superscript digits, for exponents.
  String toSuperscript() => _translate('⁻⁰¹²³⁴⁵⁶⁷⁸⁹');

  /// Writes this number with subscript digits, for indices.
  String toSubscript() => _translate('₋₀₁₂₃₄₅₆₇₈₉');

  /// Replaces the minus sign and the digits with [symbols].
  String _translate(String symbols) {
    return toString()
        .split('')
        .map((character) => symbols['-0123456789'.indexOf(character)])
        .join();
  }
}
