import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

import 'exceptions.dart';
import 'models/enums.dart';
import 'models/exercise.dart';
import 'models/metadata.dart';
import 'models/responses.dart';
import 'models/workout_plan.dart';

/// Typed HTTP client for the ExerciseDeck REST API.
///
/// Supports exercise search and filtering, single/batch/random exercise
/// lookups, 6-language localization (`en`, `es`, `fr`, `de`, `pt`, `it`),
/// catalog metadata, account quota inspection, curated workout plans, and
/// personalized workout plan recommendations via `POST /v1/plans/recommend`.
///
/// ```dart
/// final client = ExerciseDeckClient(apiKey: 'ed_live_your_api_key');
/// final result = await client.listExercises(
///   muscles: ['chest'],
///   difficulty: ExerciseDifficulty.beginner,
///   language: ExerciseLanguage.es,
/// );
/// ```
///
/// Remember to call [close] when the client is no longer needed if you did not
/// supply your own [http.Client].
class ExerciseDeckClient {
  /// Creates an [ExerciseDeckClient].
  ///
  /// The [apiKey] is sent via the `X-API-Key` header by default, or via
  /// `Authorization: Bearer <apiKey>` when [useBearerAuth] is `true`.
  /// Pass a custom [httpClient] to mock network responses in unit tests or
  /// share a pooled connection client.
  ExerciseDeckClient({
    required this.apiKey,
    String baseUrl = defaultBaseUrl,
    this.defaultLanguage = ExerciseLanguage.en,
    this.defaultGender = ExerciseGender.both,
    this.useBearerAuth = false,
    this.timeout = const Duration(seconds: 30),
    http.Client? httpClient,
    Map<String, String>? defaultHeaders,
  })  : baseUrl = _stripTrailingSlash(baseUrl),
        _ownsHttpClient = httpClient == null,
        _httpClient = httpClient ?? http.Client(),
        _defaultHeaders = Map<String, String>.unmodifiable(
          defaultHeaders ?? const <String, String>{},
        );

  /// Production base URL for the ExerciseDeck API.
  static const String defaultBaseUrl = 'https://api.exercisedeck.com';

  /// ExerciseDeck API key used to authenticate `/v1/*` requests.
  final String apiKey;

  /// Base URL of the ExerciseDeck API server without a trailing slash.
  final String baseUrl;

  /// Default localization language applied when a method call omits `language`.
  final ExerciseLanguage defaultLanguage;

  /// Default character gender variant applied when a method call omits
  /// `gender`.
  final ExerciseGender defaultGender;

  /// Whether to authenticate using `Authorization: Bearer` instead of
  /// `X-API-Key`.
  final bool useBearerAuth;

  /// Maximum duration to wait for an HTTP response before throwing an
  /// [ExerciseDeckNetworkException].
  final Duration timeout;

  final bool _ownsHttpClient;
  final http.Client _httpClient;
  final Map<String, String> _defaultHeaders;

  RateLimitInfo? _lastRateLimit;
  QuotaInfo? _lastQuota;

  /// Rate-limit metadata parsed from the most recent API response headers.
  RateLimitInfo? get lastRateLimit => _lastRateLimit;

  /// Monthly quota metadata parsed from the most recent API response headers.
  QuotaInfo? get lastQuota => _lastQuota;

  /// Checks service health via `GET /health`.
  ///
  /// This endpoint does not require an API key.
  Future<HealthStatus> getHealth() async {
    final json = await _get('/health', authenticated: false);
    return HealthStatus.fromJson(json);
  }

  /// Searches and filters exercises via `GET /v1/exercises`.
  ///
  /// Supply [muscles], [equipment], or [categories] as lists to filter across
  /// multiple values (joined as comma-separated query parameters).
  /// Throws an [ExerciseDeckTierLimitException] if [limit] exceeds your plan's
  /// maximum page size or if the free-tier distinct exercise monthly cap is
  /// reached.
  Future<ExerciseListResponse> listExercises({
    String? q,
    List<String>? muscles,
    String? secondaryMuscle,
    List<String>? equipment,
    ExerciseDifficulty? difficulty,
    List<String>? categories,
    ExerciseForce? force,
    ExerciseMechanic? mechanic,
    List<String>? tags,
    ExerciseLanguage? language,
    ExerciseGender? gender,
    ExerciseView view = ExerciseView.full,
    ExerciseSort? sort,
    int? limit,
    int? offset,
  }) async {
    final query = <String, String>{
      'lang': (language ?? defaultLanguage).code,
      'gender': (gender ?? defaultGender).value,
      'view': view.value,
      if (q != null && q.trim().isNotEmpty) 'q': q.trim(),
      if (muscles != null && muscles.isNotEmpty) 'muscle': muscles.join(','),
      if (secondaryMuscle != null && secondaryMuscle.trim().isNotEmpty)
        'secondaryMuscle': secondaryMuscle.trim(),
      if (equipment != null && equipment.isNotEmpty)
        'equipment': equipment.join(','),
      if (difficulty != null) 'difficulty': difficulty.value,
      if (categories != null && categories.isNotEmpty)
        'category': categories.join(','),
      if (force != null) 'force': force.value,
      if (mechanic != null) 'mechanic': mechanic.value,
      if (tags != null && tags.isNotEmpty) 'tag': tags.join(','),
      if (sort != null) 'sort': sort.value,
      if (limit != null) 'limit': '$limit',
      if (offset != null) 'offset': '$offset',
    };

    final json = await _get('/v1/exercises', queryParameters: query);
    return ExerciseListResponse.fromJson(json);
  }

