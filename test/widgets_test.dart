import 'dart:convert';

import 'package:exercisedeck/exercisedeck.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

Exercise _buildTestExercise({
  bool includeMale = true,
  bool includeWebp = true,
  bool includeMp4 = true,
  bool includePoster = true,
  bool includeStart = true,
  bool includeEnd = true,
}) {
  return Exercise(
    id: 'chest__classic_push_up',
    slug: 'classic_push_up',
    name: 'Classic Push-Up',
    category: 'strength',
    categoryLabel: 'Strength',
    difficulty: 'beginner',
    difficultyLabel: 'Beginner',
    equipment: const ExerciseEquipment(
      primary: 'body only',
      primaryLabel: 'Body Only',
    ),
    muscles: const ExerciseMuscles(
      primaryGroup: 'chest',
      primaryGroupLabel: 'Chest',
      secondary: ['Triceps'],
    ),
    overview: 'Build upper-body pushing strength anywhere.',
    media: ExerciseMedia(
      female: VariantMedia(
        animationWebp: includeWebp ? 'https://mock/female.webp' : null,
        animationMp4: includeMp4 ? 'https://mock/female.mp4' : null,
        posterImage: includePoster ? 'https://mock/female_poster.jpg' : null,
        startImage: includeStart ? 'https://mock/female_start.jpg' : null,
        endImage: includeEnd ? 'https://mock/female_end.jpg' : null,
      ),
      male: includeMale
          ? VariantMedia(
              animationWebp: includeWebp ? 'https://mock/male.webp' : null,
              animationMp4: includeMp4 ? 'https://mock/male.mp4' : null,
              posterImage:
                  includePoster ? 'https://mock/male_poster.jpg' : null,
              startImage: includeStart ? 'https://mock/male_start.jpg' : null,
              endImage: includeEnd ? 'https://mock/male_end.jpg' : null,
            )
          : null,
    ),
  );
}

Widget _mockImageBuilder(BuildContext context, String url, BoxFit fit) {
  return Center(
    child: Text('IMG:$url', key: ValueKey<String>('rendered:$url')),
  );
}

