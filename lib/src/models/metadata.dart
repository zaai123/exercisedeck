import 'enums.dart';

/// Supported API language metadata returned by `GET /v1/languages`.
class SupportedLanguage {
  /// Creates a [SupportedLanguage].
  const SupportedLanguage({
    required this.code,
    required this.name,
    required this.nativeName,
  });

  /// Parses a [SupportedLanguage] from a JSON map.
  factory SupportedLanguage.fromJson(Map<String, dynamic> json) {
    return SupportedLanguage(
      code: json['code']?.toString() ?? 'en',
      name: json['name']?.toString() ?? '',
      nativeName: json['nativeName']?.toString() ?? '',
    );
  }

  /// Two-letter ISO 639-1 language code.
  final String code;

  /// English name of the language.
  final String name;

  /// Native name of the language.
  final String nativeName;

  /// Corresponding [ExerciseLanguage] enum value.
  ExerciseLanguage get language => ExerciseLanguage.fromCode(code);
}

/// Response from `GET /v1/languages`.
class LanguagesResponse {
  /// Creates a [LanguagesResponse].
  const LanguagesResponse({
    required this.count,
    required this.languages,
  });

  /// Parses a [LanguagesResponse] from a JSON map.
  factory LanguagesResponse.fromJson(Map<String, dynamic> json) {
    final rawList = json['languages'];
    final items = rawList is List
        ? rawList
            .whereType<Map<String, dynamic>>()
            .map(SupportedLanguage.fromJson)
            .toList()
        : const <SupportedLanguage>[];
    return LanguagesResponse(
      count: (json['count'] as num?)?.toInt() ?? items.length,
      languages: items,
    );
  }

  /// Total number of supported languages.
  final int count;

  /// List of supported language descriptors.
  final List<SupportedLanguage> languages;
}

/// Counted catalog facet item used for muscles, equipment, and categories.
class CatalogFacet {
  /// Creates a [CatalogFacet].
  const CatalogFacet({
    required this.id,
    required this.name,
    required this.exerciseCount,
  });

  /// Parses a [CatalogFacet] from a JSON map.
  factory CatalogFacet.fromJson(Map<String, dynamic> json) {
    return CatalogFacet(
      id: json['id']?.toString() ?? '',
      name: json['name']?.toString() ?? '',
      exerciseCount: (json['exerciseCount'] as num?)?.toInt() ?? 0,
    );
  }

  /// Stable machine key accepted by filter parameters.
  final String id;

  /// Localized human-readable label.
  final String name;

  /// Number of exercises in the catalog matching this facet.
  final int exerciseCount;
}

/// Response from `GET /v1/muscles`.
class MusclesResponse {
  /// Creates a [MusclesResponse].
  const MusclesResponse({
    required this.language,
    required this.count,
    required this.muscles,
  });

  /// Parses a [MusclesResponse] from a JSON map.
  factory MusclesResponse.fromJson(Map<String, dynamic> json) {
    final raw = json['muscles'];
    final items = raw is List
        ? raw
            .whereType<Map<String, dynamic>>()
            .map(CatalogFacet.fromJson)
            .toList()
        : const <CatalogFacet>[];
    return MusclesResponse(
      language: ExerciseLanguage.fromCode(json['language']?.toString()),
      count: (json['count'] as num?)?.toInt() ?? items.length,
      muscles: items,
    );
  }

  /// Language used to localize muscle names.
  final ExerciseLanguage language;

  /// Total number of primary muscle groups.
  final int count;

  /// Muscle groups with their exercise counts.
  final List<CatalogFacet> muscles;
}

/// Response from `GET /v1/equipment`.
class EquipmentResponse {
  /// Creates an [EquipmentResponse].
  const EquipmentResponse({
    required this.language,
    required this.count,
    required this.equipment,
  });

  /// Parses an [EquipmentResponse] from a JSON map.
  factory EquipmentResponse.fromJson(Map<String, dynamic> json) {
    final raw = json['equipment'];
    final items = raw is List
        ? raw
            .whereType<Map<String, dynamic>>()
            .map(CatalogFacet.fromJson)
            .toList()
        : const <CatalogFacet>[];
    return EquipmentResponse(
      language: ExerciseLanguage.fromCode(json['language']?.toString()),
      count: (json['count'] as num?)?.toInt() ?? items.length,
      equipment: items,
    );
  }

  /// Language used to localize equipment names.
  final ExerciseLanguage language;

  /// Total number of equipment types.
  final int count;

