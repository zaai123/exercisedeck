import 'package:flutter/material.dart';

import '../client.dart';
import '../exceptions.dart';
import '../models/enums.dart';
import '../models/exercise.dart';
import '../models/workout_plan.dart';
import 'exercise_animation_player.dart';

/// Interactive workout plan onboarding builder and multi-day viewer widget.
///
/// Collects goal, difficulty level, weekly training frequency, session
/// duration, equipment preset, language, and preferred character variant, then
/// calls [ExerciseDeckClient.recommendPlan] (`POST /v1/plans/recommend`) to
/// render a hydrated multi-day workout program complete with warm-ups, sets,
/// reps, rest intervals, RPE, tempo, and [ExerciseAnimationPlayer] previews.
///
/// Automatically displays tier-locked day previews and upgrade prompts when
/// using the Free or Starter API tiers.
class WorkoutPlanBuilderView extends StatefulWidget {
  /// Creates a [WorkoutPlanBuilderView] powered by [client].
  const WorkoutPlanBuilderView({
    super.key,
    required this.client,
    this.initialRequest,
    this.initialPlan,
    this.initialVariant = MediaVariant.female,
    this.showLanguageSelector = true,
    this.brandLogo,
    this.brandLogoAlignment = Alignment.topRight,
    this.onPlanGenerated,
    this.onExerciseTap,
    this.onUpgradeTap,
    this.imageBuilder,
    this.videoBuilder,
    this.padding = const EdgeInsets.all(16),
  });

  /// Authenticated [ExerciseDeckClient] used to call `POST /v1/plans/recommend`.
  final ExerciseDeckClient client;

  /// Optional initial onboarding selections for the form controls.
  final WorkoutPlanRequest? initialRequest;

  /// Optional pre-loaded [WorkoutPlanResponse] displayed before the user taps
  /// Generate.
  final WorkoutPlanResponse? initialPlan;

  /// Initial male/female character variant displayed across plan exercises.
  final MediaVariant initialVariant;

  /// Whether to render the 6-language selector dropdown.
  final bool showLanguageSelector;

  /// Optional brand logo widget overlaid onto every exercise animation player.
  final Widget? brandLogo;

  /// Alignment for [brandLogo] inside each exercise animation player.
  final AlignmentGeometry brandLogoAlignment;

  /// Called whenever a new workout plan is successfully generated.
  final ValueChanged<WorkoutPlanResponse>? onPlanGenerated;

  /// Called when the user taps an exercise card inside the generated schedule.
  final ValueChanged<Exercise>? onExerciseTap;

  /// Called when the user taps an upgrade call-to-action on a tier-locked day
  /// or quota/tier error banner.
  final VoidCallback? onUpgradeTap;

  /// Optional custom image builder forwarded to [ExerciseAnimationPlayer].
  final ExerciseImageBuilder? imageBuilder;

  /// Optional custom MP4 video builder forwarded to [ExerciseAnimationPlayer].
  final ExerciseVideoBuilder? videoBuilder;

  /// Outer padding around the scrollable content.
  final EdgeInsetsGeometry padding;

  @override
  State<WorkoutPlanBuilderView> createState() => _WorkoutPlanBuilderViewState();
}

class _WorkoutPlanBuilderViewState extends State<WorkoutPlanBuilderView> {
  static const List<int> _durationOptions = [15, 30, 45, 60, 75, 90];

  late WorkoutGoal _goal;
  late ExerciseDifficulty _level;
  late int _daysPerWeek;
  late int _durationMinutes;
  late EquipmentPreset _equipmentPreset;
  late ExerciseLanguage _language;
  late MediaVariant _variant;

  WorkoutPlanResponse? _planResponse;
  int _selectedDayIndex = 0;
  bool _isLoading = false;
  ExerciseDeckException? _error;

  @override
  void initState() {
    super.initState();
    final req = widget.initialRequest;
    _goal = req?.goal ?? WorkoutGoal.muscleGain;
    _level = req?.level ?? ExerciseDifficulty.intermediate;
    _daysPerWeek = (req?.daysPerWeek ?? 4).clamp(1, 6);
    _durationMinutes = _nearestDuration(req?.durationMinutes ?? 45);
    _equipmentPreset = req?.equipmentPreset ?? EquipmentPreset.fullGym;
    _language = req?.language ?? widget.client.defaultLanguage;
    _variant = widget.initialVariant;
    _planResponse = widget.initialPlan;
  }

