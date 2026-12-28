import 'enums.dart';

/// Signed media URLs for a single character variant (male or female).
class VariantMedia {
  /// Creates a [VariantMedia] bundle.
  const VariantMedia({
    this.startImage,
    this.endImage,
    this.posterImage,
    this.animationMp4,
    this.animationWebp,
  });

  /// Parses a [VariantMedia] from a JSON map.
  factory VariantMedia.fromJson(Map<String, dynamic> json) {
    return VariantMedia(
      startImage: _asNonEmptyString(json['startImage']),
      endImage: _asNonEmptyString(json['endImage']),
      posterImage: _asNonEmptyString(json['posterImage']),
      animationMp4: _asNonEmptyString(json['animationMp4']),
      animationWebp: _asNonEmptyString(json['animationWebp']),
    );
  }

  /// Signed URL for the starting-position frame image.
  final String? startImage;

  /// Signed URL for the ending-position frame image.
  final String? endImage;

  /// Signed URL for the representative poster thumbnail image.
  final String? posterImage;

  /// Signed URL for the looping MP4 video animation.
  final String? animationMp4;

  /// Signed URL for the looping animated WebP asset.
  final String? animationWebp;

  /// Whether at least one animated media URL is available.
  bool get hasAnimation => animationWebp != null || animationMp4 != null;

  /// Best still preview image URL using poster, start, then end fallback order.
  String? get preferredPreviewImage => posterImage ?? startImage ?? endImage;

  /// Ordered fallback list of image URLs suitable for progressive rendering.
  ///
  /// When [includeAnimationWebp] is `true`, [animationWebp] is placed first.
  List<String> fallbackImageUrls({bool includeAnimationWebp = true}) {
    final candidates = <String?>[
      if (includeAnimationWebp) animationWebp,
      posterImage,
      startImage,
      endImage,
    ];
    final seen = <String>{};
    return [
      for (final url in candidates)
        if (url != null && seen.add(url)) url,
    ];
  }

  /// Serializes this media bundle to a JSON map.
  Map<String, dynamic> toJson() {
    return {
      if (startImage != null) 'startImage': startImage,
      if (endImage != null) 'endImage': endImage,
      if (posterImage != null) 'posterImage': posterImage,
      if (animationMp4 != null) 'animationMp4': animationMp4,
      if (animationWebp != null) 'animationWebp': animationWebp,
    };
  }
}

/// Media container holding signed assets and tier metadata for an exercise.
class ExerciseMedia {
  /// Creates an [ExerciseMedia] container.
  const ExerciseMedia({
    this.resolution = '1280x720',
    this.aspectRatio = '16:9',
    this.watermarked = false,
    this.urlExpiresInSeconds,
    this.offlineCacheAllowed = false,
    this.female,
    this.male,
  });

  /// Parses an [ExerciseMedia] from a JSON map.
  factory ExerciseMedia.fromJson(Map<String, dynamic> json) {
    final femaleMap = _asMap(json['female']);
    final maleMap = _asMap(json['male']);
    return ExerciseMedia(
      resolution: _asNonEmptyString(json['resolution']) ?? '1280x720',
      aspectRatio: _asNonEmptyString(json['aspectRatio']) ?? '16:9',
      watermarked: json['watermarked'] == true,
      urlExpiresInSeconds: _asInt(json['urlExpiresInSeconds']),
      offlineCacheAllowed: json['offlineCacheAllowed'] == true,
      female: femaleMap != null ? VariantMedia.fromJson(femaleMap) : null,
      male: maleMap != null ? VariantMedia.fromJson(maleMap) : null,
    );
  }

  /// Rendered asset resolution (for example `1280x720` or `640x360`).
  final String resolution;

  /// Aspect ratio string (typically `16:9`).
  final String aspectRatio;

  /// Whether the served media assets carry a free-tier watermark.
  final bool watermarked;

  /// Lifetime in seconds before the signed media URLs expire.
  final int? urlExpiresInSeconds;

  /// Whether the current API subscription permits offline media caching.
  final bool offlineCacheAllowed;

  /// Female character variant media, if requested and available.
  final VariantMedia? female;

  /// Male character variant media, if requested and available.
  final VariantMedia? male;

  /// Whether both female and male character variants are present.
  bool get hasBothVariants => female != null && male != null;

  /// Available [MediaVariant] options present in this payload.
  List<MediaVariant> get availableVariants => [
        if (female != null) MediaVariant.female,
        if (male != null) MediaVariant.male,
      ];

