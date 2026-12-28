/// Supported localization languages for ExerciseDeck API responses.
enum ExerciseLanguage {
  /// English (`en`).
  en('en', 'English', 'English'),

  /// Spanish (`es`).
  es('es', 'Spanish', 'Español'),

  /// French (`fr`).
  fr('fr', 'French', 'Français'),

  /// German (`de`).
  de('de', 'German', 'Deutsch'),

  /// Portuguese (`pt`).
  pt('pt', 'Portuguese', 'Português'),

  /// Italian (`it`).
  it('it', 'Italian', 'Italiano');

  const ExerciseLanguage(this.code, this.name, this.nativeName);

  /// Two-letter ISO 639-1 language code sent as the `lang` parameter.
  final String code;

  /// English display name of the language.
  final String name;

  /// Native display name of the language.
  final String nativeName;

  /// Parses a language [code] into an [ExerciseLanguage], defaulting to
  /// [ExerciseLanguage.en] for unrecognized values.
  static ExerciseLanguage fromCode(String? code) {
    if (code == null || code.trim().isEmpty) {
      return ExerciseLanguage.en;
    }
    final normalized = code.trim().toLowerCase();
    final short =
        normalized.length >= 2 ? normalized.substring(0, 2) : normalized;
    for (final lang in ExerciseLanguage.values) {
      if (lang.code == short) {
        return lang;
      }
    }
    return ExerciseLanguage.en;
  }
}

/// Character gender variants returned in exercise media responses.
enum ExerciseGender {
  /// Returns both female and male character media variants.
  both('both'),

  /// Returns only the female character media variant.
  female('female'),

  /// Returns only the male character media variant.
  male('male');

  const ExerciseGender(this.value);

  /// Query or request body value accepted by the API.
  final String value;

  /// Parses an API [value] into an [ExerciseGender], defaulting to [both].
  static ExerciseGender fromValue(String? value) {
    switch (value?.trim().toLowerCase()) {
      case 'female':
        return ExerciseGender.female;
      case 'male':
        return ExerciseGender.male;
      default:
        return ExerciseGender.both;
    }
  }
}

/// Specific character media variant displayed in UI widgets.
enum MediaVariant {
  /// Female illustrated character animation and stills.
  female('female', 'Female'),

  /// Male illustrated character animation and stills.
  male('male', 'Male');

  const MediaVariant(this.value, this.label);

  /// Wire identifier (`female` or `male`).
  final String value;

  /// Default English label for UI controls.
  final String label;
}

/// Payload detail level requested from exercise and plan endpoints.
enum ExerciseView {
  /// Full coaching payload including technique steps, mistakes, tips, and
  /// variations.
  full('full'),

  /// Lightweight payload optimized for list screens and workout plans.
  compact('compact');

  const ExerciseView(this.value);

  /// Wire value (`full` or `compact`).
  final String value;
}

/// Exercise and workout plan difficulty levels.
enum ExerciseDifficulty {
  /// Entry-level exercises suitable for beginners.
  beginner('beginner', 'Beginner'),

  /// Moderate complexity and load progression.
  intermediate('intermediate', 'Intermediate'),

  /// High skill, stability, or load demands.
  advanced('advanced', 'Advanced');

  const ExerciseDifficulty(this.value, this.label);

  /// Wire value accepted by the API.
  final String value;

  /// Default English display label.
  final String label;

  /// Parses [value] into an [ExerciseDifficulty], returning `null` if unknown.
  static ExerciseDifficulty? tryParse(String? value) {
    switch (value?.trim().toLowerCase()) {
      case 'beginner':
        return ExerciseDifficulty.beginner;
      case 'intermediate':
        return ExerciseDifficulty.intermediate;
      case 'advanced':
        return ExerciseDifficulty.advanced;
      default:
        return null;
    }
  }
}

/// Primary movement force direction of an exercise.
enum ExerciseForce {
  /// Pushing movement away from the torso or floor.
  push('push'),

  /// Pulling movement toward the torso.
  pull('pull'),

  /// Isometric or static hold movement.
  staticForce('static');

  const ExerciseForce(this.value);

  /// Wire value accepted by the API (`push`, `pull`, or `static`).
  final String value;

