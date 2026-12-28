import 'enums.dart';
import 'exercise.dart';

/// Pagination metadata returned by `GET /v1/exercises`.
class PaginationInfo {
  /// Creates a [PaginationInfo].
  const PaginationInfo({
    required this.total,
    required this.count,
    required this.limit,
    required this.maxLimit,
    required this.offset,
    required this.hasMore,
    this.nextOffset,
  });

  /// Parses a [PaginationInfo] from a JSON map.
  factory PaginationInfo.fromJson(Map<String, dynamic> json) {
    return PaginationInfo(
      total: (json['total'] as num?)?.toInt() ?? 0,
      count: (json['count'] as num?)?.toInt() ?? 0,
      limit: (json['limit'] as num?)?.toInt() ?? 0,
      maxLimit: (json['maxLimit'] as num?)?.toInt() ?? 10,
      offset: (json['offset'] as num?)?.toInt() ?? 0,
      hasMore: json['hasMore'] == true,
      nextOffset: (json['nextOffset'] as num?)?.toInt(),
    );
  }

  /// Total exercises matching the applied filters.
  final int total;

  /// Number of exercises returned in this page.
  final int count;

  /// Page size used for this request.
  final int limit;

  /// Maximum page size allowed for the caller's API tier.
  final int maxLimit;

  /// Zero-based starting offset of this page.
  final int offset;

  /// Whether additional pages exist after this response.
  final bool hasMore;

  /// Offset to pass for the next page, or `null` when [hasMore] is `false`.
  final int? nextOffset;
}

/// Echo of the active query filters returned by `GET /v1/exercises`.
class ExerciseFilterEcho {
  /// Creates an [ExerciseFilterEcho].
  const ExerciseFilterEcho({
    this.q,
    this.muscle,
    this.equipment,
    this.difficulty,
    this.category,
    this.force,
    this.mechanic,
    this.gender = ExerciseGender.both,
    this.view = ExerciseView.full,
    this.language = ExerciseLanguage.en,
  });

  /// Parses an [ExerciseFilterEcho] from a JSON map.
  factory ExerciseFilterEcho.fromJson(Map<String, dynamic> json) {
    return ExerciseFilterEcho(
      q: json['q']?.toString(),
      muscle: json['muscle']?.toString(),
      equipment: json['equipment']?.toString(),
      difficulty: json['difficulty']?.toString(),
      category: json['category']?.toString(),
      force: json['force']?.toString(),
      mechanic: json['mechanic']?.toString(),
      gender: ExerciseGender.fromValue(json['gender']?.toString()),
      view: json['view']?.toString() == 'compact'
          ? ExerciseView.compact
          : ExerciseView.full,
      language: ExerciseLanguage.fromCode(json['lang']?.toString()),
    );
  }

  /// Full-text search string, if provided.
  final String? q;

  /// Primary muscle filter, if provided.
  final String? muscle;

  /// Primary equipment filter, if provided.
  final String? equipment;

  /// Difficulty filter, if provided.
  final String? difficulty;

  /// Category filter, if provided.
  final String? category;

  /// Force filter, if provided.
  final String? force;

  /// Mechanic filter, if provided.
  final String? mechanic;

  /// Gender variant requested.
  final ExerciseGender gender;

  /// Response view requested (`full` or `compact`).
  final ExerciseView view;

  /// Language code applied to the response.
  final ExerciseLanguage language;
}

/// Paginated response returned by `GET /v1/exercises`.
class ExerciseListResponse {
  /// Creates an [ExerciseListResponse].
  const ExerciseListResponse({
    required this.language,
    required this.pagination,
    required this.filters,
    required this.exercises,
  });

  /// Parses an [ExerciseListResponse] from a JSON map.
  factory ExerciseListResponse.fromJson(Map<String, dynamic> json) {
    final rawExercises = json['exercises'];
    final exercises = rawExercises is List
        ? rawExercises
            .whereType<Map<String, dynamic>>()
            .map(Exercise.fromJson)
            .toList()
        : const <Exercise>[];
    return ExerciseListResponse(
      language: ExerciseLanguage.fromCode(json['language']?.toString()),
      pagination: PaginationInfo.fromJson(
        json['pagination'] is Map<String, dynamic>
            ? json['pagination'] as Map<String, dynamic>
            : const {},
      ),
      filters: ExerciseFilterEcho.fromJson(
        json['filters'] is Map<String, dynamic>
            ? json['filters'] as Map<String, dynamic>
            : const {},
      ),
      exercises: exercises,
    );
  }