  /// Returns the [VariantMedia] matching [variant], falling back to whichever
  /// variant is available when [fallback] is `true`.
  VariantMedia? variantFor(MediaVariant variant, {bool fallback = true}) {
    final primary = variant == MediaVariant.female ? female : male;
    if (primary != null || !fallback) {
      return primary;
    }
    return variant == MediaVariant.female ? male : female;
  }

  /// Serializes this media container to a JSON map.
  Map<String, dynamic> toJson() {
    return {
      'resolution': resolution,
      'aspectRatio': aspectRatio,
      'watermarked': watermarked,
      if (urlExpiresInSeconds != null)
        'urlExpiresInSeconds': urlExpiresInSeconds,
      'offlineCacheAllowed': offlineCacheAllowed,
      if (female != null) 'female': female!.toJson(),
      if (male != null) 'male': male!.toJson(),
    };
  }
}

/// Equipment requirements for an exercise.
class ExerciseEquipment {
  /// Creates an [ExerciseEquipment] description.
  const ExerciseEquipment({
    required this.primary,
    this.primaryLabel,
    this.requiredItems = const [],
  });

  /// Parses equipment from either a full equipment object or compact exercise
  /// fields.
  factory ExerciseEquipment.fromExerciseJson(Map<String, dynamic> json) {
    final raw = json['equipment'];
    if (raw is Map<String, dynamic>) {
      final primary = _asNonEmptyString(raw['primary']) ?? 'body only';
      return ExerciseEquipment(
        primary: primary,
        primaryLabel: _asNonEmptyString(raw['primaryLabel']),
        requiredItems: _asStringList(raw['required']),
      );
    }
    final primary = _asNonEmptyString(raw) ?? 'body only';
    return ExerciseEquipment(
      primary: primary,
      primaryLabel: _asNonEmptyString(json['equipmentLabel']),
    );
  }

  /// Stable machine key for the primary equipment (for example `dumbbell`).
  final String primary;

  /// Localized display label for [primary], if provided by the API.
  final String? primaryLabel;

  /// Localized list of all required equipment items (full view only).
  final List<String> requiredItems;

  /// Human-friendly label falling back to [primary] when [primaryLabel] is
  /// absent.
  String get displayLabel => primaryLabel ?? _titleCase(primary);

  /// Serializes this equipment description to a JSON map.
  Map<String, dynamic> toJson() {
    return {
      'primary': primary,
      if (primaryLabel != null) 'primaryLabel': primaryLabel,
      if (requiredItems.isNotEmpty) 'required': requiredItems,
    };
  }
}

/// Target, secondary, and stabilizer muscle groups for an exercise.
class ExerciseMuscles {
  /// Creates an [ExerciseMuscles] model.
  const ExerciseMuscles({
    required this.primaryGroup,
    this.primaryGroupLabel,
    this.exactTargets = const [],
    this.secondary = const [],
    this.stabilizers = const [],
  });

  /// Parses muscles from either a full `muscles` object or compact exercise
  /// fields (`primaryMuscle` and `secondaryMuscles`).
  factory ExerciseMuscles.fromExerciseJson(Map<String, dynamic> json) {
    final raw = _asMap(json['muscles']);
    if (raw != null) {
      return ExerciseMuscles(
        primaryGroup: _asNonEmptyString(raw['primaryGroup']) ?? '',
        primaryGroupLabel: _asNonEmptyString(raw['primaryGroupLabel']),
        exactTargets: _asStringList(raw['exactTargets']),
        secondary: _asStringList(raw['secondary']),
        stabilizers: _asStringList(raw['stabilizers']),
      );
    }
    return ExerciseMuscles(
      primaryGroup: _asNonEmptyString(json['primaryMuscle']) ?? '',
      primaryGroupLabel: _asNonEmptyString(json['primaryMuscleLabel']),
      secondary: _asStringList(json['secondaryMuscles']),
    );
  }

  /// Stable machine key for the primary muscle group (for example `chest`).
  final String primaryGroup;

  /// Localized display label for [primaryGroup], if provided.
  final String? primaryGroupLabel;

  /// Specific anatomical muscle targets (full view only).
  final List<String> exactTargets;

  /// Secondary synergistic muscles involved in the movement.
  final List<String> secondary;

  /// Stabilizer muscles engaged during execution (full view only).
  final List<String> stabilizers;

  /// Human-friendly label for [primaryGroup].
  String get displayLabel => primaryGroupLabel ?? _titleCase(primaryGroup);

