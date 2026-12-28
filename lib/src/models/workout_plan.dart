import 'enums.dart';
import 'exercise.dart';

/// Tier-level workout plan hydration limits returned on plan endpoints.
class PlanTierLimits {
  /// Creates a [PlanTierLimits].
  const PlanTierLimits({
    required this.tier,
    required this.maxHydratedDays,
    required this.previewOnly,
  });

  /// Parses a [PlanTierLimits] from a JSON map.
  factory PlanTierLimits.fromJson(Map<String, dynamic> json) {
    return PlanTierLimits(
      tier: json['tier']?.toString() ?? 'free',
      maxHydratedDays: (json['maxHydratedDays'] as num?)?.toInt() ?? 1,
      previewOnly: json['previewOnly'] == true,
    );
  }

  /// Active tier ID (for example `free`, `starter`, `pro`, or `business`).
  final String tier;

  /// Maximum number of days hydrated with signed exercise media per plan.
  final int maxHydratedDays;

  /// Whether plans are restricted to preview mode on the active tier.
  final bool previewOnly;
}

/// Machine identifier paired with a localized display label.
class LabeledOption {
  /// Creates a [LabeledOption].
  const LabeledOption({
    required this.id,
    required this.label,
  });

  /// Parses a [LabeledOption] from a JSON map.
  factory LabeledOption.fromJson(Map<String, dynamic> json) {
    return LabeledOption(
      id: json['id']?.toString() ?? '',
      label: json['label']?.toString() ?? '',
    );
  }

  /// Stable API identifier.
  final String id;

  /// Localized human-readable label.
  final String label;
}

/// Equipment preset descriptor returned by `GET /v1/plans/meta`.
class EquipmentPresetInfo {
  /// Creates an [EquipmentPresetInfo].
  const EquipmentPresetInfo({
    required this.id,
    required this.label,
    required this.equipment,
  });

  /// Parses an [EquipmentPresetInfo] from a JSON map.
  factory EquipmentPresetInfo.fromJson(Map<String, dynamic> json) {
    final rawEq = json['equipment'];
    return EquipmentPresetInfo(
      id: json['id']?.toString() ?? '',
      label: json['label']?.toString() ?? '',
      equipment: rawEq is List
          ? rawEq.map((e) => e.toString()).toList()
          : const <String>[],
    );
  }

  /// Stable preset identifier (for example `home_dumbbells`).
  final String id;

  /// Localized preset label.
  final String label;

  /// Underlying catalog equipment IDs included in this preset.
  final List<String> equipment;
}

/// Inclusive integer range returned in plan metadata.
class IntRange {
  /// Creates an [IntRange].
  const IntRange({
    required this.min,
    required this.max,
  });

  /// Parses an [IntRange] from a JSON map.
  factory IntRange.fromJson(Map<String, dynamic> json) {
    return IntRange(
      min: (json['min'] as num?)?.toInt() ?? 0,
      max: (json['max'] as num?)?.toInt() ?? 0,
    );
  }

  /// Minimum supported value.
  final int min;

  /// Maximum supported value.
  final int max;
}

/// Response returned by `GET /v1/plans/meta`.
class PlansMetaResponse {
  /// Creates a [PlansMetaResponse].
  const PlansMetaResponse({
    required this.language,
    required this.totalCuratedPlans,
    required this.goals,
    required this.levels,
    required this.equipmentPresets,
    required this.daysPerWeekRange,
    required this.durationMinutesRange,
    required this.tierLimits,
  });

  /// Parses a [PlansMetaResponse] from a JSON map.
  factory PlansMetaResponse.fromJson(Map<String, dynamic> json) {
    return PlansMetaResponse(
      language: ExerciseLanguage.fromCode(json['language']?.toString()),
      totalCuratedPlans: (json['totalCuratedPlans'] as num?)?.toInt() ?? 0,
      goals: _parseList(json['goals'], LabeledOption.fromJson),
      levels: _parseList(json['levels'], LabeledOption.fromJson),
      equipmentPresets:
          _parseList(json['equipmentPresets'], EquipmentPresetInfo.fromJson),
      daysPerWeekRange: IntRange.fromJson(
        json['daysPerWeekRange'] is Map<String, dynamic>
            ? json['daysPerWeekRange'] as Map<String, dynamic>
            : const {'min': 1, 'max': 6},
      ),
      durationMinutesRange: IntRange.fromJson(
        json['durationMinutesRange'] is Map<String, dynamic>
            ? json['durationMinutesRange'] as Map<String, dynamic>
            : const {'min': 15, 'max': 90},
      ),
      tierLimits: PlanTierLimits.fromJson(
        json['tierLimits'] is Map<String, dynamic>
            ? json['tierLimits'] as Map<String, dynamic>
            : const {},
      ),
    );
  }

