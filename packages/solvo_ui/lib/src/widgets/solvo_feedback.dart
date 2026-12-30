import 'package:material_ui/material_ui.dart';
import 'package:solvo_ui/src/extensions/build_context_theme.dart';
import 'package:solvo_ui/src/theme/solvo_colors.dart';
import 'package:solvo_ui/src/tokens/solvo_radius.dart';
import 'package:solvo_ui/src/tokens/solvo_spacing.dart';

/// {@template solvo_feedback_variant}
/// The kinds of message a [SolvoFeedback] can show.
/// {@endtemplate}
enum SolvoFeedbackVariant {
  /// A positive outcome.
  success,

  /// A situation that needs attention.
  warning,

  /// A failure.
  error,
}

/// {@template solvo_feedback}
/// A banner that tells the user something happened.
///
/// Screen readers announce the banner when it appears or changes, so it can
/// be shown in response to an event without extra wiring.
///
/// ```dart
/// const SolvoFeedback(
///   variant: SolvoFeedbackVariant.warning,
///   title: 'Not reliable',
///   message: 'The result may not be accurate.',
/// )
/// ```
/// {@endtemplate}
class SolvoFeedback extends StatelessWidget {
  /// {@macro solvo_feedback}
  const new({
    required this.variant,
    required this.title,
    this.message,
    super.key,
  });

  /// {@macro solvo_feedback_variant}
  final SolvoFeedbackVariant variant;

  /// The short headline.
  final String title;

  /// An optional sentence with details or the next step.
  final String? message;

  @override
  Widget build(BuildContext context) {
    final look = _FeedbackLook.resolve(context.colors, variant);
    final textTheme = context.textTheme;

    return Semantics(
      container: true,
      liveRegion: true,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: look.container,
          borderRadius: SolvoBorderRadius.r16,
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: SolvoSpacing.s16,
            vertical: SolvoSpacing.s12,
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: SolvoSpacing.s12,
            children: [
              _FeedbackBadge(look: look),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: SolvoSpacing.s2,
                  children: [
                    Text(
                      title,
                      style: textTheme.titleSmall?.copyWith(
                        color: look.onContainer,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    if (message != null)
                      Text(
                        message!,
                        style: textTheme.bodyMedium?.copyWith(
                          color: look.onContainer,
                        ),
                      ),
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

/// The round icon at the start of a [SolvoFeedback].
class _FeedbackBadge extends StatelessWidget {
  const new({required this.look});

  static const _size = 28.0;
  final _FeedbackLook look;

  @override
  Widget build(BuildContext context) {
    return SizedBox.square(
      dimension: _size,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: look.badge,
          shape: BoxShape.circle,
        ),
        child: Icon(
          look.icon,
          size: SolvoSpacing.s16,
          color: look.onBadge,
        ),
      ),
    );
  }
}

/// The resolved colors and icon of a [SolvoFeedback] variant.
@immutable
final class _FeedbackLook {
  const new({
    required this.badge,
    required this.onBadge,
    required this.container,
    required this.onContainer,
    required this.icon,
  });

  factory resolve(
    SolvoColors colors,
    SolvoFeedbackVariant variant,
  ) {
    return switch (variant) {
      SolvoFeedbackVariant.success => _FeedbackLook(
        badge: colors.success,
        onBadge: colors.onSuccess,
        container: colors.successContainer,
        onContainer: colors.onSuccessContainer,
        icon: Icons.check_rounded,
      ),
      SolvoFeedbackVariant.warning => _FeedbackLook(
        badge: colors.warning,
        onBadge: colors.onWarning,
        container: colors.warningContainer,
        onContainer: colors.onWarningContainer,
        icon: Icons.priority_high_rounded,
      ),
      SolvoFeedbackVariant.error => _FeedbackLook(
        badge: colors.error,
        onBadge: colors.onError,
        container: colors.errorContainer,
        onContainer: colors.onErrorContainer,
        icon: Icons.close_rounded,
      ),
    };
  }

  final Color badge;
  final Color onBadge;
  final Color container;
  final Color onContainer;
  final IconData icon;
}