  /// Serializes this muscle model to a JSON map.
  Map<String, dynamic> toJson() {
    return {
      'primaryGroup': primaryGroup,
      if (primaryGroupLabel != null) 'primaryGroupLabel': primaryGroupLabel,
      if (exactTargets.isNotEmpty) 'exactTargets': exactTargets,
      if (secondary.isNotEmpty) 'secondary': secondary,
      if (stabilizers.isNotEmpty) 'stabilizers': stabilizers,
    };
  }
}

/// Structured breathing cues for an exercise.
class ExerciseBreathing {
  /// Creates an [ExerciseBreathing] guide.
  const ExerciseBreathing({
    this.pattern,
    this.inhalePhase,
    this.exhalePhase,
  });

  /// Parses an [ExerciseBreathing] from a JSON map.
  factory ExerciseBreathing.fromJson(Map<String, dynamic> json) {
    return ExerciseBreathing(
      pattern: _asNonEmptyString(json['pattern']),
      inhalePhase: _asNonEmptyString(json['inhalePhase']),
      exhalePhase: _asNonEmptyString(json['exhalePhase']),
    );
  }

  /// Overall breathing guidance summary.
  final String? pattern;

  /// Phase of the repetition where the athlete should inhale.
  final String? inhalePhase;

  /// Phase of the repetition where the athlete should exhale.
  final String? exhalePhase;

  /// Serializes this breathing guide to a JSON map.
  Map<String, dynamic> toJson() {
    return {
      if (pattern != null) 'pattern': pattern,
      if (inhalePhase != null) 'inhalePhase': inhalePhase,
      if (exhalePhase != null) 'exhalePhase': exhalePhase,
    };
  }
}

/// Step-by-step coaching technique instructions for an exercise.
class ExerciseTechnique {
  /// Creates an [ExerciseTechnique] breakdown.
  const ExerciseTechnique({
    this.startingPosition = const [],
    this.execution = const [],
    this.breathing,
    this.tempo,
    this.recommendedSetsReps = const {},
  });

  /// Parses an [ExerciseTechnique] from a JSON map.
  factory ExerciseTechnique.fromJson(Map<String, dynamic> json) {
    final breathingMap = _asMap(json['breathing']);
    final setsRepsMap = _asMap(json['recommendedSetsReps']);
    return ExerciseTechnique(
      startingPosition: _asStringList(json['startingPosition']),
      execution: _asStringList(json['execution']),
      breathing: breathingMap != null
          ? ExerciseBreathing.fromJson(breathingMap)
          : null,
      tempo: _asNonEmptyString(json['tempo']),
      recommendedSetsReps: setsRepsMap != null
          ? setsRepsMap.map((k, v) => MapEntry(k, v?.toString() ?? ''))
          : const {},
    );
  }

  /// Ordered cues for setting up the starting posture.
  final List<String> startingPosition;

  /// Ordered cues for executing each repetition.
  final List<String> execution;

  /// Optional breathing pattern cues.
  final ExerciseBreathing? breathing;

  /// Recommended repetition cadence (for example `2-0-1-0`).
  final String? tempo;

  /// Recommended sets and reps keyed by goal or training style.
  final Map<String, String> recommendedSetsReps;

  /// Serializes this technique object to a JSON map.
  Map<String, dynamic> toJson() {
    return {
      'startingPosition': startingPosition,
      'execution': execution,
      if (breathing != null) 'breathing': breathing!.toJson(),
      if (tempo != null) 'tempo': tempo,
      if (recommendedSetsReps.isNotEmpty)
        'recommendedSetsReps': recommendedSetsReps,
    };
  }
}

/// Common form mistake paired with its corrective coaching cue.
class ExerciseMistake {
  /// Creates an [ExerciseMistake].
  const ExerciseMistake({
    required this.mistake,
    required this.fix,
  });

  /// Parses an [ExerciseMistake] from a JSON map.
  factory ExerciseMistake.fromJson(Map<String, dynamic> json) {
    return ExerciseMistake(
      mistake: _asNonEmptyString(json['mistake']) ?? '',
      fix: _asNonEmptyString(json['fix']) ?? '',
    );
  }

  /// Description of the common technique error.
  final String mistake;

  /// Actionable cue describing how to correct the error.
  final String fix;

  /// Serializes this mistake item to a JSON map.
  Map<String, dynamic> toJson() => {'mistake': mistake, 'fix': fix};
}