  /// Fetches a single exercise by canonical ID or slug via
  /// `GET /v1/exercises/{idOrSlug}`.
  ///
  /// Throws an [ExerciseDeckNotFoundException] if no exercise matches
  /// [idOrSlug].
  Future<Exercise> getExercise(
    String idOrSlug, {
    ExerciseLanguage? language,
    ExerciseGender? gender,
    ExerciseView view = ExerciseView.full,
  }) async {
    final encoded = Uri.encodeComponent(idOrSlug.trim());
    final json = await _get(
      '/v1/exercises/$encoded',
      queryParameters: {
        'lang': (language ?? defaultLanguage).code,
        'gender': (gender ?? defaultGender).value,
        'view': view.value,
      },
    );
    return Exercise.fromJson(json);
  }

  /// Fetches multiple exercises by ID or slug in a single request via
  /// `POST /v1/exercises/batch`.
  ///
  /// Throws an [ExerciseDeckValidationException] if [ids] is empty, or an
  /// [ExerciseDeckTierLimitException] if `ids.length` exceeds your tier's
  /// maximum batch size.
  Future<ExerciseBatchResponse> getExercisesBatch(
    List<String> ids, {
    ExerciseLanguage? language,
    ExerciseGender? gender,
    ExerciseView view = ExerciseView.full,
  }) async {
    final json = await _post(
      '/v1/exercises/batch',
      body: {
        'ids': ids,
        'lang': (language ?? defaultLanguage).code,
        'gender': (gender ?? defaultGender).value,
        'view': view.value,
      },
    );
    return ExerciseBatchResponse.fromJson(json);
  }

  /// Samples random exercises matching optional filters via
  /// `GET /v1/exercises/random`.
  ///
  /// Throws an [ExerciseDeckTierLimitException] if [count] exceeds your tier's
  /// random count limit.
  Future<RandomExercisesResponse> getRandomExercises({
    int? count,
    List<String>? muscles,
    List<String>? equipment,
    ExerciseDifficulty? difficulty,
    List<String>? categories,
    ExerciseForce? force,
    ExerciseMechanic? mechanic,
    ExerciseLanguage? language,
    ExerciseGender? gender,
    ExerciseView view = ExerciseView.full,
  }) async {
    final query = <String, String>{
      'lang': (language ?? defaultLanguage).code,
      'gender': (gender ?? defaultGender).value,
      'view': view.value,
      if (count != null) 'count': '$count',
      if (muscles != null && muscles.isNotEmpty) 'muscle': muscles.join(','),
      if (equipment != null && equipment.isNotEmpty)
        'equipment': equipment.join(','),
      if (difficulty != null) 'difficulty': difficulty.value,
      if (categories != null && categories.isNotEmpty)
        'category': categories.join(','),
      if (force != null) 'force': force.value,
      if (mechanic != null) 'mechanic': mechanic.value,
    };

    final json = await _get('/v1/exercises/random', queryParameters: query);
    return RandomExercisesResponse.fromJson(json);
  }

  /// Lists all 6 supported localization languages via `GET /v1/languages`.
  Future<LanguagesResponse> getLanguages() async {
    final json = await _get('/v1/languages');
    return LanguagesResponse.fromJson(json);
  }

  /// Lists all 17 primary muscle groups with counts via `GET /v1/muscles`.
  Future<MusclesResponse> getMuscles({ExerciseLanguage? language}) async {
    final json = await _get(
      '/v1/muscles',
      queryParameters: {'lang': (language ?? defaultLanguage).code},
    );
    return MusclesResponse.fromJson(json);
  }

