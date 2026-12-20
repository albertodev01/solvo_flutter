import 'package:flutter_svg/svg.dart';
import 'package:material_ui/material_ui.dart';

const _basePath = 'assets/';

/// {@template solvo_icons}
/// Catalog of SVG icons in the Solvo UI design system.
///
/// Each value maps to an asset and can be rendered with [toWidget].
/// {@endtemplate}
enum SolvoIcons {
  /// Solvo UI logo.
  logo;

  /// Returns a [Widget] that renders the icon on the screen
  Widget toWidget({
    Size size = const Size.square(16),
  }) {
    return switch (this) {
      SolvoIcons.logo => _SvgAsset(name: 'logo', size: size),
    };
  }
}

class _SvgAsset extends StatelessWidget {
  const new({
    required this.name,
    required this.size,
  });

  final String name;
  final Size size;

  @override
  Widget build(BuildContext context) {
    return SizedBox.fromSize(
      size: size,
      child: SvgPicture.asset(
        '$_basePath$name.svg',
        width: size.width,
        height: size.height,
        package: 'solvo_ui',
      ),
    );
  }
}
