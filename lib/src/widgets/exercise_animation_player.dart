import 'package:flutter/material.dart';

import '../models/enums.dart';
import '../models/exercise.dart';

/// Frame or playback mode displayed by [ExerciseAnimationPlayer].
enum ExerciseMediaFrame {
  /// Looping animation (`animationWebp` or custom MP4 via `videoBuilder`).
  animation,

  /// Representative still poster image (`posterImage`).
  poster,

  /// Starting-position still frame (`startImage`).
  start,

  /// Ending-position still frame (`endImage`).
  end,
}

/// Custom image builder hook for [ExerciseAnimationPlayer].
///
/// Provide this callback to integrate third-party caching libraries (for
/// example `cached_network_image` on Pro/Business tiers with offline caching)
/// or to supply deterministic widgets in widget tests.
typedef ExerciseImageBuilder = Widget Function(
  BuildContext context,
  String imageUrl,
  BoxFit fit,
);

/// Custom MP4 video builder hook for [ExerciseAnimationPlayer].
///
/// Provide this callback to render [VariantMedia.animationMp4] with a video
/// plugin such as `video_player` while retaining all player overlays,
/// male/female switching, and frame fallbacks.
typedef ExerciseVideoBuilder = Widget Function(
  BuildContext context,
  String mp4Url,
  VariantMedia variant,
);

/// Cross-platform exercise animation and form-frame player for ExerciseDeck.
///
/// Renders ExerciseDeck's 16:9 looping WebP animations natively on Android,
/// iOS, Web, macOS, Windows, and Linux with zero native plugin requirements,
/// and automatically falls back through `posterImage` -> `startImage` ->
/// `endImage` when an animation URL is absent or fails to load.
///
/// Includes built-in male/female character switching when both variants exist,
/// Start/End frame inspection controls, and an optional [brandLogo] overlay.
class ExerciseAnimationPlayer extends StatefulWidget {
  /// Creates an [ExerciseAnimationPlayer] from an [ExerciseMedia] payload.
  const ExerciseAnimationPlayer({
    super.key,
    required this.media,
    this.initialVariant = MediaVariant.female,
    this.variant,
    this.onVariantChanged,
    this.autoPlay = true,
    this.showControls = true,
    this.showGenderToggle = true,
    this.aspectRatio = 16 / 9,
    this.borderRadius = const BorderRadius.all(Radius.circular(12)),
    this.fit = BoxFit.contain,
    this.backgroundColor,
    this.brandLogo,
    this.brandLogoAlignment = Alignment.topRight,
    this.brandLogoPadding = const EdgeInsets.all(10),
    this.brandLogoOpacity = 0.92,
    this.imageBuilder,
    this.videoBuilder,
    this.placeholderBuilder,
    this.errorBuilder,
  });

  /// Creates an [ExerciseAnimationPlayer] directly from an [Exercise].
  ExerciseAnimationPlayer.fromExercise({
    super.key,
    required Exercise exercise,
    this.initialVariant = MediaVariant.female,
    this.variant,
    this.onVariantChanged,
    this.autoPlay = true,
    this.showControls = true,
    this.showGenderToggle = true,
    this.aspectRatio = 16 / 9,
    this.borderRadius = const BorderRadius.all(Radius.circular(12)),
    this.fit = BoxFit.contain,
    this.backgroundColor,
    this.brandLogo,
    this.brandLogoAlignment = Alignment.topRight,
    this.brandLogoPadding = const EdgeInsets.all(10),
    this.brandLogoOpacity = 0.92,
    this.imageBuilder,
    this.videoBuilder,
    this.placeholderBuilder,
    this.errorBuilder,
  }) : media = exercise.media;

  /// ExerciseDeck media bundle containing signed male/female asset URLs.
  final ExerciseMedia media;

  /// Initial character variant selected when [variant] is uncontrolled.
  final MediaVariant initialVariant;

  /// Controlled character variant; when non-null, overrides internal state.
  final MediaVariant? variant;

  /// Called when the user switches between female and male character variants.
  final ValueChanged<MediaVariant>? onVariantChanged;

  /// Whether to begin playing the looping animation immediately when available.
  final bool autoPlay;

  /// Whether to show play/pause and Start/End frame inspection controls.
  final bool showControls;

  /// Whether to show the male/female toggle when both variants are available.
  final bool showGenderToggle;

  /// Viewport aspect ratio (ExerciseDeck assets are rendered in `16:9`).
  final double aspectRatio;