/// Suggested regressions, progressions, and equivalent alternatives.
class ExerciseVariations {
  /// Creates an [ExerciseVariations] group.
  const ExerciseVariations({
    this.easier = const [],
    this.harder = const [],
    this.alternatives = const [],
  });

  /// Parses an [ExerciseVariations] from a JSON map.
  factory ExerciseVariations.fromJson(Map<String, dynamic> json) {
    return ExerciseVariations(
      easier: _asStringList(json['easier']),
      harder: _asStringList(json['harder']),
      alternatives: _asStringList(json['alternatives']),
    );
  }

  /// Easier regressions for beginners or fatigue management.
  final List<String> easier;

  /// Harder progressions for advanced lifters.
  final List<String> harder;

  /// Comparable alternative exercises targeting similar muscles.
  final List<String> alternatives;

  /// Serializes this variations group to a JSON map.
  Map<String, dynamic> toJson() {
    return {
      'easier': easier,
      'harder': harder,
      'alternatives': alternatives,
    };
  }
}

/// Complete or compact ExerciseDeck exercise record.
///
/// Both `view=full` and `view=compact` API payloads normalize cleanly into this
/// model so widgets and client code can consume either format identically.
class Exercise {
  /// Creates an [Exercise].
  const Exercise({
    required this.id,
    required this.slug,
    required this.name,
    this.nameEn,
    this.language = ExerciseLanguage.en,
    this.aliases = const [],
    required this.category,
    this.categoryLabel,
    required this.difficulty,
    this.difficultyLabel,
    this.force,
    this.forceLabel,
    this.mechanic,
    this.mechanicLabel,
    required this.equipment,
    required this.muscles,
    this.overview = '',
    this.technique,
    this.commonMistakes = const [],
    this.tips = const [],
    this.variations,
    this.safetyNotes,
    this.tags = const [],
    required this.media,
  });

  /// Parses an [Exercise] from either a full or compact API JSON object.
  factory Exercise.fromJson(Map<String, dynamic> json) {
    final techniqueMap = _asMap(json['technique']);
    final variationsMap = _asMap(json['variations']);
    final mediaMap = _asMap(json['media']);
    final rawMistakes = json['commonMistakes'];

    return Exercise(
      id: _asNonEmptyString(json['id']) ?? '',
      slug: _asNonEmptyString(json['slug']) ?? '',
      name: _asNonEmptyString(json['name']) ?? '',
      nameEn: _asNonEmptyString(json['nameEn']),
      language: ExerciseLanguage.fromCode(_asNonEmptyString(json['language'])),
      aliases: _asStringList(json['aliases']),
      category: _asNonEmptyString(json['category']) ?? '',
      categoryLabel: _asNonEmptyString(json['categoryLabel']),
      difficulty: _asNonEmptyString(json['difficulty']) ?? 'intermediate',
      difficultyLabel: _asNonEmptyString(json['difficultyLabel']),
      force: _asNonEmptyString(json['force']),
      forceLabel: _asNonEmptyString(json['forceLabel']),
      mechanic: _asNonEmptyString(json['mechanic']),
      mechanicLabel: _asNonEmptyString(json['mechanicLabel']),
      equipment: ExerciseEquipment.fromExerciseJson(json),
      muscles: ExerciseMuscles.fromExerciseJson(json),
      overview: _asNonEmptyString(json['overview']) ?? '',
      technique: techniqueMap != null
          ? ExerciseTechnique.fromJson(techniqueMap)
          : null,
      commonMistakes: rawMistakes is List
          ? rawMistakes
              .whereType<Map<String, dynamic>>()
              .map(ExerciseMistake.fromJson)
              .toList()
          : const [],
      tips: _asStringList(json['tips']),
      variations: variationsMap != null
          ? ExerciseVariations.fromJson(variationsMap)
          : null,
      safetyNotes: _asNonEmptyString(json['safetyNotes']),
      tags: _asStringList(json['tags']),
      media: mediaMap != null
          ? ExerciseMedia.fromJson(mediaMap)
          : const ExerciseMedia(),
    );
  }

  /// Unique canonical identifier (for example `chest__classic_push_up`).
  final String id;

  /// URL-friendly exercise slug (for example `classic_push_up`).
  final String slug;

  /// Localized display name of the exercise.
  final String name;

  /// Original English name, included when [language] is not [ExerciseLanguage.en].
  final String? nameEn;

  /// Language used for the localized text fields of this record.
  final ExerciseLanguage language;

  /// Alternative names and search aliases (full view only).
  final List<String> aliases;

  /// Stable category machine key (for example `strength` or `stretching`).
  final String category;