  /// Equipment types with their exercise counts.
  final List<CatalogFacet> equipment;
}

/// Response from `GET /v1/categories`.
class CategoriesResponse {
  /// Creates a [CategoriesResponse].
  const CategoriesResponse({
    required this.language,
    required this.count,
    required this.categories,
  });

  /// Parses a [CategoriesResponse] from a JSON map.
  factory CategoriesResponse.fromJson(Map<String, dynamic> json) {
    final raw = json['categories'];
    final items = raw is List
        ? raw
            .whereType<Map<String, dynamic>>()
            .map(CatalogFacet.fromJson)
            .toList()
        : const <CatalogFacet>[];
    return CategoriesResponse(
      language: ExerciseLanguage.fromCode(json['language']?.toString()),
      count: (json['count'] as num?)?.toInt() ?? items.length,
      categories: items,
    );
  }

  /// Language used to localize category names.
  final ExerciseLanguage language;

  /// Total number of exercise categories.
  final int count;

  /// Exercise categories with their counts.
  final List<CatalogFacet> categories;
}

/// Summary breakdown of the ExerciseDeck catalog.
class CatalogSummary {
  /// Creates a [CatalogSummary].
  const CatalogSummary({
    required this.totalExercises,
    required this.totalVariants,
    this.muscleGroups = const {},
    this.equipment = const {},
    this.categories = const {},
    this.raw = const {},
  });

  /// Parses a [CatalogSummary] from a JSON map.
  factory CatalogSummary.fromJson(Map<String, dynamic> json) {
    return CatalogSummary(
      totalExercises: (json['totalExercises'] as num?)?.toInt() ?? 0,
      totalVariants: (json['totalVariants'] as num?)?.toInt() ?? 0,
      muscleGroups: _asCountMap(json['muscleGroups']),
      equipment: _asCountMap(json['equipment']),
      categories: _asCountMap(json['categories']),
      raw: Map<String, dynamic>.unmodifiable(json),
    );
  }

  /// Total distinct exercises available in the catalog.
  final int totalExercises;

  /// Total rendered character animation variants across male and female models.
  final int totalVariants;

  /// Exercise counts keyed by primary muscle group ID.
  final Map<String, int> muscleGroups;

  /// Exercise counts keyed by primary equipment ID.
  final Map<String, int> equipment;

  /// Exercise counts keyed by category ID.
  final Map<String, int> categories;

  /// Unmodified summary map containing any additional server metrics.
  final Map<String, dynamic> raw;
}

/// Active subscription tier capabilities returned by `GET /v1/stats`.
class TierSummary {
  /// Creates a [TierSummary].
  const TierSummary({
    required this.id,
    required this.mediaQuality,
    required this.watermarked,
    required this.offlineCacheAllowed,
  });

  /// Parses a [TierSummary] from a JSON map.
  factory TierSummary.fromJson(Map<String, dynamic> json) {
    return TierSummary(
      id: json['id']?.toString() ?? 'free',
      mediaQuality: json['mediaQuality']?.toString() ?? '360p',
      watermarked: json['watermarked'] == true,
      offlineCacheAllowed: json['offlineCacheAllowed'] == true,
    );
  }

  /// Tier identifier (for example `free`, `starter`, `pro`, or `business`).
  final String id;

  /// Media delivery quality (`360p` or `720p`).
  final String mediaQuality;

  /// Whether delivered media assets contain a watermark.
  final bool watermarked;

  /// Whether offline media caching is permitted on this tier.
  final bool offlineCacheAllowed;
}

/// Response from `GET /v1/stats`.
class CatalogStatsResponse {
  /// Creates a [CatalogStatsResponse].
  const CatalogStatsResponse({
    required this.schemaVersion,
    this.generatedAt,
    this.languages = const [],
    required this.summary,
    required this.tier,
  });

  /// Parses a [CatalogStatsResponse] from a JSON map.
  factory CatalogStatsResponse.fromJson(Map<String, dynamic> json) {
    final summaryMap = json['summary'] is Map<String, dynamic>
        ? json['summary'] as Map<String, dynamic>
        : const <String, dynamic>{};
    final tierMap = json['tier'] is Map<String, dynamic>
        ? json['tier'] as Map<String, dynamic>
        : const <String, dynamic>{};
    final rawLangs = json['languages'];
    return CatalogStatsResponse(
      schemaVersion: json['schemaVersion']?.toString() ?? '1.0.0',
      generatedAt: json['generatedAt'] != null
          ? DateTime.tryParse(json['generatedAt'].toString())
          : null,
      languages: rawLangs is List
          ? rawLangs
              .map((e) => ExerciseLanguage.fromCode(e.toString()))
              .toList()
          : const [],
      summary: CatalogSummary.fromJson(summaryMap),
      tier: TierSummary.fromJson(tierMap),
    );
  }