  /// Language used to localize labels.
  final ExerciseLanguage language;

  /// Total curated pre-built workout plan blueprints available.
  final int totalCuratedPlans;

  /// Supported workout goals with localized labels.
  final List<LabeledOption> goals;

  /// Supported difficulty levels with localized labels.
  final List<LabeledOption> levels;

  /// Supported equipment presets and their included equipment lists.
  final List<EquipmentPresetInfo> equipmentPresets;

  /// Allowed `daysPerWeek` input range (1–6).
  final IntRange daysPerWeekRange;

  /// Allowed `durationMinutes` input range (15–90).
  final IntRange durationMinutesRange;

  /// Hydration limits for the caller's API tier.
  final PlanTierLimits tierLimits;
}

/// Summary outline for one day inside a [CuratedPlanSummary].
class PlanDayOutline {
  /// Creates a [PlanDayOutline].
  const PlanDayOutline({
    required this.day,
    required this.name,
    required this.exerciseCount,
    required this.focusMuscles,
  });

  /// Parses a [PlanDayOutline] from a JSON map.
  factory PlanDayOutline.fromJson(Map<String, dynamic> json) {
    final rawMuscles = json['focusMuscles'];
    return PlanDayOutline(
      day: (json['day'] as num?)?.toInt() ?? 1,
      name: json['name']?.toString() ?? '',
      exerciseCount: (json['exerciseCount'] as num?)?.toInt() ?? 0,
      focusMuscles: rawMuscles is List
          ? rawMuscles.map((e) => e.toString()).toList()
          : const <String>[],
    );
  }

  /// One-based day index in the weekly split.
  final int day;

  /// Localized title for this training day.
  final String name;

  /// Number of main exercises scheduled for this day.
  final int exerciseCount;

  /// Machine keys of the primary muscles targeted on this day.
  final List<String> focusMuscles;
}

/// Summary card for a curated pre-built workout plan from `GET /v1/plans`.
class CuratedPlanSummary {
  /// Creates a [CuratedPlanSummary].
  const CuratedPlanSummary({
    required this.slug,
    required this.title,
    required this.summary,
    required this.goal,
    required this.goalLabel,
    this.secondaryGoals = const [],
    required this.level,
    required this.levelLabel,
    required this.daysPerWeek,
    required this.weeks,
    required this.estimatedMinutes,
    required this.equipmentPreset,
    required this.equipmentPresetLabel,
    this.tags = const [],
    this.targetMuscles = const [],
    required this.totalExercises,
    this.dayOutlines = const [],
  });

  /// Parses a [CuratedPlanSummary] from a JSON map.
  factory CuratedPlanSummary.fromJson(Map<String, dynamic> json) {
    return CuratedPlanSummary(
      slug: json['slug']?.toString() ?? '',
      title: json['title']?.toString() ?? '',
      summary: json['summary']?.toString() ?? '',
      goal: json['goal']?.toString() ?? '',
      goalLabel: json['goalLabel']?.toString() ?? '',
      secondaryGoals: _asStringList(json['secondaryGoals']),
      level: json['level']?.toString() ?? '',
      levelLabel: json['levelLabel']?.toString() ?? '',
      daysPerWeek: (json['daysPerWeek'] as num?)?.toInt() ?? 0,
      weeks: (json['weeks'] as num?)?.toInt() ?? 0,
      estimatedMinutes: (json['estimatedMinutes'] as num?)?.toInt() ?? 0,
      equipmentPreset: json['equipmentPreset']?.toString() ?? '',
      equipmentPresetLabel: json['equipmentPresetLabel']?.toString() ?? '',
      tags: _asStringList(json['tags']),
      targetMuscles: _parseList(json['targetMuscles'], LabeledOption.fromJson),
      totalExercises: (json['totalExercises'] as num?)?.toInt() ?? 0,
      dayOutlines: _parseList(json['dayOutlines'], PlanDayOutline.fromJson),
    );
  }

  /// Unique blueprint slug used with `GET /v1/plans/{slug}`.
  final String slug;

  /// Localized program title.
  final String title;

  /// Localized program description.
  final String summary;

  /// Primary goal machine key.
  final String goal;

  /// Localized primary goal label.
  final String goalLabel;

