import 'dart:convert';

import 'package:exercisedeck/exercisedeck.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

Map<String, dynamic> _sampleFullExerciseJson({String lang = 'en'}) => {
      'id': 'chest__classic_push_up',
      'slug': 'classic_push_up',
      'language': lang,
      'name': lang == 'es' ? 'Flexión Clásica' : 'Classic Push-Up',
      if (lang != 'en') 'nameEn': 'Classic Push-Up',
      'aliases': ['Pushup', 'Floor Press-Up'],
      'category': 'strength',
      'categoryLabel': lang == 'es' ? 'Fuerza' : 'Strength',
      'difficulty': 'beginner',
      'difficultyLabel': lang == 'es' ? 'Principiante' : 'Beginner',
      'force': 'push',
      'forceLabel': lang == 'es' ? 'Empuje' : 'Push',
      'mechanic': 'compound',
      'mechanicLabel': lang == 'es' ? 'Compuesto' : 'Compound',
      'equipment': {
        'primary': 'body only',
        'primaryLabel': lang == 'es' ? 'Peso corporal' : 'Body Only',
        'required': ['Exercise Mat'],
      },
      'muscles': {
        'primaryGroup': 'chest',
        'primaryGroupLabel': lang == 'es' ? 'Pecho' : 'Chest',
        'exactTargets': ['Pectoralis Major'],
        'secondary': ['Triceps', 'Anterior Deltoid'],
        'stabilizers': ['Core'],
      },
      'overview': 'Foundational bodyweight pressing exercise.',
      'technique': {
        'startingPosition': ['Place hands slightly wider than shoulder width.'],
        'execution': ['Lower chest toward floor, then press back up.'],
        'breathing': {
          'pattern': 'Inhale down, exhale up.',
          'inhalePhase': 'Lowering phase',
          'exhalePhase': 'Pressing phase',
        },
        'tempo': '2-0-1-0',
        'recommendedSetsReps': {'hypertrophy': '3-4 x 10-15'},
      },
      'commonMistakes': [
        {
          'mistake': 'Sagging hips',
          'fix': 'Brace glutes and abdominals throughout.',
        },
      ],
      'tips': ['Keep elbows at a 45-degree angle.'],
      'variations': {
        'easier': ['Incline Push-Up'],
        'harder': ['Decline Push-Up'],
        'alternatives': ['Dumbbell Bench Press'],
      },
      'safetyNotes': 'Stop if wrist discomfort occurs.',
      'tags': ['bodyweight', 'upper_body'],
      'media': {
        'resolution': '1280x720',
        'aspectRatio': '16:9',
        'watermarked': false,
        'urlExpiresInSeconds': 3600,
        'offlineCacheAllowed': true,
        'female': {
          'startImage': 'https://api.exercisedeck.com/v1/m/f_start',
          'endImage': 'https://api.exercisedeck.com/v1/m/f_end',
          'posterImage': 'https://api.exercisedeck.com/v1/m/f_poster',
          'animationMp4': 'https://api.exercisedeck.com/v1/m/f_mp4',
          'animationWebp': 'https://api.exercisedeck.com/v1/m/f_webp',
        },
        'male': {
          'startImage': 'https://api.exercisedeck.com/v1/m/m_start',
          'endImage': 'https://api.exercisedeck.com/v1/m/m_end',
          'posterImage': 'https://api.exercisedeck.com/v1/m/m_poster',
          'animationMp4': 'https://api.exercisedeck.com/v1/m/m_mp4',
          'animationWebp': 'https://api.exercisedeck.com/v1/m/m_webp',
        },
      },
    };