  /// Corner clipping radius applied to the player viewport.
  final BorderRadiusGeometry borderRadius;

  /// How the animation or frame image should be inscribed into the viewport.
  final BoxFit fit;

  /// Optional canvas color displayed behind the media asset.
  final Color? backgroundColor;

  /// Optional brand logo widget overlaid onto the media viewport.
  final Widget? brandLogo;

  /// Alignment for [brandLogo] within the media viewport.
  final AlignmentGeometry brandLogoAlignment;

  /// Padding around [brandLogo].
  final EdgeInsetsGeometry brandLogoPadding;

  /// Opacity applied to [brandLogo] (clamped between `0.0` and `1.0`).
  final double brandLogoOpacity;

  /// Optional custom image renderer (for custom caching or widget testing).
  final ExerciseImageBuilder? imageBuilder;

  /// Optional MP4 video renderer invoked when playing an animation and
  /// [VariantMedia.animationMp4] is available.
  final ExerciseVideoBuilder? videoBuilder;

  /// Optional placeholder shown while network media is loading.
  final WidgetBuilder? placeholderBuilder;

  /// Optional error widget shown when all media fallback URLs fail.
  final WidgetBuilder? errorBuilder;

  @override
  State<ExerciseAnimationPlayer> createState() =>
      _ExerciseAnimationPlayerState();
}

class _ExerciseAnimationPlayerState extends State<ExerciseAnimationPlayer> {
  late MediaVariant _selectedVariant;
  late ExerciseMediaFrame _activeFrame;
  int _fallbackIndex = 0;

  MediaVariant get _effectiveVariant {
    final desired = widget.variant ?? _selectedVariant;
    if (desired == MediaVariant.female && widget.media.female != null) {
      return MediaVariant.female;
    }
    if (desired == MediaVariant.male && widget.media.male != null) {
      return MediaVariant.male;
    }
    if (widget.media.female != null) return MediaVariant.female;
    if (widget.media.male != null) return MediaVariant.male;
    return desired;
  }

  VariantMedia? get _currentVariantMedia =>
      widget.media.variantFor(_effectiveVariant);

  @override
  void initState() {
    super.initState();
    _selectedVariant = widget.variant ?? widget.initialVariant;
    _activeFrame = _defaultFrameFor(_currentVariantMedia);
  }