  /// Localized category label, if provided.
  final String? categoryLabel;

  /// Stable difficulty key (`beginner`, `intermediate`, or `advanced`).
  final String difficulty;

  /// Localized difficulty label, if provided.
  final String? difficultyLabel;

  /// Movement force direction (`push`, `pull`, or `static`).
  final String? force;

  /// Localized force label, if provided.
  final String? forceLabel;

  /// Movement mechanic (`compound` or `isolation`).
  final String? mechanic;

  /// Localized mechanic label, if provided.
  final String? mechanicLabel;

  /// Primary and required equipment details.
  final ExerciseEquipment equipment;

  /// Target, secondary, and stabilizer muscle groups.
  final ExerciseMuscles muscles;

  /// Short coaching overview of the exercise.
  final String overview;

  /// Detailed technique breakdown (populated in `view=full`).
  final ExerciseTechnique? technique;

  /// Common form mistakes and corrective cues (populated in `view=full`).
  final List<ExerciseMistake> commonMistakes;

  /// Actionable coaching tips (populated in `view=full`).
  final List<String> tips;

  /// Easier, harder, and alternative exercise names (populated in `view=full`).
  final ExerciseVariations? variations;

  /// Safety guidance and contraindication notes (populated in `view=full`).
  final String? safetyNotes;

  /// Search and filtering tags (populated in `view=full`).
  final List<String> tags;

  /// Signed media assets for male and/or female variants.
  final ExerciseMedia media;

  /// Typed [ExerciseDifficulty] parsed from [difficulty], if recognized.
  ExerciseDifficulty? get difficultyEnum =>
      ExerciseDifficulty.tryParse(difficulty);

  /// Typed [ExerciseForce] parsed from [force], if recognized.
  ExerciseForce? get forceEnum => ExerciseForce.tryParse(force);

  /// Typed [ExerciseMechanic] parsed from [mechanic], if recognized.
  ExerciseMechanic? get mechanicEnum => ExerciseMechanic.tryParse(mechanic);

  /// Human-friendly category label.
  String get displayCategory => categoryLabel ?? _titleCase(category);

  /// Human-friendly difficulty label.
  String get displayDifficulty => difficultyLabel ?? _titleCase(difficulty);

  /// Serializes this exercise to a JSON map.
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'slug': slug,
      'name': name,
      if (nameEn != null) 'nameEn': nameEn,
      'language': language.code,
      if (aliases.isNotEmpty) 'aliases': aliases,
      'category': category,
      if (categoryLabel != null) 'categoryLabel': categoryLabel,
      'difficulty': difficulty,
      if (difficultyLabel != null) 'difficultyLabel': difficultyLabel,
      if (force != null) 'force': force,
      if (forceLabel != null) 'forceLabel': forceLabel,
      if (mechanic != null) 'mechanic': mechanic,
      if (mechanicLabel != null) 'mechanicLabel': mechanicLabel,
      'equipment': equipment.toJson(),
      'muscles': muscles.toJson(),
      'overview': overview,
      if (technique != null) 'technique': technique!.toJson(),
      if (commonMistakes.isNotEmpty)
        'commonMistakes': commonMistakes.map((m) => m.toJson()).toList(),
      if (tips.isNotEmpty) 'tips': tips,
      if (variations != null) 'variations': variations!.toJson(),
      if (safetyNotes != null) 'safetyNotes': safetyNotes,
      if (tags.isNotEmpty) 'tags': tags,
      'media': media.toJson(),
    };
  }
}

Map<String, dynamic>? _asMap(Object? value) =>
    value is Map<String, dynamic> ? value : null;

String? _asNonEmptyString(Object? value) {
  if (value == null) return null;
  final text = value.toString().trim();
  return text.isEmpty ? null : text;
}

int? _asInt(Object? value) {
  if (value is int) return value;
  if (value is num) return value.toInt();
  if (value is String) return int.tryParse(value);
  return null;
}

List<String> _asStringList(Object? value) {
  if (value is! List) return const [];
  return value
      .where((e) => e != null)
      .map((e) => e.toString())
      .where((s) => s.isNotEmpty)
      .toList();
}

String _titleCase(String value) {
  final normalized = value.replaceAll('_', ' ').trim();
  if (normalized.isEmpty) return '';
  return normalized
      .split(RegExp(r'\s+'))
      .map((w) => w.isEmpty ? '' : '${w[0].toUpperCase()}${w.substring(1)}')
      .join(' ');
}