  /// Catalog schema version string.
  final String schemaVersion;

  /// Timestamp when the catalog snapshot was built, if present.
  final DateTime? generatedAt;

  /// Supported languages returned by the server.
  final List<ExerciseLanguage> languages;

  /// Catalog counts and facet totals.
  final CatalogSummary summary;

  /// Active API key tier summary.
  final TierSummary tier;
}

/// API key identity returned by `GET /v1/account/usage`.
class AccountKeyInfo {
  /// Creates an [AccountKeyInfo].
  const AccountKeyInfo({
    required this.id,
    required this.name,
    required this.prefix,
    required this.tier,
    required this.tierLabel,
  });

  /// Parses an [AccountKeyInfo] from a JSON map.
  factory AccountKeyInfo.fromJson(Map<String, dynamic> json) {
    return AccountKeyInfo(
      id: json['id']?.toString() ?? '',
      name: json['name']?.toString() ?? '',
      prefix: json['prefix']?.toString() ?? '',
      tier: json['tier']?.toString() ?? 'free',
      tierLabel: json['tierLabel']?.toString() ?? '',
    );
  }

  /// Unique API key record identifier.
  final String id;

  /// Developer-assigned label for this API key.
  final String name;

  /// Visible key prefix used for identification.
  final String prefix;

  /// Active tier ID (`free`, `starter`, `pro`, `business`, or `internal`).
  final String tier;

  /// Human-readable tier name (for example `Free Prototype` or `Pro`).
  final String tierLabel;
}

/// Quota and feature limits for the authenticated API key.
class AccountLimits {
  /// Creates an [AccountLimits] object.
  const AccountLimits({
    this.monthlyQuota,
    required this.rateLimitPerMinute,
    required this.maxLimitPerRequest,
    required this.maxBatchSize,
    required this.maxRandomCount,
    required this.maxPlanDays,
    required this.plansPreviewOnly,
    required this.mediaQuality,
    required this.watermarked,
    required this.offlineCacheAllowed,
    this.distinctExerciseCapPerMonth,
  });

  /// Parses an [AccountLimits] from a JSON map.
  factory AccountLimits.fromJson(Map<String, dynamic> json) {
    return AccountLimits(
      monthlyQuota: (json['monthlyQuota'] as num?)?.toInt(),
      rateLimitPerMinute: (json['rateLimitPerMinute'] as num?)?.toInt() ?? 20,
      maxLimitPerRequest: (json['maxLimitPerRequest'] as num?)?.toInt() ?? 10,
      maxBatchSize: (json['maxBatchSize'] as num?)?.toInt() ?? 5,
      maxRandomCount: (json['maxRandomCount'] as num?)?.toInt() ?? 5,
      maxPlanDays: (json['maxPlanDays'] as num?)?.toInt() ?? 1,
      plansPreviewOnly: json['plansPreviewOnly'] == true,
      mediaQuality: json['mediaQuality']?.toString() ?? '360p',
      watermarked: json['watermarked'] == true,
      offlineCacheAllowed: json['offlineCacheAllowed'] == true,
      distinctExerciseCapPerMonth:
          (json['distinctExerciseCapPerMonth'] as num?)?.toInt(),
    );
  }

  /// Monthly API request quota, or `null` when unlimited.
  final int? monthlyQuota;

  /// Maximum allowed requests per minute.
  final int rateLimitPerMinute;

  /// Maximum `limit` value accepted by `GET /v1/exercises`.
  final int maxLimitPerRequest;

  /// Maximum IDs accepted by `POST /v1/exercises/batch`.
  final int maxBatchSize;

  /// Maximum `count` accepted by `GET /v1/exercises/random`.
  final int maxRandomCount;

  /// Maximum workout plan days hydrated with full media per request.
  final int maxPlanDays;

  /// Whether workout plans are limited to preview mode on this tier.
  final bool plansPreviewOnly;

  /// Served media resolution tier (`360p` or `720p`).
  final String mediaQuality;

  /// Whether media assets include a watermark.
  final bool watermarked;

  /// Whether offline caching of media assets is permitted.
  final bool offlineCacheAllowed;