  /// Language applied to localized exercise fields.
  final ExerciseLanguage language;

  /// Pagination metadata for the current slice.
  final PaginationInfo pagination;

  /// Echo of filters applied by the server.
  final ExerciseFilterEcho filters;

  /// Exercises returned in this page.
  final List<Exercise> exercises;
}

/// Response returned by `POST /v1/exercises/batch`.
class ExerciseBatchResponse {
  /// Creates an [ExerciseBatchResponse].
  const ExerciseBatchResponse({
    required this.language,
    required this.count,
    required this.notFound,
    required this.exercises,
  });

  /// Parses an [ExerciseBatchResponse] from a JSON map.
  factory ExerciseBatchResponse.fromJson(Map<String, dynamic> json) {
    final rawExercises = json['exercises'];
    final exercises = rawExercises is List
        ? rawExercises
            .whereType<Map<String, dynamic>>()
            .map(Exercise.fromJson)
            .toList()
        : const <Exercise>[];
    final rawNotFound = json['notFound'];
    final notFound = rawNotFound is List
        ? rawNotFound.map((e) => e.toString()).toList()
        : const <String>[];
    return ExerciseBatchResponse(
      language: ExerciseLanguage.fromCode(json['language']?.toString()),
      count: (json['count'] as num?)?.toInt() ?? exercises.length,
      notFound: notFound,
      exercises: exercises,
    );
  }

  /// Language applied to localized exercise fields.
  final ExerciseLanguage language;

  /// Number of matched exercises returned.
  final int count;

  /// Requested IDs or slugs that did not match any exercise.
  final List<String> notFound;

  /// Matched exercises in request order.
  final List<Exercise> exercises;
}

/// Response returned by `GET /v1/exercises/random`.
class RandomExercisesResponse {
  /// Creates a [RandomExercisesResponse].
  const RandomExercisesResponse({
    required this.language,
    required this.count,
    required this.poolSize,
    required this.exercises,
  });

  /// Parses a [RandomExercisesResponse] from a JSON map.
  factory RandomExercisesResponse.fromJson(Map<String, dynamic> json) {
    final rawExercises = json['exercises'];
    final exercises = rawExercises is List
        ? rawExercises
            .whereType<Map<String, dynamic>>()
            .map(Exercise.fromJson)
            .toList()
        : const <Exercise>[];
    return RandomExercisesResponse(
      language: ExerciseLanguage.fromCode(json['language']?.toString()),
      count: (json['count'] as num?)?.toInt() ?? exercises.length,
      poolSize: (json['poolSize'] as num?)?.toInt() ?? exercises.length,
      exercises: exercises,
    );
  }

  /// Language applied to localized exercise fields.
  final ExerciseLanguage language;

  /// Number of randomly sampled exercises returned.
  final int count;

  /// Total matching exercises from which the random sample was drawn.
  final int poolSize;

  /// Randomly sampled exercises.
  final List<Exercise> exercises;
}

/// Health status response returned by `GET /health`.
class HealthStatus {
  /// Creates a [HealthStatus].
  const HealthStatus({
    required this.ok,
    required this.service,
    required this.version,
    required this.exercises,
    required this.variants,
    required this.uptimeSec,
    this.timestamp,
  });

  /// Parses a [HealthStatus] from a JSON map.
  factory HealthStatus.fromJson(Map<String, dynamic> json) {
    return HealthStatus(
      ok: json['ok'] == true,
      service: json['service']?.toString() ?? 'exercisedeck-api',
      version: json['version']?.toString() ?? '',
      exercises: (json['exercises'] as num?)?.toInt() ?? 0,
      variants: (json['variants'] as num?)?.toInt() ?? 0,
      uptimeSec: (json['uptimeSec'] as num?)?.toInt() ?? 0,
      timestamp: json['timestamp'] != null
          ? DateTime.tryParse(json['timestamp'].toString())
          : null,
    );
  }

  /// Whether the API service reports a healthy status.
  final bool ok;

  /// Service identifier (`exercisedeck-api`).
  final String service;

  /// API semantic version string.
  final String version;

  /// Number of exercises loaded in the catalog.
  final int exercises;

  /// Total character variants loaded in the catalog.
  final int variants;

  /// Server process uptime in seconds.
  final int uptimeSec;

  /// Server UTC timestamp when the health check was generated.
  final DateTime? timestamp;
}
