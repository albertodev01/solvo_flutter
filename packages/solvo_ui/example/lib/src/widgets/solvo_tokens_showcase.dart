import 'package:material_ui/material_ui.dart';
import 'package:solvo_ui/solvo_ui.dart';

/// {@template solvo_tokens_showcase}
/// A showcase of the core tokens in the Solvo UI design system.
/// {@endtemplate}
class SolvoTokensShowcase extends StatelessWidget {
  /// {@macro solvo_tokens_showcase}
  const new({super.key});

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final labelStyle = TextStyle(
      fontSize: 13,
      fontWeight: FontWeight.w800,
      letterSpacing: 0.08 * 13,
      color: colors.textSecondary,
    );
    final monoStyle = TextStyle(
      fontFamily: 'monospace',
      fontSize: 12.5,
      fontWeight: FontWeight.w600,
      color: colors.textSecondary,
    );
    final sectionTitleStyle = TextStyle(
      fontSize: 26,
      fontWeight: FontWeight.w800,
      color: colors.textPrimary,
    );

    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(
        vertical: SolvoSpacing.s24,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: SolvoSpacing.s48,
        children: [
          _PaletteSection(
            colors: colors,
            sectionTitleStyle: sectionTitleStyle,
            labelStyle: labelStyle,
            monoStyle: monoStyle,
          ),
          _RolesSection(
            colors: colors,
            sectionTitleStyle: sectionTitleStyle,
            monoStyle: monoStyle,
          ),
          _TypographySection(
            colors: colors,
            sectionTitleStyle: sectionTitleStyle,
            monoStyle: monoStyle,
          ),
          _RadiusMotionSection(
            colors: colors,
            sectionTitleStyle: sectionTitleStyle,
            labelStyle: labelStyle,
            monoStyle: monoStyle,
          ),
        ],
      ),
    );
  }
}

class _PaletteSection extends StatelessWidget {
  const new({
    required this.colors,
    required this.sectionTitleStyle,
    required this.labelStyle,
    required this.monoStyle,
  });

  final SolvoColors colors;
  final TextStyle sectionTitleStyle;
  final TextStyle labelStyle;
  final TextStyle monoStyle;

  static const _groups = <(String, List<(String, Color)>)>[
    (
      'Sand · backgrounds',
      [
        ('sand50', SolvoPalette.sand50),
        ('sand100', SolvoPalette.sand100),
        ('sand200', SolvoPalette.sand200),
        ('sand300', SolvoPalette.sand300),
      ],
    ),
    (
      'Stone · surfaces and text',
      [
        ('stone300', SolvoPalette.stone300),
        ('stone500', SolvoPalette.stone500),
        ('stone600', SolvoPalette.stone600),
        ('stone700', SolvoPalette.stone700),
        ('stone750', SolvoPalette.stone750),
        ('stone800', SolvoPalette.stone800),
        ('stone900', SolvoPalette.stone900),
        ('stone950', SolvoPalette.stone950),
      ],
    ),
    (
      'Warm accents',
      [
        ('cream', SolvoPalette.cream),
        ('wheat', SolvoPalette.wheat),
        ('apricot', SolvoPalette.apricot),
        ('coral', SolvoPalette.coral),
        ('ember', SolvoPalette.ember),
      ],
    ),
    (
      'Sage · success',
      [
        ('sage100', SolvoPalette.sage100),
        ('sage400', SolvoPalette.sage400),
        ('sage700', SolvoPalette.sage700),
        ('sage900', SolvoPalette.sage900),
      ],
    ),
    (
      'Gold · warning',
      [
        ('gold100', SolvoPalette.gold100),
        ('gold400', SolvoPalette.gold400),
        ('gold700', SolvoPalette.gold700),
        ('gold900', SolvoPalette.gold900),
      ],
    ),
    (
      'Terracotta · error',
      [
        ('terracotta100', SolvoPalette.terracotta100),
        ('terracotta400', SolvoPalette.terracotta400),
        ('terracotta700', SolvoPalette.terracotta700),
        ('terracotta900', SolvoPalette.terracotta900),
      ],
    ),
    (
      'Cool · curves',
      [
        ('blue500', SolvoPalette.blue500),
        ('plum500', SolvoPalette.plum500),
      ],
    ),
    (
      'Base',
      [
        ('white', SolvoPalette.white),
        ('ink', SolvoPalette.ink),
      ],
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      spacing: SolvoSpacing.s20,
      children: [
        Text(
          'Raw palette',
          style: sectionTitleStyle,
          textAlign: TextAlign.center,
        ),
        for (final (groupName, swatches) in _groups) ...[
          Text(
            groupName.toUpperCase(),
            style: labelStyle,
            textAlign: TextAlign.center,
          ),
          Wrap(
            spacing: SolvoSpacing.s12,
            runSpacing: SolvoSpacing.s12,
            alignment: WrapAlignment.center,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              for (final (name, color) in swatches)
                _SwatchTile(
                  name: name,
                  color: color,
                  colors: colors,
                  monoStyle: monoStyle,
                ),
            ],
          ),
        ],
      ],
    );
  }
}