  /// Parses [value] into an [ExerciseForce], returning `null` if unknown.
  static ExerciseForce? tryParse(String? value) {
    switch (value?.trim().toLowerCase()) {
      case 'push':
        return ExerciseForce.push;
      case 'pull':
        return ExerciseForce.pull;
      case 'static':
        return ExerciseForce.staticForce;
      default:
        return null;
    }
  }
}

/// Joint mechanic classification of an exercise.
enum ExerciseMechanic {
  /// Multi-joint compound movement.
  compound('compound'),

  /// Single-joint isolation movement.
  isolation('isolation');

  const ExerciseMechanic(this.value);

  /// Wire value accepted by the API.
  final String value;

  /// Parses [value] into an [ExerciseMechanic], returning `null` if unknown.
  static ExerciseMechanic? tryParse(String? value) {
    switch (value?.trim().toLowerCase()) {
      case 'compound':
        return ExerciseMechanic.compound;
      case 'isolation':
        return ExerciseMechanic.isolation;
      default:
        return null;
    }
  }
}

/// Sort order for `GET /v1/exercises` when no text search `q` is supplied.
enum ExerciseSort {
  /// Alphabetical ascending by exercise name (`name`).
  name('name'),

  /// Alphabetical descending by exercise name (`-name`).
  nameDesc('-name'),

  /// Beginner to advanced (`difficulty`).
  difficulty('difficulty'),

  /// Advanced to beginner (`-difficulty`).
  difficultyDesc('-difficulty'),

  /// Grouped alphabetically by primary muscle (`muscle`).
  muscle('muscle');

  const ExerciseSort(this.value);

  /// Wire value sent as the `sort` query parameter.
  final String value;
}

/// Supported workout goals for curated and personalized workout plans.
enum WorkoutGoal {
  /// Hypertrophy and lean muscle growth (`muscle_gain`).
  muscleGain('muscle_gain', 'Muscle Gain'),

  /// Caloric expenditure and conditioning (`fat_loss`).
  fatLoss('fat_loss', 'Fat Loss'),

  /// Maximal strength progression (`strength`).
  strength('strength', 'Strength'),

  /// Balanced overall health and fitness (`general_fitness`).
  generalFitness('general_fitness', 'General Fitness'),

  /// Lower-body and glute specialization (`glute_focus`).
  gluteFocus('glute_focus', 'Glute Focus'),

  /// Power, explosiveness, and athletic performance (`athletic`).
  athletic('athletic', 'Athletic'),

  /// Core strength and trunk stability (`core_focus`).
  coreFocus('core_focus', 'Core Focus'),

  /// Joint mobility, flexibility, and recovery (`mobility`).
  mobility('mobility', 'Mobility');

  const WorkoutGoal(this.value, this.label);

  /// Wire value accepted by `/v1/plans` and `/v1/plans/recommend`.
  final String value;

  /// Default English display label.
  final String label;

  /// Parses [value] into a [WorkoutGoal], returning `null` if unknown.
  static WorkoutGoal? tryParse(String? value) {
    final normalized = value?.trim().toLowerCase();
    for (final goal in WorkoutGoal.values) {
      if (goal.value == normalized) {
        return goal;
      }
    }
    return null;
  }
}

/// Built-in equipment presets supported by the workout plan engine.
enum EquipmentPreset {
  /// Full commercial gym access (`full_gym`).
  fullGym('full_gym', 'Full Gym'),

  /// Home setup with dumbbells and bodyweight (`home_dumbbells`).
  homeDumbbells('home_dumbbells', 'Home Dumbbells'),

  /// Zero-equipment bodyweight training (`bodyweight`).
  bodyweight('bodyweight', 'Bodyweight Only'),

  /// Kettlebell and bodyweight training (`kettlebell`).
  kettlebell('kettlebell', 'Kettlebell'),

  /// Resistance bands and bodyweight training (`bands`).
  bands('bands', 'Resistance Bands');

  const EquipmentPreset(this.value, this.label);

  /// Wire value accepted by the plan endpoints.
  final String value;

  /// Default English display label.
  final String label;

  /// Parses [value] into an [EquipmentPreset], returning `null` if unknown.
  static EquipmentPreset? tryParse(String? value) {
    final normalized = value?.trim().toLowerCase();
    for (final preset in EquipmentPreset.values) {
      if (preset.value == normalized) {
        return preset;
      }
    }
    return null;
  }
}