  /// Additional secondary goals supported by this program.
  final List<String> secondaryGoals;

  /// Difficulty level machine key.
  final String level;

  /// Localized difficulty level label.
  final String levelLabel;

  /// Default training frequency in days per week.
  final int daysPerWeek;

  /// Recommended program duration in weeks.
  final int weeks;

  /// Estimated duration per workout session in minutes.
  final int estimatedMinutes;

  /// Default equipment preset ID.
  final String equipmentPreset;

  /// Localized default equipment preset label.
  final String equipmentPresetLabel;

  /// Descriptive tags for filtering and badges.
  final List<String> tags;

  /// Muscles targeted across the weekly split.
  final List<LabeledOption> targetMuscles;

  /// Total main exercise slots across the full weekly split.
  final int totalExercises;

  /// High-level outline for each training day.
  final List<PlanDayOutline> dayOutlines;
}

/// Response returned by `GET /v1/plans`.
class CuratedPlansResponse {
  /// Creates a [CuratedPlansResponse].
  const CuratedPlansResponse({
    required this.language,
    required this.count,
    required this.tierLimits,
    required this.plans,
  });

  /// Parses a [CuratedPlansResponse] from a JSON map.
  factory CuratedPlansResponse.fromJson(Map<String, dynamic> json) {
    final plans = _parseList(json['plans'], CuratedPlanSummary.fromJson);
    return CuratedPlansResponse(
      language: ExerciseLanguage.fromCode(json['language']?.toString()),
      count: (json['count'] as num?)?.toInt() ?? plans.length,
      tierLimits: PlanTierLimits.fromJson(
        json['tierLimits'] is Map<String, dynamic>
            ? json['tierLimits'] as Map<String, dynamic>
            : const {},
      ),
      plans: plans,
    );
  }

  /// Language applied to localized text fields.
  final ExerciseLanguage language;

  /// Number of matching curated plans returned.
  final int count;

  /// Plan hydration limits for the authenticated tier.
  final PlanTierLimits tierLimits;

  /// Matching curated workout plan summaries.
  final List<CuratedPlanSummary> plans;
}

/// Tier hydration status included in hydrated workout plan responses.
class PlanTierAccess {
  /// Creates a [PlanTierAccess].
  const PlanTierAccess({
    required this.tier,
    required this.hydratedDays,
    required this.totalDays,
    required this.lockedDays,
    this.upgradeMessage,
  });

  /// Parses a [PlanTierAccess] from a JSON map.
  factory PlanTierAccess.fromJson(Map<String, dynamic> json) {
    return PlanTierAccess(
      tier: json['tier']?.toString() ?? 'free',
      hydratedDays: (json['hydratedDays'] as num?)?.toInt() ?? 0,
      totalDays: (json['totalDays'] as num?)?.toInt() ?? 0,
      lockedDays: (json['lockedDays'] as num?)?.toInt() ?? 0,
      upgradeMessage: json['upgradeMessage']?.toString(),
    );
  }

  /// Active subscription tier (`free`, `starter`, `pro`, `business`, or
  /// `internal`).
  final String tier;

  /// Number of days returned with full signed exercise media.
  final int hydratedDays;

  /// Total days in the requested workout split.
  final int totalDays;

  /// Number of days returned as locked previews due to tier limits.
  final int lockedDays;

  /// Server-provided upgrade call-to-action when [lockedDays] is greater than
  /// zero.
  final String? upgradeMessage;

  /// Whether one or more days in the schedule are tier-locked.
  bool get hasLockedDays => lockedDays > 0;
}

/// Total weekly working sets prescribed for a single muscle group.
class MuscleWeeklyVolume {
  /// Creates a [MuscleWeeklyVolume].
  const MuscleWeeklyVolume({
    required this.muscle,
    required this.label,
    required this.sets,
  });

  /// Parses a [MuscleWeeklyVolume] from a JSON map.
  factory MuscleWeeklyVolume.fromJson(Map<String, dynamic> json) {
    return MuscleWeeklyVolume(
      muscle: json['muscle']?.toString() ?? '',
      label: json['label']?.toString() ?? '',
      sets: (json['sets'] as num?)?.toInt() ?? 0,
    );
  }

  /// Muscle group machine key.
  final String muscle;

  /// Localized muscle group name.
  final String label;

  /// Total prescribed working sets across the week.
  final int sets;
}

/// Warm-up mobility or stretching drill scheduled before a workout day.
class WarmupItem {
  /// Creates a [WarmupItem].
  const WarmupItem({
    required this.order,
    required this.durationSeconds,
    required this.exercise,
  });