  @override
  void didUpdateWidget(covariant ExerciseAnimationPlayer oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.variant != null && widget.variant != oldWidget.variant) {
      _selectedVariant = widget.variant!;
      _fallbackIndex = 0;
    }
    if (widget.media != oldWidget.media) {
      _fallbackIndex = 0;
      _activeFrame = _defaultFrameFor(_currentVariantMedia);
    }
  }

  ExerciseMediaFrame _defaultFrameFor(VariantMedia? variant) {
    if (widget.autoPlay && variant != null && variant.hasAnimation) {
      return ExerciseMediaFrame.animation;
    }
    if (variant?.posterImage != null) return ExerciseMediaFrame.poster;
    if (variant?.startImage != null) return ExerciseMediaFrame.start;
    if (variant?.endImage != null) return ExerciseMediaFrame.end;
    return ExerciseMediaFrame.animation;
  }

  List<String> _orderedUrls(VariantMedia? variant) {
    if (variant == null) return const [];
    final candidates = switch (_activeFrame) {
      ExerciseMediaFrame.animation => [
          variant.animationWebp,
          variant.posterImage,
          variant.startImage,
          variant.endImage,
        ],
      ExerciseMediaFrame.poster => [
          variant.posterImage,
          variant.startImage,
          variant.endImage,
          variant.animationWebp,
        ],
      ExerciseMediaFrame.start => [
          variant.startImage,
          variant.posterImage,
          variant.endImage,
        ],
      ExerciseMediaFrame.end => [
          variant.endImage,
          variant.posterImage,
          variant.startImage,
        ],
    };
    final seen = <String>{};
    return [
      for (final url in candidates)
        if (url != null && seen.add(url)) url,
    ];
  }

  void _selectVariant(MediaVariant next) {
    if (next == _effectiveVariant) return;
    setState(() {
      _selectedVariant = next;
      _fallbackIndex = 0;
    });
    widget.onVariantChanged?.call(next);
  }

  void _selectFrame(ExerciseMediaFrame frame) {
    if (frame == _activeFrame) return;
    setState(() {
      _activeFrame = frame;
      _fallbackIndex = 0;
    });
  }

  void _togglePlayPause(VariantMedia? variant) {
    if (variant == null || !variant.hasAnimation) return;
    if (_activeFrame == ExerciseMediaFrame.animation) {
      _selectFrame(
        variant.posterImage != null
            ? ExerciseMediaFrame.poster
            : variant.startImage != null
                ? ExerciseMediaFrame.start
                : ExerciseMediaFrame.end,
      );
    } else {
      _selectFrame(ExerciseMediaFrame.animation);
    }
  }

  void _advanceFallback(int totalUrls) {
    if (!mounted) return;
    if (_fallbackIndex + 1 < totalUrls) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted && _fallbackIndex + 1 < totalUrls) {
          setState(() {
            _fallbackIndex += 1;
          });
        }
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final variantMedia = _currentVariantMedia;
    final urls = _orderedUrls(variantMedia);
    final bgColor = widget.backgroundColor ??
        theme.colorScheme.surfaceContainerHighest.withValues(alpha: 0.55);

    return ClipRRect(
      borderRadius: widget.borderRadius,
      child: AspectRatio(
        aspectRatio: widget.aspectRatio,
        child: DecoratedBox(
          decoration: BoxDecoration(color: bgColor),
          child: Stack(
            fit: StackFit.expand,
            children: [
              _buildMediaContent(context, variantMedia, urls),
              if (widget.showGenderToggle && widget.media.hasBothVariants)
                Positioned(
                  top: 10,
                  left: 10,
                  child: _GenderSwitchPill(
                    selected: _effectiveVariant,
                    onChanged: _selectVariant,
                  ),
                ),
              if (widget.brandLogo != null)
                Align(
                  alignment: widget.brandLogoAlignment,
                  child: Padding(
                    padding: widget.brandLogoPadding,
                    child: Opacity(
                      opacity: widget.brandLogoOpacity.clamp(0.0, 1.0),
                      child: widget.brandLogo,
                    ),
                  ),
                ),
              if (widget.showControls && variantMedia != null)
                Positioned(
                  left: 10,
                  right: 10,
                  bottom: 10,
                  child: _PlayerControlBar(
                    variantMedia: variantMedia,
                    activeFrame: _activeFrame,
                    onTogglePlay: () => _togglePlayPause(variantMedia),
                    onSelectFrame: _selectFrame,
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildMediaContent(
    BuildContext context,
    VariantMedia? variantMedia,
    List<String> urls,
  ) {
    if (variantMedia == null) {
      return _buildFallbackPlaceholder(context);
    }

    if (_activeFrame == ExerciseMediaFrame.animation &&
        widget.videoBuilder != null &&
        variantMedia.animationMp4 != null) {
      return widget.videoBuilder!(
        context,
        variantMedia.animationMp4!,
        variantMedia,
      );
    }

    if (urls.isEmpty || _fallbackIndex >= urls.length) {
      return _buildFallbackPlaceholder(context);
    }

    final currentUrl = urls[_fallbackIndex];

    if (widget.imageBuilder != null) {
      return KeyedSubtree(
        key: ValueKey<String>(
          '${_effectiveVariant.value}:${_activeFrame.name}:$currentUrl',
        ),
        child: widget.imageBuilder!(context, currentUrl, widget.fit),
      );
    }

    return Image.network(
      currentUrl,
      key: ValueKey<String>(
        '${_effectiveVariant.value}:${_activeFrame.name}:$currentUrl',
      ),
      fit: widget.fit,
      gaplessPlayback: true,
      loadingBuilder: (context, child, loadingProgress) {
        if (loadingProgress == null) return child;
        if (widget.placeholderBuilder != null) {
          return widget.placeholderBuilder!(context);
        }
        return Center(
          child: SizedBox(
            width: 28,
            height: 28,
            child: CircularProgressIndicator(
              strokeWidth: 2.5,
              value: loadingProgress.expectedTotalBytes != null
                  ? loadingProgress.cumulativeBytesLoaded /
                      loadingProgress.expectedTotalBytes!
                  : null,
            ),
          ),
        );
      },
      errorBuilder: (context, error, stackTrace) {
        if (_fallbackIndex + 1 < urls.length) {
          _advanceFallback(urls.length);
          return widget.placeholderBuilder?.call(context) ??
              const Center(
                child: SizedBox(
                  width: 24,
                  height: 24,
                  child: CircularProgressIndicator(strokeWidth: 2),
                ),
              );
        }
        return _buildFallbackPlaceholder(context);
      },
    );
  }

  Widget _buildFallbackPlaceholder(BuildContext context) {
    if (widget.errorBuilder != null) {
      return widget.errorBuilder!(context);
    }
    final theme = Theme.of(context);
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.fitness_center_rounded,
            size: 36,
            color: theme.colorScheme.onSurfaceVariant.withValues(alpha: 0.6),
          ),
          const SizedBox(height: 6),
          Text(
            'Preview unavailable',
            style: theme.textTheme.labelMedium?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}

class _GenderSwitchPill extends StatelessWidget {
  const _GenderSwitchPill({
    required this.selected,
    required this.onChanged,
  });

  final MediaVariant selected;
  final ValueChanged<MediaVariant> onChanged;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Material(
      color: theme.colorScheme.surface.withValues(alpha: 0.88),
      elevation: 1,
      borderRadius: BorderRadius.circular(20),
      child: Padding(
        padding: const EdgeInsets.all(2),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            _VariantChip(
              label: MediaVariant.female.label,
              icon: Icons.female_rounded,
              selected: selected == MediaVariant.female,
              onTap: () => onChanged(MediaVariant.female),
            ),
            _VariantChip(
              label: MediaVariant.male.label,
              icon: Icons.male_rounded,
              selected: selected == MediaVariant.male,
              onTap: () => onChanged(MediaVariant.male),
            ),
          ],
        ),
      ),
    );
  }
}

class _VariantChip extends StatelessWidget {
  const _VariantChip({
    required this.label,
    required this.icon,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final bg = selected ? theme.colorScheme.primary : Colors.transparent;
    final fg = selected
        ? theme.colorScheme.onPrimary
        : theme.colorScheme.onSurfaceVariant;

    return Semantics(
      button: true,
      selected: selected,
      label: '$label character variant',
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(18),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 160),
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
          decoration: BoxDecoration(
            color: bg,
            borderRadius: BorderRadius.circular(18),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: 15, color: fg),
              const SizedBox(width: 3),
              Text(
                label,
                style: theme.textTheme.labelSmall?.copyWith(
                  color: fg,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _PlayerControlBar extends StatelessWidget {
  const _PlayerControlBar({
    required this.variantMedia,
    required this.activeFrame,
    required this.onTogglePlay,
    required this.onSelectFrame,
  });

  final VariantMedia variantMedia;
  final ExerciseMediaFrame activeFrame;
  final VoidCallback onTogglePlay;
  final ValueChanged<ExerciseMediaFrame> onSelectFrame;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isPlaying = activeFrame == ExerciseMediaFrame.animation;

    return Row(
      children: [
        if (variantMedia.hasAnimation)
          Material(
            color: theme.colorScheme.surface.withValues(alpha: 0.9),
            shape: const CircleBorder(),
            elevation: 1,
            child: IconButton(
              onPressed: onTogglePlay,
              tooltip: isPlaying ? 'Pause animation' : 'Play animation',
              iconSize: 20,
              constraints: const BoxConstraints.tightFor(width: 34, height: 34),
              padding: EdgeInsets.zero,
              icon: Icon(
                isPlaying ? Icons.pause_rounded : Icons.play_arrow_rounded,
                color: theme.colorScheme.onSurface,
              ),
            ),
          ),
        const Spacer(),
        if (variantMedia.startImage != null || variantMedia.endImage != null)
          Material(
            color: theme.colorScheme.surface.withValues(alpha: 0.88),
            borderRadius: BorderRadius.circular(18),
            elevation: 1,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (variantMedia.startImage != null)
                    _FramePill(
                      label: 'Start',
                      selected: activeFrame == ExerciseMediaFrame.start,
                      onTap: () => onSelectFrame(ExerciseMediaFrame.start),
                    ),
                  if (variantMedia.endImage != null)
                    _FramePill(
                      label: 'End',
                      selected: activeFrame == ExerciseMediaFrame.end,
                      onTap: () => onSelectFrame(ExerciseMediaFrame.end),
                    ),
                ],
              ),
            ),
          ),
      ],
    );
  }
}

class _FramePill extends StatelessWidget {
  const _FramePill({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        decoration: BoxDecoration(
          color: selected ? theme.colorScheme.secondaryContainer : null,
          borderRadius: BorderRadius.circular(14),
        ),
        child: Text(
          label,
          style: theme.textTheme.labelSmall?.copyWith(
            fontWeight: FontWeight.w600,
            color: selected
                ? theme.colorScheme.onSecondaryContainer
                : theme.colorScheme.onSurfaceVariant,
          ),
        ),
      ),
    );
  }
}
