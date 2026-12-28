/// Base exception thrown when an ExerciseDeck API request fails.
class ExerciseDeckException implements Exception {
  /// Creates an [ExerciseDeckException] with the given error metadata.
  const ExerciseDeckException({
    required this.message,
    this.statusCode,
    this.code,
    this.details,
    this.upgradeUrl,
    this.docsUrl,
  });

  /// Human-readable description of the error.
  final String message;

  /// HTTP status code returned by the API, if available.
  final int? statusCode;

  /// Machine-readable ExerciseDeck error code (for example `INVALID_API_KEY`).
  final String? code;

  /// Raw error payload returned by the API, if present.
  final Map<String, dynamic>? details;

  /// URL where the developer can upgrade their ExerciseDeck plan, if provided.
  final String? upgradeUrl;

  /// Documentation URL related to this error, if provided.
  final String? docsUrl;

  @override
  String toString() {
    final codePart = code != null ? ' [$code]' : '';
    final statusPart = statusCode != null ? ' (HTTP $statusCode)' : '';
    return '$runtimeType$codePart$statusPart: $message';
  }
}

/// Exception thrown when API authentication fails (HTTP 401).
///
/// Common error codes include `MISSING_API_KEY` and `INVALID_API_KEY`.
class ExerciseDeckAuthException extends ExerciseDeckException {
  /// Creates an [ExerciseDeckAuthException].
  const ExerciseDeckAuthException({
    required super.message,
    super.statusCode = 401,
    super.code,
    super.details,
    super.docsUrl,
  });
}

/// Exception thrown when the per-minute API rate limit is exceeded (HTTP 429).
///
/// Inspect [retryAfterSeconds] before retrying the request.
class ExerciseDeckRateLimitException extends ExerciseDeckException {
  /// Creates an [ExerciseDeckRateLimitException].
  const ExerciseDeckRateLimitException({
    required super.message,
    super.statusCode = 429,
    super.code = 'RATE_LIMIT_EXCEEDED',
    super.details,
    super.upgradeUrl,
    this.retryAfterSeconds,
    this.limitPerMinute,
    this.remaining,
    this.resetSeconds,
  });

  /// Number of seconds the caller should wait before retrying, if provided.
  final int? retryAfterSeconds;

  /// Maximum allowed requests per minute for the current API tier.
  final int? limitPerMinute;

  /// Remaining requests in the current minute window.
  final int? remaining;

  /// Seconds until the current minute window resets.
  final int? resetSeconds;
}

/// Exception thrown when the monthly API request quota is exhausted (HTTP 429).
///
/// Upgrade your plan at `https://exercisedeck.com` to increase monthly quotas.
class ExerciseDeckQuotaExceededException extends ExerciseDeckException {
  /// Creates an [ExerciseDeckQuotaExceededException].
  const ExerciseDeckQuotaExceededException({
    required super.message,
    super.statusCode = 429,
    super.code = 'MONTHLY_QUOTA_EXCEEDED',
    super.details,
    super.upgradeUrl = 'https://exercisedeck.com/#pricing',
    this.monthlyLimit,
    this.used,
    this.remaining = 0,
    this.resetAt,
  });

  /// Monthly request limit for the current API tier.
  final int? monthlyLimit;

  /// Number of requests consumed during the current billing month.
  final int? used;

  /// Number of requests remaining in the current billing month.
  final int? remaining;

  /// Timestamp when the monthly quota resets, if provided by the server.
  final DateTime? resetAt;
}

/// Exception thrown when a request hits a subscription tier restriction.
///
/// This covers both HTTP 403 distinct-exercise monthly caps
/// (`FREE_TIER_DISTINCT_EXERCISE_CAP`) and tier-bounded pagination or batch
/// size rejections (`LIMIT_EXCEEDED`, `BATCH_LIMIT_EXCEEDED`,
/// `RANDOM_LIMIT_EXCEEDED`).
class ExerciseDeckTierLimitException extends ExerciseDeckException {
  /// Creates an [ExerciseDeckTierLimitException].
  const ExerciseDeckTierLimitException({
    required super.message,
    super.statusCode = 403,
    super.code,
    super.details,
    super.upgradeUrl = 'https://exercisedeck.com/#pricing',
    this.tier,
    this.maxAllowed,
  });

  /// Current API key tier identifier (for example `free` or `starter`).
  final String? tier;

  /// Maximum value allowed by the current tier (such as `maxLimit` or
  /// `maxCount`), if reported by the server.
  final int? maxAllowed;

  /// Whether this error was caused by the free-tier distinct exercise cap.
  bool get isDistinctExerciseCap => code == 'FREE_TIER_DISTINCT_EXERCISE_CAP';
}

/// Exception thrown when a requested resource cannot be found (HTTP 404).
///
/// Common error codes include `EXERCISE_NOT_FOUND` and `PLAN_NOT_FOUND`.
class ExerciseDeckNotFoundException extends ExerciseDeckException {
  /// Creates an [ExerciseDeckNotFoundException].
  const ExerciseDeckNotFoundException({
    required super.message,
    super.statusCode = 404,
    super.code,
    super.details,
  });
}

/// Exception thrown when request parameters fail server validation (HTTP 400).
class ExerciseDeckValidationException extends ExerciseDeckException {
  /// Creates an [ExerciseDeckValidationException].
  const ExerciseDeckValidationException({
    required super.message,
    super.statusCode = 400,
    super.code,
    super.details,
  });
}

/// Exception thrown when a network, timeout, or response parsing error occurs.
class ExerciseDeckNetworkException extends ExerciseDeckException {
  /// Creates an [ExerciseDeckNetworkException].
  const ExerciseDeckNetworkException({
    required super.message,
    this.cause,
    super.statusCode,
    super.code = 'NETWORK_ERROR',
  });

  /// Underlying error thrown by the HTTP client or JSON decoder.
  final Object? cause;
}