  /// Maximum distinct exercises inspectable per month, or `null` if unlimited.
  final int? distinctExerciseCapPerMonth;
}

/// Current-month API consumption statistics for the authenticated key.
class AccountUsageStats {
  /// Creates an [AccountUsageStats] snapshot.
  const AccountUsageStats({
    required this.month,
    required this.requests,
    required this.mediaHits,
    required this.distinctExercisesAccessed,
    this.resetAt,
  });

  /// Parses an [AccountUsageStats] from a JSON map.
  factory AccountUsageStats.fromJson(Map<String, dynamic> json) {
    return AccountUsageStats(
      month: json['month']?.toString() ?? '',
      requests: (json['requests'] as num?)?.toInt() ?? 0,
      mediaHits: (json['mediaHits'] as num?)?.toInt() ?? 0,
      distinctExercisesAccessed:
          (json['distinctExercisesAccessed'] as num?)?.toInt() ?? 0,
      resetAt: json['resetAt'] != null
          ? DateTime.tryParse(json['resetAt'].toString())
          : null,
    );
  }

  /// Current UTC billing month in `YYYY-MM` format.
  final String month;

  /// Total API requests counted this month.
  final int requests;

  /// Total signed media asset hits this month.
  final int mediaHits;

  /// Number of distinct exercise IDs accessed this month.
  final int distinctExercisesAccessed;

  /// UTC timestamp when the monthly usage counter resets.
  final DateTime? resetAt;
}

/// Response from `GET /v1/account/usage`.
class AccountUsageResponse {
  /// Creates an [AccountUsageResponse].
  const AccountUsageResponse({
    required this.key,
    required this.limits,
    required this.usage,
  });

  /// Parses an [AccountUsageResponse] from a JSON map.
  factory AccountUsageResponse.fromJson(Map<String, dynamic> json) {
    return AccountUsageResponse(
      key: AccountKeyInfo.fromJson(
        json['key'] is Map<String, dynamic>
            ? json['key'] as Map<String, dynamic>
            : const {},
      ),
      limits: AccountLimits.fromJson(
        json['limits'] is Map<String, dynamic>
            ? json['limits'] as Map<String, dynamic>
            : const {},
      ),
      usage: AccountUsageStats.fromJson(
        json['usage'] is Map<String, dynamic>
            ? json['usage'] as Map<String, dynamic>
            : const {},
      ),
    );
  }

  /// Authenticated API key metadata and tier.
  final AccountKeyInfo key;

  /// Subscription tier rate, pagination, and media limits.
  final AccountLimits limits;

  /// Current month usage metrics.
  final AccountUsageStats usage;
}

/// Rate-limit headers parsed from the most recent ExerciseDeck API response.
class RateLimitInfo {
  /// Creates a [RateLimitInfo] snapshot.
  const RateLimitInfo({
    this.tier,
    this.limit,
    this.remaining,
    this.resetSeconds,
    this.maxLimitPerRequest,
  });

  /// Active subscription tier reported in `X-Tier`.
  final String? tier;

  /// Per-minute request limit from `X-RateLimit-Limit`.
  final int? limit;

  /// Remaining requests in the current minute from `X-RateLimit-Remaining`.
  final int? remaining;

  /// Seconds until the rate-limit window resets from `X-RateLimit-Reset`.
  final int? resetSeconds;

  /// Maximum page or random limit reported in `X-Max-Limit-Per-Request`.
  final int? maxLimitPerRequest;
}

/// Monthly quota headers parsed from the most recent ExerciseDeck API response.
class QuotaInfo {
  /// Creates a [QuotaInfo] snapshot.
  const QuotaInfo({
    this.limit,
    this.isUnlimited = false,
    this.used,
    this.remaining,
    this.resetAt,
  });

  /// Monthly request limit from `X-Quota-Limit`, or `null` when unlimited.
  final int? limit;

  /// Whether the authenticated tier has an unlimited monthly quota.
  final bool isUnlimited;

  /// Requests consumed this month from `X-Quota-Used`.
  final int? used;

  /// Requests remaining this month from `X-Quota-Remaining`.
  final int? remaining;

  /// Timestamp when monthly quota resets from `X-Quota-Reset`.
  final DateTime? resetAt;
}

Map<String, int> _asCountMap(Object? value) {
  if (value is! Map) return const {};
  final result = <String, int>{};
  value.forEach((key, val) {
    final parsed = val is num ? val.toInt() : int.tryParse(val.toString());
    if (parsed != null) {
      result[key.toString()] = parsed;
    }
  });
  return result;
}