  /// Lists all equipment types with counts via `GET /v1/equipment`.
  Future<EquipmentResponse> getEquipment({ExerciseLanguage? language}) async {
    final json = await _get(
      '/v1/equipment',
      queryParameters: {'lang': (language ?? defaultLanguage).code},
    );
    return EquipmentResponse.fromJson(json);
  }

  /// Lists all exercise categories with counts via `GET /v1/categories`.
  Future<CategoriesResponse> getCategories({ExerciseLanguage? language}) async {
    final json = await _get(
      '/v1/categories',
      queryParameters: {'lang': (language ?? defaultLanguage).code},
    );
    return CategoriesResponse.fromJson(json);
  }

  /// Retrieves catalog summary counts and active tier capabilities via
  /// `GET /v1/stats`.
  Future<CatalogStatsResponse> getStats() async {
    final json = await _get('/v1/stats');
    return CatalogStatsResponse.fromJson(json);
  }

  /// Retrieves the current API key tier, quota limits, and monthly usage via
  /// `GET /v1/account/usage`.
  Future<AccountUsageResponse> getAccountUsage() async {
    final json = await _get('/v1/account/usage');
    return AccountUsageResponse.fromJson(json);
  }

  /// Retrieves supported workout plan goals, levels, equipment presets, and
  /// tier limits via `GET /v1/plans/meta`.
  Future<PlansMetaResponse> getPlansMeta({ExerciseLanguage? language}) async {
    final json = await _get(
      '/v1/plans/meta',
      queryParameters: {'lang': (language ?? defaultLanguage).code},
    );
    return PlansMetaResponse.fromJson(json);
  }

  /// Browses and filters curated pre-built workout plan blueprints via
  /// `GET /v1/plans`.
  Future<CuratedPlansResponse> listPlans({
    WorkoutGoal? goal,
    ExerciseDifficulty? level,
    int? daysPerWeek,
    EquipmentPreset? equipmentPreset,
    String? equipment,
    ExerciseLanguage? language,
  }) async {
    final eqParam = equipment ?? equipmentPreset?.value;
    final query = <String, String>{
      'lang': (language ?? defaultLanguage).code,
      if (goal != null) 'goal': goal.value,
      if (level != null) 'level': level.value,
      if (daysPerWeek != null) 'daysPerWeek': '$daysPerWeek',
      if (eqParam != null && eqParam.trim().isNotEmpty)
        'equipment': eqParam.trim(),
    };

    final json = await _get('/v1/plans', queryParameters: query);
    return CuratedPlansResponse.fromJson(json);
  }

  /// Fetches a curated pre-built workout plan by [slug] with hydrated signed
  /// media and optional live adaptations via `GET /v1/plans/{slug}`.
  ///
  /// Throws an [ExerciseDeckNotFoundException] if [slug] does not match any
  /// curated plan.
  Future<WorkoutPlanResponse> getPlan(
    String slug, {
    WorkoutGoal? goal,
    ExerciseDifficulty? level,
    int? daysPerWeek,
    int? durationMinutes,
    EquipmentPreset? equipmentPreset,
    List<String>? equipment,
    List<String>? focusMuscles,
    List<String>? excludeMuscles,
    bool? includeWarmup,
    ExerciseGender? gender,
    ExerciseView view = ExerciseView.compact,
    ExerciseLanguage? language,
    String? seed,
  }) async {
    final encoded = Uri.encodeComponent(slug.trim());
    final eqParam = (equipment != null && equipment.isNotEmpty)
        ? equipment.join(',')
        : equipmentPreset?.value;

    final query = <String, String>{
      'lang': (language ?? defaultLanguage).code,
      'gender': (gender ?? defaultGender).value,
      'view': view.value,
      if (goal != null) 'goal': goal.value,
      if (level != null) 'level': level.value,
      if (daysPerWeek != null) 'daysPerWeek': '$daysPerWeek',
      if (durationMinutes != null) 'durationMinutes': '$durationMinutes',
      if (eqParam != null && eqParam.isNotEmpty) 'equipment': eqParam,
      if (focusMuscles != null && focusMuscles.isNotEmpty)
        'focusMuscles': focusMuscles.join(','),
      if (excludeMuscles != null && excludeMuscles.isNotEmpty)
        'excludeMuscles': excludeMuscles.join(','),
      if (includeWarmup != null) 'includeWarmup': '$includeWarmup',
      if (seed != null && seed.isNotEmpty) 'seed': seed,
    };

    final json = await _get('/v1/plans/$encoded', queryParameters: query);
    return WorkoutPlanResponse.fromJson(json);
  }