Map<String, dynamic> _sampleCompactExerciseJson() => {
      'id': 'glutes__barbell_hip_thrust',
      'slug': 'barbell_hip_thrust',
      'language': 'en',
      'name': 'Barbell Hip Thrust',
      'category': 'strength',
      'categoryLabel': 'Strength',
      'difficulty': 'intermediate',
      'difficultyLabel': 'Intermediate',
      'force': 'push',
      'mechanic': 'compound',
      'equipment': 'barbell',
      'equipmentLabel': 'Barbell',
      'primaryMuscle': 'glutes',
      'primaryMuscleLabel': 'Glutes',
      'secondaryMuscles': ['Hamstrings'],
      'overview': 'Heavy glute bridge variation.',
      'media': {
        'resolution': '1280x720',
        'aspectRatio': '16:9',
        'watermarked': false,
        'female': {
          'posterImage': 'https://api.exercisedeck.com/v1/m/ht_poster',
        },
      },
    };

Map<String, dynamic> _samplePlanResponseJson({int lockedDays = 3}) => {
      'language': 'fr',
      'tierAccess': {
        'tier': 'free',
        'hydratedDays': 1,
        'totalDays': 1 + lockedDays,
        'lockedDays': lockedDays,
        if (lockedDays > 0)
          'upgradeMessage':
              "Your 'free' tier hydrates up to 1 day(s) per plan.",
      },
      'plan': {
        'slug': 'upper-lower-hypertrophy-4d',
        'title': 'Upper / Lower Hypertrophy',
        'summary': 'Balanced 4-day muscle-building split.',
        'goal': 'muscle_gain',
        'goalLabel': 'Prise de muscle',
        'level': 'intermediate',
        'levelLabel': 'Intermédiaire',
        'weeks': 8,
        'daysPerWeek': 4,
        'estimatedMinutesPerSession': 45,
        'equipmentPreset': 'home_dumbbells',
        'equipmentUsed': ['dumbbell', 'body only'],
        'progressionRule': 'Add 1 rep each week until top of range.',
        'seed': 'v2',
        'adaptationsApplied': ['equipment_adapted'],
        'weeklyVolumeByMuscle': [
          {'muscle': 'chest', 'label': 'Pectoraux', 'sets': 12},
        ],
        'schedule': [
          {
            'day': 1,
            'name': 'Upper A',
            'focusMuscles': [
              {'id': 'chest', 'label': 'Pectoraux'},
            ],
            'estimatedMinutes': 45,
            'exerciseCount': 1,
            'locked': false,
            'warmup': [
              {
                'order': 1,
                'durationSeconds': 40,
                'exercise': _sampleCompactExerciseJson(),
              },
            ],
            'exercises': [
              {
                'order': 1,
                'role': 'compound_primary',
                'roleLabel': 'Polyarticulaire Principal',
                'sets': 4,
                'reps': '8-10',
                'restSeconds': 90,
                'rpe': 8,
                'tempo': '2-0-1-0',
                'adapted': true,
                'swapReason': 'equipment_adapted',
                'exercise': _sampleFullExerciseJson(lang: 'fr'),
              },
            ],
          },
          {
            'day': 2,
            'name': 'Lower A',
            'focusMuscles': [
              {'id': 'glutes', 'label': 'Fessiers'},
            ],
            'estimatedMinutes': 45,
            'exerciseCount': 2,
            'locked': true,
            'upgradeRequired': true,
            'previewExerciseNames': ['Squat Haltères', 'Hip Thrust'],
          },
        ],
      },
    };