  /// Parses a [WarmupItem] from a JSON map.
  factory WarmupItem.fromJson(Map<String, dynamic> json) {
    return WarmupItem(
      order: (json['order'] as num?)?.toInt() ?? 1,
      durationSeconds: (json['durationSeconds'] as num?)?.toInt() ?? 40,
      exercise: Exercise.fromJson(
        json['exercise'] is Map<String, dynamic>
            ? json['exercise'] as Map<String, dynamic>
            : const {},
      ),
    );
  }

  /// One-based warm-up sequence order.
  final int order;

  /// Suggested hold or drill duration in seconds.
  final int durationSeconds;

  /// Hydrated exercise record with signed media.
  final Exercise exercise;
}

/// Single prescribed exercise slot within a hydrated [WorkoutDay].
class PlannedExercise {
  /// Creates a [PlannedExercise].
  const PlannedExercise({
    required this.order,
    required this.role,
    required this.roleLabel,
    required this.sets,
    required this.reps,
    required this.restSeconds,
    required this.rpe,
    required this.tempo,
    required this.adapted,
    this.swapReason,
    required this.exercise,
  });

  /// Parses a [PlannedExercise] from a JSON map.
  factory PlannedExercise.fromJson(Map<String, dynamic> json) {
    return PlannedExercise(
      order: (json['order'] as num?)?.toInt() ?? 1,
      role: json['role']?.toString() ?? 'compound_secondary',
      roleLabel: json['roleLabel']?.toString() ?? '',
      sets: (json['sets'] as num?)?.toInt() ?? 3,
      reps: json['reps']?.toString() ?? '10-12',
      restSeconds: (json['restSeconds'] as num?)?.toInt() ?? 60,
      rpe: (json['rpe'] as num?)?.toDouble() ?? 8.0,
      tempo: json['tempo']?.toString() ?? '',
      adapted: json['adapted'] == true,
      swapReason: json['swapReason']?.toString(),
      exercise: Exercise.fromJson(
        json['exercise'] is Map<String, dynamic>
            ? json['exercise'] as Map<String, dynamic>
            : const {},
      ),
    );
  }

  /// One-based order within the training session.
  final int order;

  /// Slot role key (for example `compound_primary`, `isolation`, or `core`).
  final String role;

  /// Localized human-readable role label.
  final String roleLabel;

  /// Prescribed number of working sets.
  final int sets;

  /// Prescribed repetition range or hold time (for example `8-10` or `45 sec`).
  final String reps;

  /// Rest interval between sets in seconds.
  final int restSeconds;

  /// Target Rating of Perceived Exertion (1–10 scale).
  final double rpe;

  /// Prescribed repetition tempo string.
  final String tempo;

  /// Whether this exercise was dynamically adapted from the base blueprint.
  final bool adapted;

  /// Reason for dynamic substitution (for example `equipment_adapted`), if
  /// adapted.
  final String? swapReason;

  /// Hydrated exercise record with signed media.
  final Exercise exercise;
}

/// Single day in a hydrated or tier-locked workout plan schedule.
class WorkoutDay {
  /// Creates a [WorkoutDay].
  const WorkoutDay({
    required this.day,
    required this.name,
    this.focusMuscles = const [],
    required this.estimatedMinutes,
    required this.exerciseCount,
    required this.locked,
    this.upgradeRequired = false,
    this.previewExerciseNames = const [],
    this.warmup = const [],
    this.exercises = const [],
  });

  /// Parses a [WorkoutDay] from a JSON map.
  factory WorkoutDay.fromJson(Map<String, dynamic> json) {
    return WorkoutDay(
      day: (json['day'] as num?)?.toInt() ?? 1,
      name: json['name']?.toString() ?? '',
      focusMuscles: _parseList(json['focusMuscles'], LabeledOption.fromJson),
      estimatedMinutes: (json['estimatedMinutes'] as num?)?.toInt() ?? 45,
      exerciseCount: (json['exerciseCount'] as num?)?.toInt() ?? 0,
      locked: json['locked'] == true,
      upgradeRequired: json['upgradeRequired'] == true,
      previewExerciseNames: _asStringList(json['previewExerciseNames']),
      warmup: _parseList(json['warmup'], WarmupItem.fromJson),
      exercises: _parseList(json['exercises'], PlannedExercise.fromJson),
    );
  }

  /// One-based day index in the weekly schedule.
  final int day;