class _SwatchTile extends StatelessWidget {
  const new({
    required this.name,
    required this.color,
    required this.colors,
    required this.monoStyle,
  });

  final String name;
  final Color color;
  final SolvoColors colors;
  final TextStyle monoStyle;

  String _hex(Color color) {
    final rgb = color.toARGB32() & 0xFFFFFF;
    return '#${rgb.toRadixString(16).padLeft(6, '0').toUpperCase()}';
  }

  @override
  Widget build(BuildContext context) {
    final ratio = _contrastRatio(color, SolvoPalette.white);

    return SizedBox(
      width: 150,
      child: ClipRRect(
        borderRadius: SolvoBorderRadius.r12,
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: context.colorScheme.surfaceContainerLowest,
            border: Border.all(color: colors.border),
            borderRadius: SolvoBorderRadius.r12,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Container(
                height: 76,
                color: color,
                alignment: Alignment.bottomRight,
                padding: const EdgeInsets.all(SolvoSpacing.s8),
                child: DecoratedBox(
                  decoration: const BoxDecoration(
                    color: Color(0xBFFFFFFF),
                    borderRadius: SolvoBorderRadius.rFull,
                  ),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 7,
                      vertical: 2,
                    ),
                    child: Text(
                      '${ratio.toStringAsFixed(1)}:1',
                      style: const TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w800,
                        color: SolvoPalette.stone700,
                      ),
                    ),
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(10, 8, 10, 10),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      name,
                      style: TextStyle(
                        fontWeight: FontWeight.w800,
                        fontSize: 14,
                        color: colors.textPrimary,
                      ),
                    ),
                    Text(_hex(color), style: monoStyle),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _RolesSection extends StatelessWidget {
  const new({
    required this.colors,
    required this.sectionTitleStyle,
    required this.monoStyle,
  });

  final SolvoColors colors;
  final TextStyle sectionTitleStyle;
  final TextStyle monoStyle;

  @override
  Widget build(BuildContext context) {
    final roles = <(String, Color, Color)>[
      (
        'background / textHeading',
        colors.background,
        colors.textHeading,
      ),
      (
        'background / textPrimary',
        colors.background,
        colors.textPrimary,
      ),
      (
        'background / textSecondary',
        colors.background,
        colors.textSecondary,
      ),
      (
        'surface / textPrimary',
        colors.surface,
        colors.textPrimary,
      ),
      (
        'surfaceMuted / textPrimary',
        colors.surfaceMuted,
        colors.textPrimary,
      ),
      (
        'inverseSurface / onInverseSurface',
        colors.inverseSurface,
        colors.onInverseSurface,
      ),
      (
        'inverseSurface / onInverseSurfaceMuted',
        colors.inverseSurface,
        colors.onInverseSurfaceMuted,
      ),
      (
        'primary / onPrimary',
        colors.primary,
        colors.onPrimary,
      ),
      (
        'secondary / onSecondary',
        colors.secondary,
        colors.onSecondary,
      ),
      (
        'accent / onAccent',
        colors.accent,
        colors.onAccent,
      ),
      (
        'accentMuted / onAccentMuted',
        colors.accentMuted,
        colors.onAccentMuted,
      ),
      (
        'disabled / onDisabled',
        colors.disabled,
        colors.onDisabled,
      ),
      (
        'success / onSuccess',
        colors.success,
        colors.onSuccess,
      ),
      (
        'successContainer / onSuccessContainer',
        colors.successContainer,
        colors.onSuccessContainer,
      ),
      (
        'warning / onWarning',
        colors.warning,
        colors.onWarning,
      ),
      (
        'warningContainer / onWarningContainer',
        colors.warningContainer,
        colors.onWarningContainer,
      ),
      (
        'error / onError',
        colors.error,
        colors.onError,
      ),
      (
        'errorContainer / onErrorContainer',
        colors.errorContainer,
        colors.onErrorContainer,
      ),
      ('tintSand / onTint', colors.tintSand, colors.onTint),
      ('tintCream / onTint', colors.tintCream, colors.onTint),
      ('tintWheat / onTint', colors.tintWheat, colors.onTint),
      ('tintTerracotta / onTint', colors.tintTerracotta, colors.onTint),
      ('tintGold / onTint', colors.tintGold, colors.onTint),
      ('tintSage / onTint', colors.tintSage, colors.onTint),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: SolvoSpacing.s20,
      children: [
        Text(
          'Semantic roles',
          style: sectionTitleStyle,
          textAlign: TextAlign.center,
        ),
        ClipRRect(
          borderRadius: SolvoBorderRadius.r16,
          child: Container(
            margin: const EdgeInsets.symmetric(
              horizontal: SolvoRadius.r12,
            ),
            decoration: BoxDecoration(
              color: context.colorScheme.surfaceContainerLowest,
              border: Border.all(color: colors.border),
              borderRadius: SolvoBorderRadius.r16,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: List<Widget>.generate(roles.length, (index) {
                return _RoleRow(
                  role: roles[index],
                  colors: colors,
                  isLast: index == roles.length - 1,
                );
              }),
            ),
          ),
        ),
      ],
    );
  }
}

class _RoleRow extends StatelessWidget {
  const new({
    required this.role,
    required this.colors,
    required this.isLast,
  });

  final (String, Color, Color) role;
  final SolvoColors colors;
  final bool isLast;

  @override
  Widget build(BuildContext context) {
    final (name, bg, fg) = role;

    return DecoratedBox(
      decoration: BoxDecoration(
        border: isLast
            ? null
            : Border(bottom: BorderSide(color: colors.surfaceMuted)),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: SolvoSpacing.s16,
          vertical: SolvoSpacing.s12,
        ),
        child: Row(
          spacing: SolvoSpacing.s16,
          children: [
            Expanded(
              child: Text(
                name,
                textAlign: TextAlign.right,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontWeight: FontWeight.w800,
                  fontSize: 14,
                  color: colors.textPrimary,
                ),
              ),
            ),
            Flexible(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: bg,
                  borderRadius: SolvoBorderRadius.r8,
                  border: Border.all(color: colors.border),
                ),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: SolvoSpacing.s12,
                    vertical: SolvoSpacing.s4,
                  ),
                  child: Text(
                    'Text',
                    style: TextStyle(fontWeight: FontWeight.w800, color: fg),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _TypographySection extends StatelessWidget {
  const new({
    required this.colors,
    required this.sectionTitleStyle,
    required this.monoStyle,
  });

  final SolvoColors colors;
  final TextStyle sectionTitleStyle;
  final TextStyle monoStyle;

  static const _weights = <(int, String)>[
    (200, 'ExtraLight'),
    (300, 'Light'),
    (400, 'Regular'),
    (500, 'Medium'),
    (600, 'SemiBold'),
    (700, 'Bold'),
    (800, 'ExtraBold'),
    (900, 'Black'),
  ];

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: SolvoSpacing.s20,
      children: [
        Text(
          'Nunito, text theme',
          style: sectionTitleStyle,
          textAlign: TextAlign.center,
        ),
        ClipRRect(
          borderRadius: SolvoBorderRadius.r16,
          child: Container(
            decoration: BoxDecoration(
              color: context.colorScheme.surfaceContainerLowest,
              border: Border.all(color: colors.border),
              borderRadius: SolvoBorderRadius.r16,
            ),
            margin: const EdgeInsets.symmetric(
              horizontal: SolvoRadius.r12,
            ),
            child: Padding(
              padding: const EdgeInsets.symmetric(
                vertical: SolvoSpacing.s8,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  for (var i = 0; i < _weights.length; i++)
                    _TypeRow(
                      entry: _weights[i],
                      colors: colors,
                      monoStyle: monoStyle,
                      isLast: i == _weights.length - 1,
                    ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _TypeRow extends StatelessWidget {
  const new({
    required this.entry,
    required this.colors,
    required this.monoStyle,
    required this.isLast,
  });

  final (int, String) entry;
  final SolvoColors colors;
  final TextStyle monoStyle;
  final bool isLast;

  @override
  Widget build(BuildContext context) {
    final (weight, name) = entry;
    final fontWeight = FontWeight.values[(weight ~/ 100) - 1];

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: SolvoSpacing.s20,
            vertical: SolvoSpacing.s8,
          ),
          child: Wrap(
            spacing: SolvoSpacing.s16,
            runSpacing: SolvoSpacing.s4,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              SizedBox(
                width: 150,
                child: Text('$weight $name', style: monoStyle),
              ),
              Text(
                'Solvo UI Text themes',
                style: TextStyle(
                  fontFamily: SolvoTheme.fontFamily,
                  package: SolvoTheme.fontPackage,
                  fontSize: 26,
                  fontWeight: fontWeight,
                  color: colors.textPrimary,
                ),
              ),
            ],
          ),
        ),
        if (!isLast) const Divider(),
      ],
    );
  }
}

class _RadiusMotionSection extends StatelessWidget {
  const new({
    required this.colors,
    required this.sectionTitleStyle,
    required this.labelStyle,
    required this.monoStyle,
  });

  final SolvoColors colors;
  final TextStyle sectionTitleStyle;
  final TextStyle labelStyle;
  final TextStyle monoStyle;

  static const _radii = <(String, double)>[
    ('r4', SolvoRadius.r4),
    ('r8', SolvoRadius.r8),
    ('r12', SolvoRadius.r12),
    ('r16', SolvoRadius.r16),
    ('r24', SolvoRadius.r24),
    ('rFull', SolvoRadius.rFull),
  ];
  static const _durations = <(String, String, String)>[
    ('fast', '150 ms', 'standard'),
    ('medium', '300 ms', 'emphasized'),
    ('slow', '500 ms', 'bounce'),
  ];

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: SolvoSpacing.s20,
      children: [
        Text(
          'Spacing, radius and motion',
          style: sectionTitleStyle,
          textAlign: TextAlign.center,
        ),
        Text(
          'RADIUS · SOLVORADIUS',
          style: labelStyle,
          textAlign: TextAlign.center,
        ),
        Wrap(
          spacing: SolvoSpacing.s24,
          runSpacing: SolvoSpacing.s16,
          alignment: WrapAlignment.center,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            for (final (name, radius) in _radii)
              Column(
                mainAxisSize: MainAxisSize.min,
                spacing: SolvoSpacing.s4,
                children: [
                  SizedBox(
                    width: 72,
                    height: 72,
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        color: SolvoPalette.wheat,
                        borderRadius: BorderRadius.circular(radius),
                        border: Border.all(
                          color: SolvoPalette.stone300,
                          width: 2,
                        ),
                      ),
                    ),
                  ),
                  Text(name, style: monoStyle),
                ],
              ),
          ],
        ),
        Text(
          'DURATIONS · SOLVODURATIONS',
          style: labelStyle,
          textAlign: TextAlign.center,
        ),
        for (final (name, duration, curve) in _durations)
          Text(
            '$name · $duration · $curve',
            style: TextStyle(
              fontSize: 13,
              color: colors.textSecondary,
            ),
            textAlign: TextAlign.center,
          ),
      ],
    );
  }
}

double _contrastRatio(Color a, Color b) {
  final la = a.computeLuminance();
  final lb = b.computeLuminance();
  final lighter = la > lb ? la : lb;
  final darker = la > lb ? lb : la;
  return (lighter + 0.05) / (darker + 0.05);
}