void main() {
  group('ExerciseAnimationPlayer', () {
    testWidgets(
      'switches between female and male variants, frame modes, and renders brandLogo',
      (tester) async {
        final exercise = _buildTestExercise();
        MediaVariant? changedTo;

        await tester.pumpWidget(
          MaterialApp(
            home: Scaffold(
              body: ExerciseAnimationPlayer.fromExercise(
                exercise: exercise,
                onVariantChanged: (v) => changedTo = v,
                brandLogo: const Text('ACME FIT'),
                imageBuilder: _mockImageBuilder,
              ),
            ),
          ),
        );

        // Auto-plays female WebP animation by default.
        expect(find.text('IMG:https://mock/female.webp'), findsOneWidget);
        expect(find.text('ACME FIT'), findsOneWidget);

        // Switch to Male character variant.
        await tester.tap(find.text('Male'));
        await tester.pumpAndSettle();

        expect(changedTo, MediaVariant.male);
        expect(find.text('IMG:https://mock/male.webp'), findsOneWidget);

        // Switch to Start frame, then End frame.
        await tester.tap(find.text('Start'));
        await tester.pumpAndSettle();
        expect(find.text('IMG:https://mock/male_start.jpg'), findsOneWidget);

        await tester.tap(find.text('End'));
        await tester.pumpAndSettle();
        expect(find.text('IMG:https://mock/male_end.jpg'), findsOneWidget);

        // Tap Play to resume looping animation.
        await tester.tap(find.byTooltip('Play animation'));
        await tester.pumpAndSettle();
        expect(find.text('IMG:https://mock/male.webp'), findsOneWidget);

        // Tap Pause to fall back to poster frame.
        await tester.tap(find.byTooltip('Pause animation'));
        await tester.pumpAndSettle();
        expect(find.text('IMG:https://mock/male_poster.jpg'), findsOneWidget);
      },
    );

    testWidgets(
      'falls back cleanly from missing WebP/poster to start and end frames',
      (tester) async {
        final onlyStartEnd = _buildTestExercise(
          includeMale: false,
          includeWebp: false,
          includeMp4: false,
          includePoster: false,
        );

        await tester.pumpWidget(
          MaterialApp(
            home: Scaffold(
              body: ExerciseAnimationPlayer.fromExercise(
                exercise: onlyStartEnd,
                imageBuilder: _mockImageBuilder,
              ),
            ),
          ),
        );

        // Gender switcher should be hidden when only female is available.
        expect(find.text('Male'), findsNothing);
        // Automatically falls back to startImage.
        expect(find.text('IMG:https://mock/female_start.jpg'), findsOneWidget);

        // Switch to End frame.
        await tester.tap(find.text('End'));
        await tester.pumpAndSettle();
        expect(find.text('IMG:https://mock/female_end.jpg'), findsOneWidget);
      },
    );

    testWidgets('uses custom videoBuilder when animationMp4 is available',
        (tester) async {
      final exercise = _buildTestExercise();

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: ExerciseAnimationPlayer.fromExercise(
              exercise: exercise,
              imageBuilder: _mockImageBuilder,
              videoBuilder: (context, mp4Url, variant) =>
                  Center(child: Text('MP4:$mp4Url')),
            ),
          ),
        ),
      );

      expect(find.text('MP4:https://mock/female.mp4'), findsOneWidget);
    });

    testWidgets('renders fallback placeholder when media has no URLs',
        (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: ExerciseAnimationPlayer(
              media: ExerciseMedia(),
            ),
          ),
        ),
      );

      expect(find.text('Preview unavailable'), findsOneWidget);
    });
  });

  group('ExerciseCard', () {
    testWidgets(
      'displays localized badges, overview, brandLogo, and handles taps',
      (tester) async {
        final exercise = _buildTestExercise();
        var tapped = false;

        await tester.pumpWidget(
          MaterialApp(
            home: Scaffold(
              body: SingleChildScrollView(
                child: ExerciseCard(
                  exercise: exercise,
                  brandLogo: const Text('MY GYM'),
                  trailing: const Icon(Icons.bookmark_border),
                  onTap: () => tapped = true,
                  imageBuilder: _mockImageBuilder,
                ),
              ),
            ),
          ),
        );

        expect(find.text('Classic Push-Up'), findsOneWidget);
        expect(find.text('Chest'), findsOneWidget);
        expect(find.text('Body Only'), findsOneWidget);
        expect(find.text('Beginner'), findsOneWidget);
        expect(
          find.text('Build upper-body pushing strength anywhere.'),
          findsOneWidget,
        );
        expect(find.text('MY GYM'), findsOneWidget);
        // Defaults to poster still when autoPlayAnimation is false.
        expect(find.text('IMG:https://mock/female_poster.jpg'), findsOneWidget);

        await tester.tap(find.text('Classic Push-Up'));
        await tester.pumpAndSettle();
        expect(tapped, isTrue);
      },
    );
  });

  group('WorkoutPlanBuilderView', () {
    testWidgets(
      'generates a workout plan, renders unlocked exercises, and handles locked days',
      (tester) async {
        var upgradeTapped = false;
        Exercise? tappedExercise;

        final client = ExerciseDeckClient(
          apiKey: 'ed_test',
          httpClient: MockClient((request) async {
            expect(request.url.path, '/v1/plans/recommend');
            return http.Response(
              jsonEncode({
                'language': 'en',
                'tierAccess': {
                  'tier': 'free',
                  'hydratedDays': 1,
                  'totalDays': 2,
                  'lockedDays': 1,
                  'upgradeMessage':
                      'Upgrade to Starter to unlock all workout days.',
                },
                'plan': {
                  'slug': 'upper-lower-hypertrophy-4d',
                  'title': 'Upper / Lower Hypertrophy',
                  'summary': 'Structured 4-day muscle gain plan.',
                  'goal': 'muscle_gain',
                  'goalLabel': 'Muscle Gain',
                  'level': 'intermediate',
                  'levelLabel': 'Intermediate',
                  'weeks': 8,
                  'daysPerWeek': 2,
                  'estimatedMinutesPerSession': 45,
                  'equipmentPreset': 'full_gym',
                  'equipmentUsed': ['body only'],
                  'progressionRule': 'Add weight when top reps are achieved.',
                  'weeklyVolumeByMuscle': [
                    {'muscle': 'chest', 'label': 'Chest', 'sets': 12},
                  ],
                  'schedule': [
                    {
                      'day': 1,
                      'name': 'Upper A',
                      'focusMuscles': [
                        {'id': 'chest', 'label': 'Chest'},
                      ],
                      'estimatedMinutes': 45,
                      'exerciseCount': 1,
                      'locked': false,
                      'warmup': [
                        {
                          'order': 1,
                          'durationSeconds': 40,
                          'exercise': _buildTestExercise().toJson(),
                        },
                      ],
                      'exercises': [
                        {
                          'order': 1,
                          'role': 'compound_primary',
                          'roleLabel': 'Primary Compound',
                          'sets': 4,
                          'reps': '8-10',
                          'restSeconds': 90,
                          'rpe': 8.0,
                          'tempo': '2-0-1-0',
                          'adapted': false,
                          'exercise': _buildTestExercise().toJson(),
                        },
                      ],
                    },
                    {
                      'day': 2,
                      'name': 'Lower A',
                      'focusMuscles': [
                        {'id': 'glutes', 'label': 'Glutes'},
                      ],
                      'estimatedMinutes': 45,
                      'exerciseCount': 2,
                      'locked': true,
                      'upgradeRequired': true,
                      'previewExerciseNames': ['Goblet Squat', 'Hip Thrust'],
                    },
                  ],
                },
              }),
              200,
            );
          }),
        );

        await tester.pumpWidget(
          MaterialApp(
            home: Scaffold(
              body: WorkoutPlanBuilderView(
                client: client,
                brandLogo: const Text('FITPRO'),
                onExerciseTap: (ex) => tappedExercise = ex,
                onUpgradeTap: () => upgradeTapped = true,
                imageBuilder: _mockImageBuilder,
              ),
            ),
          ),
        );

        // Tap Generate Workout Plan.
        await tester.tap(find.text('Generate Workout Plan'));
        await tester.pumpAndSettle();

        await tester.scrollUntilVisible(
          find.text('Upper / Lower Hypertrophy'),
          200,
          scrollable: find.byType(Scrollable).first,
        );
        expect(find.text('Upper / Lower Hypertrophy'), findsOneWidget);
        await tester.scrollUntilVisible(
          find.text('Chest: 12'),
          200,
          scrollable: find.byType(Scrollable).first,
        );
        expect(find.text('Chest: 12'), findsOneWidget);

        // Scroll to the main workout exercise card.
        final mainExerciseTitle = find.text('Classic Push-Up').last;
        await tester.ensureVisible(mainExerciseTitle);
        await tester.pumpAndSettle();
        expect(find.text('4 × 8-10'), findsOneWidget);
        expect(find.text('Rest 90s'), findsOneWidget);
        expect(find.text('FITPRO'), findsOneWidget);

        await tester.tap(mainExerciseTitle);
        await tester.pumpAndSettle();
        expect(tappedExercise?.id, 'chest__classic_push_up');

        // Scroll back up to Day 2 chip and tap it.
        final day2Chip = find.text('Day 2: Lower A');
        await tester.ensureVisible(day2Chip);
        await tester.pumpAndSettle();
        await tester.tap(day2Chip);
        await tester.pumpAndSettle();

        // Scroll down to locked card and verify upgrade callback.
        final unlockButton = find.text('Unlock All Days');
        await tester.ensureVisible(unlockButton);
        await tester.pumpAndSettle();
        expect(find.text('Goblet Squat'), findsOneWidget);
        expect(find.text('Hip Thrust'), findsOneWidget);

        await tester.tap(unlockButton);
        await tester.pumpAndSettle();
        expect(upgradeTapped, isTrue);
      },
    );

    testWidgets('shows error banner with upgrade CTA on quota exceeded error',
        (tester) async {
      var upgradeTapped = false;
      final client = ExerciseDeckClient(
        apiKey: 'ed_free',
        httpClient: MockClient(
          (_) async => http.Response(
            jsonEncode({
              'error': {
                'code': 'MONTHLY_QUOTA_EXCEEDED',
                'message': 'Monthly quota of 500 requests reached.',
              },
            }),
            429,
          ),
        ),
      );

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: WorkoutPlanBuilderView(
              client: client,
              onUpgradeTap: () => upgradeTapped = true,
            ),
          ),
        ),
      );

      await tester.tap(find.text('Generate Workout Plan'));
      await tester.pumpAndSettle();

      await tester.scrollUntilVisible(
        find.text('Upgrade Plan'),
        200,
        scrollable: find.byType(Scrollable).first,
      );
      expect(find.text('MONTHLY_QUOTA_EXCEEDED'), findsOneWidget);

      await tester.tap(find.text('Upgrade Plan'));
      await tester.pumpAndSettle();
      expect(upgradeTapped, isTrue);
    });
  });
}