  /// Generates a deterministic, personalized multi-day workout plan from user
  /// onboarding preferences via `POST /v1/plans/recommend`.
  ///
  /// Days beyond the active API tier's hydration allowance are returned with
  /// [WorkoutDay.locked] set to `true` and preview exercise names.
  Future<WorkoutPlanResponse> recommendPlan(WorkoutPlanRequest request) async {
    final json = await _post(
      '/v1/plans/recommend',
      body: request.toJson(
        fallbackGender: defaultGender,
        fallbackLanguage: defaultLanguage,
      ),
    );
    return WorkoutPlanResponse.fromJson(json);
  }

  /// Closes the underlying [http.Client] if it was created by this instance.
  void close() {
    if (_ownsHttpClient) {
      _httpClient.close();
    }
  }

  Future<Map<String, dynamic>> _get(
    String path, {
    Map<String, String>? queryParameters,
    bool authenticated = true,
  }) async {
    final uri = _buildUri(path, queryParameters);
    final headers = _buildHeaders(authenticated: authenticated);
    final response = await _send(
      () => _httpClient.get(uri, headers: headers),
    );
    return _handleResponse(response);
  }

  Future<Map<String, dynamic>> _post(
    String path, {
    required Map<String, dynamic> body,
    bool authenticated = true,
  }) async {
    final uri = _buildUri(path);
    final headers = _buildHeaders(authenticated: authenticated, jsonBody: true);
    final response = await _send(
      () => _httpClient.post(uri, headers: headers, body: jsonEncode(body)),
    );
    return _handleResponse(response);
  }

  Uri _buildUri(String path, [Map<String, String>? queryParameters]) {
    final parsed = Uri.parse('$baseUrl$path');
    if (queryParameters == null || queryParameters.isEmpty) {
      return parsed;
    }
    return parsed.replace(queryParameters: queryParameters);
  }

  Map<String, String> _buildHeaders({
    required bool authenticated,
    bool jsonBody = false,
  }) {
    return {
      'Accept': 'application/json',
      if (jsonBody) 'Content-Type': 'application/json',
      if (authenticated && apiKey.isNotEmpty)
        if (useBearerAuth)
          'Authorization': 'Bearer $apiKey'
        else
          'X-API-Key': apiKey,
      ..._defaultHeaders,
    };
  }

  Future<http.Response> _send(Future<http.Response> Function() execute) async {
    try {
      return await execute().timeout(timeout);
    } on TimeoutException catch (e) {
      throw ExerciseDeckNetworkException(
        message: 'Request timed out after ${timeout.inSeconds}s.',
        cause: e,
        code: 'TIMEOUT',
      );
    } on http.ClientException catch (e) {
      throw ExerciseDeckNetworkException(
        message: 'Network request failed: ${e.message}',
        cause: e,
      );
    } on Object catch (e) {
      if (e is ExerciseDeckException) rethrow;
      throw ExerciseDeckNetworkException(
        message: 'Unexpected transport error: $e',
        cause: e,
      );
    }
  }

  Map<String, dynamic> _handleResponse(http.Response response) {
    _captureHeaders(response.headers);

    Map<String, dynamic>? decoded;
    if (response.body.isNotEmpty) {
      try {
        final raw = jsonDecode(response.body);
        if (raw is Map<String, dynamic>) {
          decoded = raw;
        }
      } on FormatException catch (e) {
        if (response.statusCode >= 200 && response.statusCode < 300) {
          throw ExerciseDeckNetworkException(
            message: 'Failed to decode JSON response from ExerciseDeck API.',
            statusCode: response.statusCode,
            code: 'INVALID_JSON',
            cause: e,
          );
        }
      }
    }

    if (response.statusCode >= 200 && response.statusCode < 300) {
      return decoded ?? const <String, dynamic>{};
    }

    throw _buildException(response, decoded);
  }

