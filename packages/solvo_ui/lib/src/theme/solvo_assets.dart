import 'package:flutter_svg/svg.dart';
import 'package:material_ui/material_ui.dart';

const _basePath = 'assets/svg/';

/// {@template solvo_icons}
/// Catalog of SVG icons in the Solvo UI design system. Each value maps to an
/// asset and can be rendered with [toWidget]. For example:
///
/// ```dart
/// SolvoIcons.polynomial.toWidget(
///   size: const Size.square(20),
///   color: context.colors.accent,
/// )
/// ```
/// {@endtemplate}
enum SolvoIcons {
  /// Solvo UI logo, always painted in its own colors.
  logo,

  /// The home page.
  home,

  /// The polynomial equations tool.
  polynomial,

  /// The nonlinear equations tool.
  nonlinear,

  /// The systems of equations tool.
  system,

  /// The function plot tool.
  plot,

  /// The matrix analysis tool.
  matrix,

  /// The definite integrals tool.
  integral,

  /// Past calculations.
  history,

  /// The app settings.
  settings;

  /// Returns a [Widget] that renders the icon on the screen.
  ///
  /// Line icons are painted in [color] or, when it is null, in the color of
  /// the ambient [IconTheme]. The [logo] ignores [color].
  Widget toWidget({
    Size size = const Size.square(16),
    Color? color,
  }) {
    return switch (this) {
      SolvoIcons.logo => _SvgAsset(name: name, size: size),
      _ => _LineIcon(name: name, size: size, color: color),
    };
  }
}

/// A single-color icon that follows the ambient [IconTheme] by default.
class _LineIcon extends StatelessWidget {
  const new({
    required this.name,
    required this.size,
    required this.color,
  });

  final String name;
  final Size size;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    return _SvgAsset(
      name: name,
      size: size,
      color: color ?? IconTheme.of(context).color,
    );
  }
}

class _SvgAsset extends StatelessWidget {
  const new({
    required this.name,
    required this.size,
    this.color,
  });

  final String name;
  final Size size;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final color = this.color;

    return SizedBox.fromSize(
      size: size,
      child: SvgPicture.asset(
        '$_basePath$name.svg',
        width: size.width,
        height: size.height,
        package: 'solvo_ui',
        colorFilter: color == null
            ? null
            : ColorFilter.mode(color, BlendMode.srcIn),
      ),
    );
  }
}
