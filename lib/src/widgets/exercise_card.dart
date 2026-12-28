import 'package:flutter/material.dart';

import '../models/enums.dart';
import '../models/exercise.dart';
import 'exercise_animation_player.dart';

/// Ready-to-use Material card displaying an ExerciseDeck [Exercise].
///
/// Combines an [ExerciseAnimationPlayer] (with male/female switching,
/// poster/start/end frame fallback, and optional [brandLogo] overlay) with
/// localized exercise title, primary muscle, equipment, difficulty badges, and
/// an optional coaching overview snippet.
class ExerciseCard extends StatelessWidget {
  /// Creates an [ExerciseCard] for [exercise].
  const ExerciseCard({
    super.key,
    required this.exercise,
    this.onTap,
    this.initialVariant = MediaVariant.female,
    this.onVariantChanged,
    this.autoPlayAnimation = false,
    this.showMediaControls = true,
    this.showGenderToggle = true,
    this.showOverview = true,
    this.brandLogo,
    this.brandLogoAlignment = Alignment.topRight,
    this.brandLogoPadding = const EdgeInsets.all(10),
    this.brandLogoOpacity = 0.92,
    this.trailing,
    this.elevation,
    this.borderRadius = const BorderRadius.all(Radius.circular(16)),
    this.imageBuilder,
    this.videoBuilder,
  });

  /// Exercise record rendered by this card.
  final Exercise exercise;

  /// Optional callback invoked when the card details section is tapped.
  final VoidCallback? onTap;

  /// Initial character variant displayed in the card's media player.
  final MediaVariant initialVariant;

  /// Optional callback invoked when the user switches character variants.
  final ValueChanged<MediaVariant>? onVariantChanged;

  /// Whether the embedded [ExerciseAnimationPlayer] auto-plays animations.
  ///
  /// Defaults to `false` so scrollable catalogs display lightweight poster
  /// stills until the user taps play.
  final bool autoPlayAnimation;

  /// Whether playback and Start/End frame controls appear on the media player.
  final bool showMediaControls;

  /// Whether the male/female toggle appears when both variants are available.
  final bool showGenderToggle;

  /// Whether the exercise overview snippet is shown below the badges.
  final bool showOverview;

  /// Optional brand logo widget overlaid onto the exercise animation viewport.
  final Widget? brandLogo;

  /// Alignment for [brandLogo] within the animation viewport.
  final AlignmentGeometry brandLogoAlignment;

  /// Padding around [brandLogo].
  final EdgeInsetsGeometry brandLogoPadding;

  /// Opacity applied to [brandLogo].
  final double brandLogoOpacity;

  /// Optional trailing action widget placed beside the exercise title.
  final Widget? trailing;

  /// Optional card elevation override.
  final double? elevation;

  /// Corner radius applied to the card surface.
  final BorderRadius borderRadius;

  /// Optional custom image builder forwarded to [ExerciseAnimationPlayer].
  final ExerciseImageBuilder? imageBuilder;

  /// Optional custom MP4 video builder forwarded to [ExerciseAnimationPlayer].
  final ExerciseVideoBuilder? videoBuilder;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Card(
      elevation: elevation ?? 1,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(borderRadius: borderRadius),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          ExerciseAnimationPlayer(
            media: exercise.media,
            initialVariant: initialVariant,
            onVariantChanged: onVariantChanged,
            autoPlay: autoPlayAnimation,
            showControls: showMediaControls,
            showGenderToggle: showGenderToggle,
            borderRadius: BorderRadius.zero,
            brandLogo: brandLogo,
            brandLogoAlignment: brandLogoAlignment,
            brandLogoPadding: brandLogoPadding,
            brandLogoOpacity: brandLogoOpacity,
            imageBuilder: imageBuilder,
            videoBuilder: videoBuilder,
          ),
          InkWell(
            onTap: onTap,
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Text(
                          exercise.name,
                          style: theme.textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      if (trailing != null) ...[
                        const SizedBox(width: 8),
                        trailing!,
                      ],
                    ],
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 6,
                    runSpacing: 6,
                    children: [
                      if (exercise.muscles.displayLabel.isNotEmpty)
                        _MetaBadge(
                          icon: Icons.accessibility_new_rounded,
                          label: exercise.muscles.displayLabel,
                          backgroundColor: colors.primaryContainer,
                          foregroundColor: colors.onPrimaryContainer,
                        ),
                      if (exercise.equipment.displayLabel.isNotEmpty)
                        _MetaBadge(
                          icon: Icons.fitness_center_rounded,
                          label: exercise.equipment.displayLabel,
                          backgroundColor: colors.secondaryContainer,
                          foregroundColor: colors.onSecondaryContainer,
                        ),
                      if (exercise.displayDifficulty.isNotEmpty)
                        _MetaBadge(
                          icon: Icons.signal_cellular_alt_rounded,
                          label: exercise.displayDifficulty,
                          backgroundColor: _difficultyBg(colors),
                          foregroundColor: _difficultyFg(colors),
                        ),
                    ],
                  ),
                  if (showOverview && exercise.overview.isNotEmpty) ...[
                    const SizedBox(height: 10),
                    Text(
                      exercise.overview,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: colors.onSurfaceVariant,
                        height: 1.4,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Color _difficultyBg(ColorScheme colors) {
    return switch (exercise.difficultyEnum) {
      ExerciseDifficulty.beginner => colors.tertiaryContainer,
      ExerciseDifficulty.advanced => colors.errorContainer,
      _ => colors.surfaceContainerHighest,
    };
  }

  Color _difficultyFg(ColorScheme colors) {
    return switch (exercise.difficultyEnum) {
      ExerciseDifficulty.beginner => colors.onTertiaryContainer,
      ExerciseDifficulty.advanced => colors.onErrorContainer,
      _ => colors.onSurfaceVariant,
    };
  }
}

class _MetaBadge extends StatelessWidget {
  const _MetaBadge({
    required this.icon,
    required this.label,
    required this.backgroundColor,
    required this.foregroundColor,
  });

  final IconData icon;
  final String label;
  final Color backgroundColor;
  final Color foregroundColor;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 13, color: foregroundColor),
          const SizedBox(width: 4),
          Text(
            label,
            style: theme.textTheme.labelSmall?.copyWith(
              color: foregroundColor,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}