  void _captureHeaders(Map<String, String> headers) {
    final normalized = {
      for (final entry in headers.entries) entry.key.toLowerCase(): entry.value,
    };

    final tier = normalized['x-tier'];
    final rlLimit = _parseHeaderInt(normalized['x-ratelimit-limit']);
    final rlRem = _parseHeaderInt(normalized['x-ratelimit-remaining']);
    final rlReset = _parseHeaderInt(normalized['x-ratelimit-reset']);
    final maxLimit = _parseHeaderInt(normalized['x-max-limit-per-request']);

    if (tier != null ||
        rlLimit != null ||
        rlRem != null ||
        rlReset != null ||
        maxLimit != null) {
      _lastRateLimit = RateLimitInfo(
        tier: tier,
        limit: rlLimit,
        remaining: rlRem,
        resetSeconds: rlReset,
        maxLimitPerRequest: maxLimit,
      );
    }

    final rawQuotaLimit = normalized['x-quota-limit'];
    final quotaUsed = _parseHeaderInt(normalized['x-quota-used']);
    final rawQuotaRem = normalized['x-quota-remaining'];
    final quotaReset = normalized['x-quota-reset'];

    if (rawQuotaLimit != null ||
        quotaUsed != null ||
        rawQuotaRem != null ||
        quotaReset != null) {
      final isUnlimited = rawQuotaLimit?.toLowerCase() == 'unlimited';
      _lastQuota = QuotaInfo(
        limit: isUnlimited ? null : _parseHeaderInt(rawQuotaLimit),
        isUnlimited: isUnlimited,
        used: quotaUsed,
        remaining: rawQuotaRem?.toLowerCase() == 'unlimited'
            ? null
            : _parseHeaderInt(rawQuotaRem),
        resetAt: quotaReset != null ? DateTime.tryParse(quotaReset) : null,
      );
    }
  }

  ExerciseDeckException _buildException(
    http.Response response,
    Map<String, dynamic>? decoded,
  ) {
    final errorObj = decoded?['error'] is Map<String, dynamic>
        ? decoded!['error'] as Map<String, dynamic>
        : null;
    final code = errorObj?['code']?.toString();
    final message = errorObj?['message']?.toString() ??
        'ExerciseDeck API request failed with HTTP ${response.statusCode}.';
    final upgradeUrl = errorObj?['upgrade']?.toString();
    final docsUrl = errorObj?['docs']?.toString();

    final headers = {
      for (final entry in response.headers.entries)
        entry.key.toLowerCase(): entry.value,
    };

    switch (response.statusCode) {
      case 401:
        return ExerciseDeckAuthException(
          message: message,
          code: code,
          details: errorObj,
          docsUrl: docsUrl,
        );
      case 429:
        if (code == 'MONTHLY_QUOTA_EXCEEDED') {
          return ExerciseDeckQuotaExceededException(
            message: message,
            code: code ?? 'MONTHLY_QUOTA_EXCEEDED',
            details: errorObj,
            upgradeUrl: upgradeUrl ?? 'https://exercisedeck.com/#pricing',
            monthlyLimit: _lastQuota?.limit,
            used: _lastQuota?.used,
            remaining: _lastQuota?.remaining ?? 0,
            resetAt: _lastQuota?.resetAt,
          );
        }
        final retryAfter = _parseHeaderInt(headers['retry-after']) ??
            _lastRateLimit?.resetSeconds;
        return ExerciseDeckRateLimitException(
          message: message,
          code: code ?? 'RATE_LIMIT_EXCEEDED',
          details: errorObj,
          upgradeUrl: upgradeUrl,
          retryAfterSeconds: retryAfter,
          limitPerMinute: _lastRateLimit?.limit,
          remaining: _lastRateLimit?.remaining,
          resetSeconds: _lastRateLimit?.resetSeconds,
        );
      case 403:
        return ExerciseDeckTierLimitException(
          message: message,
          code: code,
          details: errorObj,
          upgradeUrl: upgradeUrl ?? 'https://exercisedeck.com/#pricing',
          tier: _lastRateLimit?.tier,
        );
      case 400:
        if (code == 'LIMIT_EXCEEDED' ||
            code == 'BATCH_LIMIT_EXCEEDED' ||
            code == 'RANDOM_LIMIT_EXCEEDED') {
          final maxAllowed = (errorObj?['maxLimit'] as num?)?.toInt() ??
              (errorObj?['maxCount'] as num?)?.toInt();
          return ExerciseDeckTierLimitException(
            message: message,
            statusCode: 400,
            code: code,
            details: errorObj,
            upgradeUrl: upgradeUrl ?? 'https://exercisedeck.com/#pricing',
            tier: _lastRateLimit?.tier,
            maxAllowed: maxAllowed,
          );
        }
        return ExerciseDeckValidationException(
          message: message,
          code: code,
          details: errorObj,
        );
      case 404:
        return ExerciseDeckNotFoundException(
          message: message,
          code: code,
          details: errorObj,
        );
      default:
        return ExerciseDeckException(
          message: message,
          statusCode: response.statusCode,
          code: code,
          details: errorObj,
          upgradeUrl: upgradeUrl,
          docsUrl: docsUrl,
        );
    }
  }

  static int? _parseHeaderInt(String? value) {
    if (value == null) return null;
    return int.tryParse(value.trim());
  }

  static String _stripTrailingSlash(String url) {
    var clean = url.trim();
    while (clean.endsWith('/')) {
      clean = clean.substring(0, clean.length - 1);
    }
    return clean;
  }
}