void main() {
  group('ExerciseDeckClient authentication & headers', () {
    test('sends X-API-Key header by default and parses rate/quota headers',
        () async {
      late http.Request captured;
      final mockHttp = MockClient((request) async {
        captured = request;
        return http.Response(
          jsonEncode({
            'language': 'en',
            'pagination': {
              'total': 1,
              'count': 1,
              'limit': 10,
              'maxLimit': 30,
              'offset': 0,
              'hasMore': false,
              'nextOffset': null,
            },
            'filters': {'gender': 'both', 'view': 'full', 'lang': 'en'},
            'exercises': [_sampleFullExerciseJson()],
          }),
          200,
          headers: {
            'content-type': 'application/json',
            'x-tier': 'pro',
            'x-ratelimit-limit': '240',
            'x-ratelimit-remaining': '239',
            'x-ratelimit-reset': '58',
            'x-max-limit-per-request': '30',
            'x-quota-limit': '50000',
            'x-quota-used': '120',
            'x-quota-remaining': '49880',
            'x-quota-reset': '2027-01-01T00:00:00.000Z',
          },
        );
      });

      final client = ExerciseDeckClient(
        apiKey: 'ed_test_123',
        httpClient: mockHttp,
      );

      final res = await client.listExercises(
        q: 'push up',
        muscles: ['chest', 'triceps'],
        secondaryMuscle: 'deltoid',
        equipment: ['body only'],
        difficulty: ExerciseDifficulty.beginner,
        categories: ['strength'],
        force: ExerciseForce.push,
        mechanic: ExerciseMechanic.compound,
        tags: ['upper_body'],
        sort: ExerciseSort.name,
        limit: 10,
        offset: 0,
      );

      expect(captured.headers['X-API-Key'], 'ed_test_123');
      expect(captured.headers['Authorization'], isNull);
      expect(captured.url.path, '/v1/exercises');
      expect(captured.url.queryParameters['q'], 'push up');
      expect(captured.url.queryParameters['muscle'], 'chest,triceps');
      expect(captured.url.queryParameters['secondaryMuscle'], 'deltoid');
      expect(captured.url.queryParameters['equipment'], 'body only');
      expect(captured.url.queryParameters['difficulty'], 'beginner');
      expect(captured.url.queryParameters['force'], 'push');
      expect(captured.url.queryParameters['mechanic'], 'compound');
      expect(captured.url.queryParameters['sort'], 'name');

      expect(res.exercises, hasLength(1));
      expect(res.exercises.first.id, 'chest__classic_push_up');
      expect(res.exercises.first.technique?.tempo, '2-0-1-0');
      expect(res.exercises.first.commonMistakes.first.mistake, 'Sagging hips');
      expect(res.exercises.first.media.hasBothVariants, isTrue);

      expect(client.lastRateLimit?.tier, 'pro');
      expect(client.lastRateLimit?.limit, 240);
      expect(client.lastRateLimit?.remaining, 239);
      expect(client.lastRateLimit?.maxLimitPerRequest, 30);
      expect(client.lastQuota?.limit, 50000);
      expect(client.lastQuota?.used, 120);
      expect(client.lastQuota?.remaining, 49880);
      expect(client.lastQuota?.isUnlimited, isFalse);
    });

    test('sends Authorization Bearer header when useBearerAuth is true',
        () async {
      late http.Request captured;
      final client = ExerciseDeckClient(
        apiKey: 'ed_bearer_999',
        useBearerAuth: true,
        httpClient: MockClient((request) async {
          captured = request;
          return http.Response(
            jsonEncode(_sampleFullExerciseJson()),
            200,
          );
        }),
      );

      final ex = await client.getExercise('classic_push_up');
      expect(captured.headers['Authorization'], 'Bearer ed_bearer_999');
      expect(captured.headers['X-API-Key'], isNull);
      expect(ex.slug, 'classic_push_up');
    });

    test('getHealth calls /health without authentication headers', () async {
      late http.Request captured;
      final client = ExerciseDeckClient(
        apiKey: 'ed_secret',
        httpClient: MockClient((request) async {
          captured = request;
          return http.Response(
            jsonEncode({
              'ok': true,
              'service': 'exercisedeck-api',
              'version': '1.0.0',
              'exercises': 1020,
              'variants': 1400,
              'uptimeSec': 420,
              'timestamp': '2026-12-28T07:00:00.000Z',
            }),
            200,
          );
        }),
      );

      final health = await client.getHealth();
      expect(captured.url.path, '/health');
      expect(captured.headers.containsKey('X-API-Key'), isFalse);
      expect(health.ok, isTrue);
      expect(health.exercises, 1020);
      expect(health.variants, 1400);
    });
  });

  group('ExerciseDeckClient 6-language support & exercise endpoints', () {
    test('supports all 6 languages and parses localized fields', () async {
      for (final lang in ExerciseLanguage.values) {
        late Uri capturedUri;
        final client = ExerciseDeckClient(
          apiKey: 'ed_key',
          httpClient: MockClient((request) async {
            capturedUri = request.url;
            return http.Response(
              jsonEncode(_sampleFullExerciseJson(lang: lang.code)),
              200,
            );
          }),
        );

        final ex = await client.getExercise('classic_push_up', language: lang);
        expect(capturedUri.queryParameters['lang'], lang.code);
        expect(ex.language, lang);
        if (lang == ExerciseLanguage.es) {
          expect(ex.name, 'Flexión Clásica');
          expect(ex.nameEn, 'Classic Push-Up');
          expect(ex.muscles.displayLabel, 'Pecho');
          expect(ex.equipment.displayLabel, 'Peso corporal');
        }
      }
    });

    test('getExercisesBatch posts JSON ids and handles compact + notFound',
        () async {
      late Map<String, dynamic> sentBody;
      final client = ExerciseDeckClient(
        apiKey: 'ed_key',
        httpClient: MockClient((request) async {
          expect(request.method, 'POST');
          expect(request.url.path, '/v1/exercises/batch');
          sentBody = jsonDecode(request.body) as Map<String, dynamic>;
          return http.Response(
            jsonEncode({
              'language': 'de',
              'count': 1,
              'notFound': ['unknown_move'],
              'exercises': [_sampleCompactExerciseJson()],
            }),
            200,
          );
        }),
      );

      final res = await client.getExercisesBatch(
        ['barbell_hip_thrust', 'unknown_move'],
        language: ExerciseLanguage.de,
        gender: ExerciseGender.female,
        view: ExerciseView.compact,
      );

      expect(sentBody['ids'], ['barbell_hip_thrust', 'unknown_move']);
      expect(sentBody['lang'], 'de');
      expect(sentBody['gender'], 'female');
      expect(sentBody['view'], 'compact');
      expect(res.count, 1);
      expect(res.notFound, ['unknown_move']);
      expect(res.exercises.first.equipment.primary, 'barbell');
      expect(res.exercises.first.muscles.primaryGroup, 'glutes');
    });

    test('getRandomExercises sends filter params and parses poolSize',
        () async {
      late Uri capturedUri;
      final client = ExerciseDeckClient(
        apiKey: 'ed_key',
        httpClient: MockClient((request) async {
          capturedUri = request.url;
          return http.Response(
            jsonEncode({
              'language': 'it',
              'count': 2,
              'poolSize': 48,
              'exercises': [
                _sampleCompactExerciseJson(),
                _sampleFullExerciseJson(lang: 'it'),
              ],
            }),
            200,
          );
        }),
      );

      final res = await client.getRandomExercises(
        count: 2,
        muscles: ['glutes'],
        equipment: ['barbell'],
        difficulty: ExerciseDifficulty.intermediate,
        language: ExerciseLanguage.it,
      );

      expect(capturedUri.path, '/v1/exercises/random');
      expect(capturedUri.queryParameters['count'], '2');
      expect(capturedUri.queryParameters['muscle'], 'glutes');
      expect(capturedUri.queryParameters['lang'], 'it');
      expect(res.count, 2);
      expect(res.poolSize, 48);
      expect(res.exercises, hasLength(2));
    });
  });

  group('ExerciseDeckClient metadata & account usage endpoints', () {
    test('fetches languages, muscles, equipment, categories, stats, and usage',
        () async {
      final client = ExerciseDeckClient(
        apiKey: 'ed_key',
        httpClient: MockClient((request) async {
          switch (request.url.path) {
            case '/v1/languages':
              return http.Response(
                jsonEncode({
                  'count': 6,
                  'languages': [
                    {'code': 'en', 'name': 'English', 'nativeName': 'English'},
                    {
                      'code': 'pt',
                      'name': 'Portuguese',
                      'nativeName': 'Português'
                    },
                  ],
                }),
                200,
              );
            case '/v1/muscles':
              return http.Response(
                jsonEncode({
                  'language': 'pt',
                  'count': 1,
                  'muscles': [
                    {'id': 'chest', 'name': 'Peito', 'exerciseCount': 85},
                  ],
                }),
                200,
              );
            case '/v1/equipment':
              return http.Response(
                jsonEncode({
                  'language': 'en',
                  'count': 1,
                  'equipment': [
                    {
                      'id': 'dumbbell',
                      'name': 'Dumbbell',
                      'exerciseCount': 210
                    },
                  ],
                }),
                200,
              );
            case '/v1/categories':
              return http.Response(
                jsonEncode({
                  'language': 'en',
                  'count': 1,
                  'categories': [
                    {
                      'id': 'strength',
                      'name': 'Strength',
                      'exerciseCount': 800
                    },
                  ],
                }),
                200,
              );
            case '/v1/stats':
              return http.Response(
                jsonEncode({
                  'schemaVersion': '2.0.0',
                  'generatedAt': '2026-12-01T00:00:00.000Z',
                  'languages': ['en', 'es', 'fr', 'de', 'pt', 'it'],
                  'summary': {
                    'totalExercises': 1024,
                    'totalVariants': 1420,
                    'muscleGroups': {'chest': 85},
                    'equipment': {'dumbbell': 210},
                    'categories': {'strength': 800},
                  },
                  'tier': {
                    'id': 'pro',
                    'mediaQuality': '720p',
                    'watermarked': false,
                    'offlineCacheAllowed': true,
                  },
                }),
                200,
              );
            case '/v1/account/usage':
              return http.Response(
                jsonEncode({
                  'key': {
                    'id': 'key_1',
                    'name': 'Prod Flutter App',
                    'prefix': 'ed_live_ab12',
                    'tier': 'starter',
                    'tierLabel': 'Starter',
                  },
                  'limits': {
                    'monthlyQuota': 5000,
                    'rateLimitPerMinute': 60,
                    'maxLimitPerRequest': 20,
                    'maxBatchSize': 10,
                    'maxRandomCount': 10,
                    'maxPlanDays': 4,
                    'plansPreviewOnly': false,
                    'mediaQuality': '720p',
                    'watermarked': false,
                    'offlineCacheAllowed': false,
                    'distinctExerciseCapPerMonth': null,
                  },
                  'usage': {
                    'month': '2026-12',
                    'requests': 412,
                    'mediaHits': 1890,
                    'distinctExercisesAccessed': 95,
                    'resetAt': '2027-01-01T00:00:00.000Z',
                  },
                }),
                200,
              );
            default:
              return http.Response('Not Found', 404);
          }
        }),
      );

      final langs = await client.getLanguages();
      expect(langs.count, 6);
      expect(langs.languages.last.language, ExerciseLanguage.pt);

      final muscles = await client.getMuscles(language: ExerciseLanguage.pt);
      expect(muscles.muscles.first.name, 'Peito');

      final eq = await client.getEquipment();
      expect(eq.equipment.first.exerciseCount, 210);

      final cats = await client.getCategories();
      expect(cats.categories.first.id, 'strength');

      final stats = await client.getStats();
      expect(stats.summary.totalExercises, 1024);
      expect(stats.tier.offlineCacheAllowed, isTrue);

      final usage = await client.getAccountUsage();
      expect(usage.key.tier, 'starter');
      expect(usage.limits.maxPlanDays, 4);
      expect(usage.usage.requests, 412);
    });
  });

  group('ExerciseDeckClient workout plan endpoints', () {
    test('getPlansMeta, listPlans, getPlan, and recommendPlan work end-to-end',
        () async {
      Map<String, dynamic>? recommendBody;
      Uri? getPlanUri;

      final client = ExerciseDeckClient(
        apiKey: 'ed_key',
        httpClient: MockClient((request) async {
          if (request.url.path == '/v1/plans/meta') {
            return http.Response(
              jsonEncode({
                'language': 'en',
                'totalCuratedPlans': 18,
                'goals': [
                  {'id': 'muscle_gain', 'label': 'Muscle Gain'},
                ],
                'levels': [
                  {'id': 'beginner', 'label': 'Beginner'},
                ],
                'equipmentPresets': [
                  {
                    'id': 'home_dumbbells',
                    'label': 'Home Dumbbells',
                    'equipment': ['dumbbell', 'body only'],
                  },
                ],
                'daysPerWeekRange': {'min': 1, 'max': 6},
                'durationMinutesRange': {'min': 15, 'max': 90},
                'tierLimits': {
                  'tier': 'pro',
                  'maxHydratedDays': 6,
                  'previewOnly': false,
                },
              }),
              200,
            );
          }
          if (request.url.path == '/v1/plans' && request.method == 'GET') {
            return http.Response(
              jsonEncode({
                'language': 'en',
                'count': 1,
                'tierLimits': {
                  'tier': 'pro',
                  'maxHydratedDays': 6,
                  'previewOnly': false,
                },
                'plans': [
                  {
                    'slug': 'upper-lower-hypertrophy-4d',
                    'title': 'Upper / Lower Hypertrophy',
                    'summary': 'Balanced 4-day split',
                    'goal': 'muscle_gain',
                    'goalLabel': 'Muscle Gain',
                    'secondaryGoals': ['strength'],
                    'level': 'intermediate',
                    'levelLabel': 'Intermediate',
                    'daysPerWeek': 4,
                    'weeks': 8,
                    'estimatedMinutes': 45,
                    'equipmentPreset': 'full_gym',
                    'equipmentPresetLabel': 'Full Gym',
                    'tags': ['hypertrophy'],
                    'targetMuscles': [
                      {'id': 'chest', 'label': 'Chest'},
                    ],
                    'totalExercises': 24,
                    'dayOutlines': [
                      {
                        'day': 1,
                        'name': 'Upper A',
                        'exerciseCount': 6,
                        'focusMuscles': ['chest', 'lats'],
                      },
                    ],
                  },
                ],
              }),
              200,
            );
          }
          if (request.url.path == '/v1/plans/upper-lower-hypertrophy-4d') {
            getPlanUri = request.url;
            return http.Response(jsonEncode(_samplePlanResponseJson()), 200);
          }
          if (request.url.path == '/v1/plans/recommend' &&
              request.method == 'POST') {
            recommendBody = jsonDecode(request.body) as Map<String, dynamic>;
            return http.Response(jsonEncode(_samplePlanResponseJson()), 200);
          }
          return http.Response('Not found', 404);
        }),
      );

      final meta = await client.getPlansMeta();
      expect(meta.totalCuratedPlans, 18);
      expect(meta.tierLimits.maxHydratedDays, 6);

      final plans = await client.listPlans(
        goal: WorkoutGoal.muscleGain,
        level: ExerciseDifficulty.intermediate,
        daysPerWeek: 4,
      );
      expect(plans.plans.first.slug, 'upper-lower-hypertrophy-4d');
      expect(plans.plans.first.dayOutlines.first.exerciseCount, 6);

      final fetched = await client.getPlan(
        'upper-lower-hypertrophy-4d',
        equipmentPreset: EquipmentPreset.homeDumbbells,
        durationMinutes: 45,
        language: ExerciseLanguage.fr,
      );
      expect(getPlanUri?.queryParameters['equipment'], 'home_dumbbells');
      expect(getPlanUri?.queryParameters['durationMinutes'], '45');
      expect(fetched.plan.schedule, hasLength(2));

      final rec = await client.recommendPlan(
        const WorkoutPlanRequest(
          goal: WorkoutGoal.gluteFocus,
          level: ExerciseDifficulty.advanced,
          daysPerWeek: 5,
          durationMinutes: 60,
          equipment: ['dumbbell', 'body only'],
          focusMuscles: ['glutes', 'abdominals'],
          excludeMuscles: ['lower_back'],
          language: ExerciseLanguage.fr,
          seed: 'v2',
        ),
      );

      expect(recommendBody?['goal'], 'glute_focus');
      expect(recommendBody?['level'], 'advanced');
      expect(recommendBody?['daysPerWeek'], 5);
      expect(recommendBody?['durationMinutes'], 60);
      expect(recommendBody?['equipment'], ['dumbbell', 'body only']);
      expect(recommendBody?['focusMuscles'], ['glutes', 'abdominals']);
      expect(recommendBody?['excludeMuscles'], ['lower_back']);
      expect(recommendBody?['lang'], 'fr');
      expect(rec.tierAccess.hasLockedDays, isTrue);
      expect(rec.plan.schedule.first.locked, isFalse);
      expect(rec.plan.schedule.first.exercises.first.sets, 4);
      expect(rec.plan.schedule.first.exercises.first.adapted, isTrue);
      expect(rec.plan.schedule[1].locked, isTrue);
      expect(
        rec.plan.schedule[1].previewExerciseNames,
        contains('Hip Thrust'),
      );
    });
  });

  group('ExerciseDeckClient exception hierarchy', () {
    test('maps 401 to ExerciseDeckAuthException', () async {
      final client = ExerciseDeckClient(
        apiKey: 'bad_key',
        httpClient: MockClient(
          (_) async => http.Response(
            jsonEncode({
              'error': {
                'code': 'INVALID_API_KEY',
                'message': 'API key is invalid or has been revoked.',
              },
            }),
            401,
          ),
        ),
      );

      await expectLater(
        client.listExercises(),
        throwsA(
          isA<ExerciseDeckAuthException>()
              .having((e) => e.statusCode, 'statusCode', 401)
              .having((e) => e.code, 'code', 'INVALID_API_KEY'),
        ),
      );
    });

    test('maps 429 RATE_LIMIT_EXCEEDED to ExerciseDeckRateLimitException',
        () async {
      final client = ExerciseDeckClient(
        apiKey: 'ed_key',
        httpClient: MockClient(
          (_) async => http.Response(
            jsonEncode({
              'error': {
                'code': 'RATE_LIMIT_EXCEEDED',
                'message': 'Rate limit exceeded.',
              },
            }),
            429,
            headers: {
              'retry-after': '17',
              'x-ratelimit-limit': '20',
              'x-ratelimit-remaining': '0',
              'x-ratelimit-reset': '17',
            },
          ),
        ),
      );

      await expectLater(
        client.listExercises(),
        throwsA(
          isA<ExerciseDeckRateLimitException>()
              .having((e) => e.retryAfterSeconds, 'retryAfterSeconds', 17)
              .having((e) => e.limitPerMinute, 'limitPerMinute', 20),
        ),
      );
    });

    test(
        'maps 429 MONTHLY_QUOTA_EXCEEDED to ExerciseDeckQuotaExceededException',
        () async {
      final client = ExerciseDeckClient(
        apiKey: 'ed_key',
        httpClient: MockClient(
          (_) async => http.Response(
            jsonEncode({
              'error': {
                'code': 'MONTHLY_QUOTA_EXCEEDED',
                'message': 'Monthly quota reached.',
                'upgrade': 'https://api.exercisedeck.com/docs#pricing',
              },
            }),
            429,
            headers: {
              'x-quota-limit': '500',
              'x-quota-used': '500',
              'x-quota-remaining': '0',
              'x-quota-reset': '2027-01-01T00:00:00.000Z',
            },
          ),
        ),
      );

      await expectLater(
        client.listExercises(),
        throwsA(
          isA<ExerciseDeckQuotaExceededException>()
              .having((e) => e.monthlyLimit, 'monthlyLimit', 500)
              .having((e) => e.used, 'used', 500)
              .having(
                (e) => e.upgradeUrl,
                'upgradeUrl',
                'https://api.exercisedeck.com/docs#pricing',
              ),
        ),
      );
    });

    test(
        'maps 403 FREE_TIER_DISTINCT_EXERCISE_CAP to ExerciseDeckTierLimitException',
        () async {
      final client = ExerciseDeckClient(
        apiKey: 'ed_free',
        httpClient: MockClient(
          (_) async => http.Response(
            jsonEncode({
              'error': {
                'code': 'FREE_TIER_DISTINCT_EXERCISE_CAP',
                'message': 'Free tier allows inspecting up to 150 exercises.',
              },
            }),
            403,
            headers: {'x-tier': 'free'},
          ),
        ),
      );

      await expectLater(
        client.getExercise('classic_push_up'),
        throwsA(
          isA<ExerciseDeckTierLimitException>()
              .having((e) => e.isDistinctExerciseCap, 'isDistinctExerciseCap',
                  isTrue)
              .having((e) => e.tier, 'tier', 'free'),
        ),
      );
    });

    test(
        'maps 400 LIMIT_EXCEEDED to ExerciseDeckTierLimitException with maxAllowed',
        () async {
      final client = ExerciseDeckClient(
        apiKey: 'ed_free',
        httpClient: MockClient(
          (_) async => http.Response(
            jsonEncode({
              'error': {
                'code': 'LIMIT_EXCEEDED',
                'message': 'Requested limit exceeds free tier max of 10.',
                'maxLimit': 10,
              },
            }),
            400,
            headers: {'x-tier': 'free'},
          ),
        ),
      );

      await expectLater(
        client.listExercises(limit: 50),
        throwsA(
          isA<ExerciseDeckTierLimitException>()
              .having((e) => e.statusCode, 'statusCode', 400)
              .having((e) => e.maxAllowed, 'maxAllowed', 10),
        ),
      );
    });

    test('maps 400 validation errors to ExerciseDeckValidationException',
        () async {
      final client = ExerciseDeckClient(
        apiKey: 'ed_key',
        httpClient: MockClient(
          (_) async => http.Response(
            jsonEncode({
              'error': {
                'code': 'INVALID_DAYS_PER_WEEK',
                'message': 'daysPerWeek must be between 1 and 6.',
              },
            }),
            400,
          ),
        ),
      );

      await expectLater(
        client.recommendPlan(const WorkoutPlanRequest(daysPerWeek: 9)),
        throwsA(
          isA<ExerciseDeckValidationException>()
              .having((e) => e.code, 'code', 'INVALID_DAYS_PER_WEEK'),
        ),
      );
    });

    test('maps 404 to ExerciseDeckNotFoundException', () async {
      final client = ExerciseDeckClient(
        apiKey: 'ed_key',
        httpClient: MockClient(
          (_) async => http.Response(
            jsonEncode({
              'error': {
                'code': 'EXERCISE_NOT_FOUND',
                'message': 'Not found.',
              },
            }),
            404,
          ),
        ),
      );

      await expectLater(
        client.getExercise('non_existent'),
        throwsA(isA<ExerciseDeckNotFoundException>()),
      );
    });

    test('maps client transport errors to ExerciseDeckNetworkException',
        () async {
      final client = ExerciseDeckClient(
        apiKey: 'ed_key',
        httpClient: MockClient(
          (_) async => throw http.ClientException('Connection refused'),
        ),
      );

      await expectLater(
        client.listExercises(),
        throwsA(isA<ExerciseDeckNetworkException>()),
      );
    });
  });
}