  /// Localized title for this workout day.
  final String name;

  /// Target muscle groups emphasized on this day.
  final List<LabeledOption> focusMuscles;

  /// Estimated total session duration in minutes.
  final int estimatedMinutes;

  /// Number of main exercises in this session.
  final int exerciseCount;

  /// Whether this day is locked behind a higher API tier.
  final bool locked;

  /// Whether upgrading the API tier is required to hydrate this day.
  final bool upgradeRequired;

  /// Localized preview exercise names shown when [locked] is `true`.
  final List<String> previewExerciseNames;

  /// Warm-up exercises (empty when [locked] is `true` or warm-ups disabled).
  final List<WarmupItem> warmup;

  /// Hydrated main workout exercises (empty when [locked] is `true`).
  final List<PlannedExercise> exercises;
}

/// Full multi-day workout program returned by `GET /v1/plans/{slug}` and
/// `POST /v1/plans/recommend`.
class WorkoutPlan {
  /// Creates a [WorkoutPlan].
  const WorkoutPlan({
    required this.slug,
    required this.title,
    required this.summary,
    required this.goal,
    required this.goalLabel,
    required this.level,
    required this.levelLabel,
    required this.weeks,
    required this.daysPerWeek,
    required this.estimatedMinutesPerSession,
    required this.equipmentPreset,
    this.equipmentUsed = const [],
    this.progressionRule = '',
    this.seed,
    this.adaptationsApplied = const [],
    this.weeklyVolumeByMuscle = const [],
    this.schedule = const [],
  });

  /// Parses a [WorkoutPlan] from a JSON map.
  factory WorkoutPlan.fromJson(Map<String, dynamic> json) {
    return WorkoutPlan(
      slug: json['slug']?.toString() ?? '',
      title: json['title']?.toString() ?? '',
      summary: json['summary']?.toString() ?? '',
      goal: json['goal']?.toString() ?? '',
      goalLabel: json['goalLabel']?.toString() ?? '',
      level: json['level']?.toString() ?? '',
      levelLabel: json['levelLabel']?.toString() ?? '',
      weeks: (json['weeks'] as num?)?.toInt() ?? 4,
      daysPerWeek: (json['daysPerWeek'] as num?)?.toInt() ?? 0,
      estimatedMinutesPerSession:
          (json['estimatedMinutesPerSession'] as num?)?.toInt() ?? 45,
      equipmentPreset: json['equipmentPreset']?.toString() ?? '',
      equipmentUsed: _asStringList(json['equipmentUsed']),
      progressionRule: json['progressionRule']?.toString() ?? '',
      seed: json['seed']?.toString(),
      adaptationsApplied: _asStringList(json['adaptationsApplied']),
      weeklyVolumeByMuscle:
          _parseList(json['weeklyVolumeByMuscle'], MuscleWeeklyVolume.fromJson),
      schedule: _parseList(json['schedule'], WorkoutDay.fromJson),
    );
  }

  /// Base blueprint slug from which this plan was resolved.
  final String slug;

  /// Localized program title.
  final String title;

  /// Localized program summary.
  final String summary;

  /// Resolved training goal key.
  final String goal;

  /// Localized training goal label.
  final String goalLabel;

  /// Resolved experience level key.
  final String level;

  /// Localized experience level label.
  final String levelLabel;

  /// Suggested program block length in weeks.
  final int weeks;

  /// Number of workout days per week in [schedule].
  final int daysPerWeek;

  /// Average estimated session length in minutes.
  final int estimatedMinutesPerSession;

  /// Resolved equipment preset key.
  final String equipmentPreset;

  /// Equipment types used during exercise resolution.
  final List<String> equipmentUsed;

  /// Localized progressive overload coaching rule.
  final String progressionRule;

  /// Deterministic variation seed echoed back, if supplied.
  final String? seed;

  /// List of automatic adaptations applied (such as `equipment_adapted`).
  final List<String> adaptationsApplied;

  /// Weekly working sets grouped by primary muscle.
  final List<MuscleWeeklyVolume> weeklyVolumeByMuscle;

  /// Ordered daily workout schedule.
  final List<WorkoutDay> schedule;
}

/// Top-level response returned by `GET /v1/plans/{slug}` and
/// `POST /v1/plans/recommend`.
class WorkoutPlanResponse {
  /// Creates a [WorkoutPlanResponse].
  const WorkoutPlanResponse({
    required this.language,
    required this.tierAccess,
    required this.plan,
  });