  int _nearestDuration(int value) {
    var best = _durationOptions.first;
    var bestDiff = (value - best).abs();
    for (final opt in _durationOptions) {
      final diff = (value - opt).abs();
      if (diff < bestDiff) {
        best = opt;
        bestDiff = diff;
      }
    }
    return best;
  }

  Future<void> _generatePlan() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });

    try {
      final response = await widget.client.recommendPlan(
        WorkoutPlanRequest(
          goal: _goal,
          level: _level,
          daysPerWeek: _daysPerWeek,
          durationMinutes: _durationMinutes,
          equipmentPreset: _equipmentPreset,
          language: _language,
          gender: ExerciseGender.both,
        ),
      );
      if (!mounted) return;
      setState(() {
        _planResponse = response;
        _selectedDayIndex = 0;
        _isLoading = false;
      });
      widget.onPlanGenerated?.call(response);
    } on ExerciseDeckException catch (e) {
      if (!mounted) return;
      setState(() {
        _error = e;
        _isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = ExerciseDeckNetworkException(
          message: 'Failed to generate workout plan: $e',
          cause: e,
        );
        _isLoading = false;
      });
    }
  }

  void _handleUpgrade() {
    if (widget.onUpgradeTap != null) {
      widget.onUpgradeTap!();
      return;
    }
    ScaffoldMessenger.maybeOf(context)?.showSnackBar(
      const SnackBar(
        content: Text(
          'Upgrade your ExerciseDeck plan at https://exercisedeck.com to unlock all days.',
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: widget.padding,
      children: [
        _buildFormCard(context),
        if (_error != null) ...[
          const SizedBox(height: 16),
          _buildErrorBanner(context, _error!),
        ],
        if (_planResponse != null) ...[
          const SizedBox(height: 20),
          _buildPlanResult(context, _planResponse!),
        ],
      ],
    );
  }

  Widget _buildFormCard(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      elevation: 1,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  Icons.auto_awesome_rounded,
                  color: theme.colorScheme.primary,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'Workout Plan Builder',
                    style: theme.textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                SegmentedButton<MediaVariant>(
                  showSelectedIcon: false,
                  segments: const [
                    ButtonSegment(
                      value: MediaVariant.female,
                      label: Text('Female'),
                      icon: Icon(Icons.female_rounded, size: 16),
                    ),
                    ButtonSegment(
                      value: MediaVariant.male,
                      label: Text('Male'),
                      icon: Icon(Icons.male_rounded, size: 16),
                    ),
                  ],
                  selected: {_variant},
                  onSelectionChanged: (selection) {
                    setState(() => _variant = selection.first);
                  },
                ),
              ],
            ),
            const SizedBox(height: 16),
            Text('Goal', style: theme.textTheme.labelLarge),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final goal in WorkoutGoal.values)
                  ChoiceChip(
                    label: Text(goal.label),
                    selected: _goal == goal,
                    onSelected: (_) => setState(() => _goal = goal),
                  ),
              ],
            ),
            const SizedBox(height: 16),
            Text('Experience Level', style: theme.textTheme.labelLarge),
            const SizedBox(height: 8),
            SegmentedButton<ExerciseDifficulty>(
              segments: [
                for (final level in ExerciseDifficulty.values)
                  ButtonSegment(value: level, label: Text(level.label)),
              ],
              selected: {_level},
              onSelectionChanged: (selection) {
                setState(() => _level = selection.first);
              },
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Days / Week: $_daysPerWeek',
                        style: theme.textTheme.labelLarge,
                      ),
                      Slider(
                        value: _daysPerWeek.toDouble(),
                        min: 1,
                        max: 6,
                        divisions: 5,
                        label: '$_daysPerWeek days',
                        onChanged: (v) =>
                            setState(() => _daysPerWeek = v.round()),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: DropdownButtonFormField<int>(
                    initialValue: _durationMinutes,
                    decoration: const InputDecoration(
                      labelText: 'Session Length',
                      border: OutlineInputBorder(),
                      isDense: true,
                    ),
                    items: [
                      for (final mins in _durationOptions)
                        DropdownMenuItem(value: mins, child: Text('$mins min')),
                    ],
                    onChanged: (v) {
                      if (v != null) setState(() => _durationMinutes = v);
                    },
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: DropdownButtonFormField<EquipmentPreset>(
                    initialValue: _equipmentPreset,
                    decoration: const InputDecoration(
                      labelText: 'Equipment',
                      border: OutlineInputBorder(),
                      isDense: true,
                    ),
                    items: [
                      for (final preset in EquipmentPreset.values)
                        DropdownMenuItem(
                          value: preset,
                          child: Text(preset.label),
                        ),
                    ],
                    onChanged: (v) {
                      if (v != null) setState(() => _equipmentPreset = v);
                    },
                  ),
                ),
                if (widget.showLanguageSelector) ...[
                  const SizedBox(width: 12),
                  Expanded(
                    child: DropdownButtonFormField<ExerciseLanguage>(
                      initialValue: _language,
                      decoration: const InputDecoration(
                        labelText: 'Language',
                        border: OutlineInputBorder(),
                        isDense: true,
                      ),
                      items: [
                        for (final lang in ExerciseLanguage.values)
                          DropdownMenuItem(
                            value: lang,
                            child: Text('${lang.nativeName} (${lang.code})'),
                          ),
                      ],
                      onChanged: (v) {
                        if (v != null) setState(() => _language = v);
                      },
                    ),
                  ),
                ],
              ],
            ),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              child: FilledButton.icon(
                onPressed: _isLoading ? null : _generatePlan,
                icon: _isLoading
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Icon(Icons.bolt_rounded),
                label: Text(
                  _isLoading ? 'Generating Plan...' : 'Generate Workout Plan',
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildErrorBanner(
    BuildContext context,
    ExerciseDeckException error,
  ) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final showUpgrade = error is ExerciseDeckQuotaExceededException ||
        error is ExerciseDeckTierLimitException;

    return Card(
      color: colors.errorContainer,
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.error_outline_rounded,
                    color: colors.onErrorContainer),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    error.code ?? 'API Error',
                    style: theme.textTheme.titleSmall?.copyWith(
                      color: colors.onErrorContainer,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 6),
            Text(
              error.message,
              style: theme.textTheme.bodySmall?.copyWith(
                color: colors.onErrorContainer,
              ),
            ),
            if (showUpgrade) ...[
              const SizedBox(height: 10),
              FilledButton.tonal(
                onPressed: _handleUpgrade,
                child: const Text('Upgrade Plan'),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildPlanResult(
    BuildContext context,
    WorkoutPlanResponse response,
  ) {
    final theme = Theme.of(context);
    final plan = response.plan;
    final schedule = plan.schedule;
    final safeIndex =
        schedule.isEmpty ? 0 : _selectedDayIndex.clamp(0, schedule.length - 1);
    final selectedDay = schedule.isNotEmpty ? schedule[safeIndex] : null;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Card(
          elevation: 1,
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  plan.title,
                  style: theme.textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                if (plan.summary.isNotEmpty) ...[
                  const SizedBox(height: 6),
                  Text(
                    plan.summary,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                ],
                const SizedBox(height: 12),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    Chip(label: Text(plan.goalLabel)),
                    Chip(label: Text(plan.levelLabel)),
                    Chip(label: Text('${plan.daysPerWeek} days / wk')),
                    Chip(
                      label: Text('~${plan.estimatedMinutesPerSession} min'),
                    ),
                    Chip(label: Text('${plan.weeks} weeks')),
                  ],
                ),
                if (plan.progressionRule.isNotEmpty) ...[
                  const SizedBox(height: 10),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Icon(
                        Icons.trending_up_rounded,
                        size: 18,
                        color: theme.colorScheme.primary,
                      ),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Text(
                          plan.progressionRule,
                          style: theme.textTheme.bodySmall,
                        ),
                      ),
                    ],
                  ),
                ],
                if (plan.weeklyVolumeByMuscle.isNotEmpty) ...[
                  const SizedBox(height: 12),
                  Text(
                    'Weekly Volume (Sets)',
                    style: theme.textTheme.labelMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Wrap(
                    spacing: 6,
                    runSpacing: 6,
                    children: [
                      for (final vol in plan.weeklyVolumeByMuscle)
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: theme.colorScheme.surfaceContainerHighest,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            '${vol.label}: ${vol.sets}',
                            style: theme.textTheme.labelSmall,
                          ),
                        ),
                    ],
                  ),
                ],
              ],
            ),
          ),
        ),
        if (schedule.isNotEmpty) ...[
          const SizedBox(height: 14),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                for (var i = 0; i < schedule.length; i++)
                  Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: ChoiceChip(
                      avatar: schedule[i].locked
                          ? const Icon(Icons.lock_outline_rounded, size: 16)
                          : null,
                      label:
                          Text('Day ${schedule[i].day}: ${schedule[i].name}'),
                      selected: safeIndex == i,
                      onSelected: (_) => setState(() => _selectedDayIndex = i),
                    ),
                  ),
              ],
            ),
          ),
        ],
        if (selectedDay != null) ...[
          const SizedBox(height: 14),
          if (selectedDay.locked)
            _buildLockedDayCard(context, selectedDay, response.tierAccess)
          else
            _buildUnlockedDayContent(context, selectedDay),
        ],
      ],
    );
  }

  Widget _buildLockedDayCard(
    BuildContext context,
    WorkoutDay day,
    PlanTierAccess tierAccess,
  ) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Card(
      color: colors.secondaryContainer.withValues(alpha: 0.45),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.lock_rounded, color: colors.primary),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'Day ${day.day} — ${day.name} (Locked)',
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              tierAccess.upgradeMessage ??
                  'Upgrade your ExerciseDeck API plan to unlock full multi-day workout schedules with HD animations.',
              style: theme.textTheme.bodyMedium,
            ),
            if (day.previewExerciseNames.isNotEmpty) ...[
              const SizedBox(height: 12),
              Text(
                'Included exercises preview:',
                style: theme.textTheme.labelLarge,
              ),
              const SizedBox(height: 6),
              for (final name in day.previewExerciseNames)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 2),
                  child: Row(
                    children: [
                      const Icon(Icons.check_circle_outline_rounded, size: 16),
                      const SizedBox(width: 6),
                      Expanded(child: Text(name)),
                    ],
                  ),
                ),
            ],
            const SizedBox(height: 14),
            FilledButton.icon(
              onPressed: _handleUpgrade,
              icon: const Icon(Icons.rocket_launch_rounded),
              label: const Text('Unlock All Days'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildUnlockedDayContent(BuildContext context, WorkoutDay day) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (day.warmup.isNotEmpty) ...[
          Text(
            'Warm-Up',
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 8),
          for (final item in day.warmup)
            Card(
              margin: const EdgeInsets.only(bottom: 10),
              child: ListTile(
                leading: CircleAvatar(
                  child: Text('${item.order}'),
                ),
                title: Text(item.exercise.name),
                subtitle: Text('${item.durationSeconds}s mobility drill'),
                onTap: widget.onExerciseTap != null
                    ? () => widget.onExerciseTap!(item.exercise)
                    : null,
              ),
            ),
          const SizedBox(height: 8),
        ],
        Text(
          'Main Workout (${day.exercises.length} '
          '${day.exercises.length == 1 ? 'exercise' : 'exercises'} '
          '• ~${day.estimatedMinutes} min)',
          style: theme.textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 10),
        for (final slot in day.exercises)
          Card(
            margin: const EdgeInsets.only(bottom: 14),
            clipBehavior: Clip.antiAlias,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                ExerciseAnimationPlayer(
                  media: slot.exercise.media,
                  variant: _variant,
                  onVariantChanged: (next) => setState(() => _variant = next),
                  autoPlay: false,
                  borderRadius: BorderRadius.zero,
                  brandLogo: widget.brandLogo,
                  brandLogoAlignment: widget.brandLogoAlignment,
                  imageBuilder: widget.imageBuilder,
                  videoBuilder: widget.videoBuilder,
                ),
                InkWell(
                  onTap: widget.onExerciseTap != null
                      ? () => widget.onExerciseTap!(slot.exercise)
                      : null,
                  child: Padding(
                    padding: const EdgeInsets.all(14),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            CircleAvatar(
                              radius: 13,
                              child: Text(
                                '${slot.order}',
                                style: theme.textTheme.labelSmall,
                              ),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                slot.exercise.name,
                                style: theme.textTheme.titleMedium?.copyWith(
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                            if (slot.roleLabel.isNotEmpty)
                              Text(
                                slot.roleLabel,
                                style: theme.textTheme.labelSmall?.copyWith(
                                  color: theme.colorScheme.primary,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        Wrap(
                          spacing: 8,
                          runSpacing: 6,
                          children: [
                            _PrescriptionPill(
                              label: '${slot.sets} × ${slot.reps}',
                            ),
                            _PrescriptionPill(
                              label: 'Rest ${slot.restSeconds}s',
                            ),
                            _PrescriptionPill(
                              label: 'RPE ${slot.rpe.toStringAsFixed(1)}',
                            ),
                            if (slot.tempo.isNotEmpty)
                              _PrescriptionPill(label: 'Tempo ${slot.tempo}'),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }
}

class _PrescriptionPill extends StatelessWidget {
  const _PrescriptionPill({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: theme.colorScheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        label,
        style: theme.textTheme.labelSmall?.copyWith(
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}
