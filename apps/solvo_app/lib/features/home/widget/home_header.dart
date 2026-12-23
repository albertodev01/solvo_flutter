import 'package:material_ui/material_ui.dart';
import 'package:solvo_app/features/app/app.dart';
import 'package:solvo_app/l10n/l10n.dart';
import 'package:solvo_ui/solvo_ui.dart';

/// {@template home_header}
/// The welcome text of the home page.
///
/// When [compact], it shows the logo and the [ThemeModeToggle] instead of the
/// introduction, because phones have no sidebar or rail with them.
/// {@endtemplate}
class HomeHeader extends StatelessWidget {
  /// {@macro home_header}
  const new({
    required this.compact,
    super.key,
  });

  /// Whether the page is on a phone.
  final bool compact;

  static const _maxWidth = 880.0;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final textTheme = context.textTheme;
    final titleStyle = compact
        ? textTheme.headlineMedium
        : textTheme.displayMedium;

    return Align(
      alignment: AlignmentDirectional.centerStart,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: _maxWidth),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: SolvoSpacing.s16,
          children: [
            if (compact) const _Brand(),
            Semantics(
              header: true,
              child: Text(
                l10n.appName,
                style: titleStyle?.copyWith(
                  fontWeight: FontWeight.w900,
                  height: 1.15,
                ),
              ),
            ),
            if (!compact) Text(l10n.homeSubtitle, style: textTheme.bodyLarge),
          ],
        ),
      ),
    );
  }
}

class _Brand extends StatelessWidget {
  const new();

  @override
  Widget build(BuildContext context) {
    return Row(
      spacing: SolvoSpacing.s12,
      children: [
        SolvoIcons.logo.toWidget(
          size: const Size.square(
            SolvoSpacing.s32,
          ),
        ),
        Expanded(
          child: Text(
            context.l10n.appName,
            style: context.textTheme.titleLarge?.copyWith(
              fontWeight: FontWeight.w900,
            ),
          ),
        ),
        const ThemeModeToggle(),
      ],
    );
  }
}
