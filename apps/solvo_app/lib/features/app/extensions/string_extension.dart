/// Extension method on [String].
extension StringExtension on String {
  /// Rewrites this text in the syntax of the `equations` package, without
  /// checking that it is valid.
  ///
  /// It accepts what people type or paste from a document: `|x|`, `.5`, a
  /// comma as the decimal separator and the typographic signs for minus, times
  /// and divided by.
  String toExpression() {
    return trim()
        .replaceAll(RegExp('[-–]'), '-')
        .replaceAll(RegExp('[×·]'), '*')
        .replaceAll('÷', '/')
        .replaceAll(',', '.')
        .replaceAllMapped(RegExp(r'(?<!\d)\.(?=\d)'), (_) => '0.')
        .replaceAllMapped(
          RegExp(r'\|([^|]+)\|'),
          (match) => 'abs(${match.group(1)})',
        );
  }
}