  /// Parses a [WorkoutPlanResponse] from a JSON map.
  factory WorkoutPlanResponse.fromJson(Map<String, dynamic> json) {
    return WorkoutPlanResponse(
      language: ExerciseLanguage.fromCode(json['language']?.toString()),
      tierAccess: PlanTierAccess.fromJson(
        json['tierAccess'] is Map<String, dynamic>
            ? json['tierAccess'] as Map<String, dynamic>
            : const {},
      ),
      plan: WorkoutPlan.fromJson(
        json['plan'] is Map<String, dynamic>
            ? json['plan'] as Map<String, dynamic>
            : const {},
      ),
    );
  }

  /// Language applied to localized plan and exercise fields.
  final ExerciseLanguage language;

  /// Tier hydration summary including any locked days and upgrade message.
  final PlanTierAccess tierAccess;

  /// Resolved workout program and daily schedule.
  final WorkoutPlan plan;
}

/// Request payload for `POST /v1/plans/recommend`.
class WorkoutPlanRequest {
  /// Creates a [WorkoutPlanRequest] from user onboarding preferences.
  ///
  /// Supply either [equipmentPreset] or a custom list of [equipment] IDs. If
  /// both are provided, [equipment] takes precedence.
  const WorkoutPlanRequest({
    this.goal = WorkoutGoal.muscleGain,
    this.level = ExerciseDifficulty.intermediate,
    this.daysPerWeek = 4,
    this.durationMinutes = 45,
    this.equipmentPreset,
    this.equipment,
    this.focusMuscles,
    this.excludeMuscles,
    this.includeWarmup = true,
    this.gender,
    this.view = ExerciseView.compact,
    this.language,
    this.seed,
  });

  /// Primary training goal.
  final WorkoutGoal goal;

  /// User experience level.
  final ExerciseDifficulty level;

  /// Desired training days per week (1–6).
  final int daysPerWeek;

  /// Target session length in minutes (15–90).
  final int durationMinutes;

  /// Built-in equipment preset, used when [equipment] is not provided.
  final EquipmentPreset? equipmentPreset;

  /// Explicit equipment IDs (for example `['dumbbell', 'body only']`).
  final List<String>? equipment;

  /// Extra muscles to emphasize across the weekly split.
  final List<String>? focusMuscles;

  /// Muscles to avoid (for example `['lower_back']` for injury-safe plans).
  final List<String>? excludeMuscles;

  /// Whether to include dynamic warm-up stretches before each session.
  final bool includeWarmup;

  /// Character media variant preference; defaults to the client default when
  /// `null`.
  final ExerciseGender? gender;

  /// Exercise payload detail level (`compact` or `full`).
  final ExerciseView view;

  /// Response language; defaults to the client default when `null`.
  final ExerciseLanguage? language;

  /// Optional deterministic seed to produce alternative exercise selections.
  final String? seed;

  /// Serializes this request into the JSON body expected by
  /// `POST /v1/plans/recommend`.
  Map<String, dynamic> toJson({
    ExerciseGender? fallbackGender,
    ExerciseLanguage? fallbackLanguage,
  }) {
    final effectiveGender = gender ?? fallbackGender;
    final effectiveLanguage = language ?? fallbackLanguage;
    final equipmentValue = (equipment != null && equipment!.isNotEmpty)
        ? equipment
        : equipmentPreset?.value;

    return {
      'goal': goal.value,
      'level': level.value,
      'daysPerWeek': daysPerWeek,
      'durationMinutes': durationMinutes,
      if (equipmentValue != null) 'equipment': equipmentValue,
      if (focusMuscles != null && focusMuscles!.isNotEmpty)
        'focusMuscles': focusMuscles,
      if (excludeMuscles != null && excludeMuscles!.isNotEmpty)
        'excludeMuscles': excludeMuscles,
      'includeWarmup': includeWarmup,
      if (effectiveGender != null) 'gender': effectiveGender.value,
      'view': view.value,
      if (effectiveLanguage != null) 'lang': effectiveLanguage.code,
      if (seed != null && seed!.isNotEmpty) 'seed': seed,
    };
  }
}

List<T> _parseList<T>(
  Object? value,
  T Function(Map<String, dynamic>) fromJson,
) {
  if (value is! List) return const [];
  return value.whereType<Map<String, dynamic>>().map(fromJson).toList();
}

List<String> _asStringList(Object? value) {
  if (value is! List) return const [];
  return value
      .where((e) => e != null)
      .map((e) => e.toString())
      .where((s) => s.isNotEmpty)
      .toList();
}
