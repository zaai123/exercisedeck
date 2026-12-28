# ExerciseDeck for Flutter

[![pub package](https://img.shields.io/pub/v/exercisedeck.svg)](https://pub.dev/packages/exercisedeck)
[![License: MIT](https://img.shields.io/badge/license-MIT-blue.svg)](https://opensource.org/licenses/MIT)
[![Platforms](https://img.shields.io/badge/platforms-Android%20%7C%20iOS%20%7C%20Web%20%7C%20macOS%20%7C%20Windows%20%7C%20Linux-4F46E5.svg)](https://exercisedeck.com)

The official pure-Flutter SDK and drop-in UI widget suite for the [**ExerciseDeck API**](https://exercisedeck.com) — the commercial 2D illustrated Exercise Database, HD Animation, and Personalized Workout Plan API built for modern fitness apps.

Ship a polished workout experience in minutes instead of spending months commissioning animators and curating coaching data:

- **1,000+ Exercises & 1,400+ Consistent HD Loops** — Matching illustrated **Male & Female** characters in `1280x720` looping WebP & MP4 plus Start, End, and Poster stills.
- **6 Built-In Languages** — Native server-side localization for English (`en`), Spanish (`es`), French (`fr`), German (`de`), Portuguese (`pt`), and Italian (`it`).
- **Personalized Workout Plan Engine** — 18 curated programs plus `POST /v1/plans/recommend` to turn user onboarding answers (goal, level, equipment, days/week, injuries) into hydrated multi-day workout schedules.
- **Ready-to-Use Flutter Widgets** — Drop in `ExerciseAnimationPlayer`, `ExerciseCard`, and `WorkoutPlanBuilderView` with Male/Female switching, Start/End frame inspection, automatic media fallbacks, and brand logo overlay support.
- **100% Pure Flutter (All 6 Platforms)** — Zero native plugin headaches. Works out of the box on Android, iOS, Web, macOS, Windows, and Linux.

👉 **[Get your Free API Key in 30 seconds at exercisedeck.com](https://exercisedeck.com)** (no credit card required).

---

## Live Animations & Flutter Widgets

### Consistent Male & Female Looping Animations

Every exercise in ExerciseDeck includes matching illustrated **Female & Male** looping animations (`animationWebp` + `animationMp4`) alongside Start, End, and Poster stills:

| Female Variant | Male Variant |
| :---: | :---: |
| ![Female Classic Push-Up Animation](https://raw.githubusercontent.com/zaai123/exercisedeck/main/doc/assets/female_classic_push_up.webp) | ![Male Classic Push-Up Animation](https://raw.githubusercontent.com/zaai123/exercisedeck/main/doc/assets/male_classic_push_up.webp) |
| **Classic Push-Up** — Female | **Classic Push-Up** — Male |
| ![Female Dumbbell Squat Animation](https://raw.githubusercontent.com/zaai123/exercisedeck/main/doc/assets/female_dumbbell_squat.webp) | ![Male Dumbbell Squat Animation](https://raw.githubusercontent.com/zaai123/exercisedeck/main/doc/assets/male_dumbbell_squat.webp) |
| **Dumbbell Squat** — Female | **Dumbbell Squat** — Male |

### `ExerciseCard` & `ExerciseAnimationPlayer`

Built-in Male/Female character toggle, Play/Pause + Start/End frame inspection, optional brand logo overlay, and 6-language localized coaching metadata (English & Spanish shown below):

![ExerciseCard and ExerciseAnimationPlayer Showcase](https://raw.githubusercontent.com/zaai123/exercisedeck/main/doc/assets/exercise_cards_showcase.png)

### `WorkoutPlanBuilderView` (`POST /v1/plans/recommend`)

Drop-in onboarding form that generates hydrated multi-day workout splits with sets, reps, rest timers, RPE, tempo, weekly muscle volume, and tier-locked day previews:

![WorkoutPlanBuilderView Onboarding and Generated Schedule](https://raw.githubusercontent.com/zaai123/exercisedeck/main/doc/assets/workout_plan_builder.png)

---

## Installation

```sh
flutter pub add exercisedeck
```

Or add it directly to `pubspec.yaml`:

```yaml
dependencies:
  exercisedeck: ^1.0.0
```

---

## Quick Start

### 1. Create a Client and Search Exercises (with 6-Language Support)

```dart
import 'package:exercisedeck/exercisedeck.dart';

final client = ExerciseDeckClient(
  apiKey: 'ed_live_your_api_key', // Get yours at https://exercisedeck.com
  defaultLanguage: ExerciseLanguage.en,
);

// Search & filter exercises in Spanish
final page = await client.listExercises(
  muscles: ['chest', 'triceps'],
  equipment: ['dumbbell', 'body only'],
  difficulty: ExerciseDifficulty.beginner,
  language: ExerciseLanguage.es,
  limit: 10,
);

for (final exercise in page.exercises) {
  print('${exercise.name} (${exercise.muscles.displayLabel})');
  print('Female WebP: ${exercise.media.female?.animationWebp}');
  print('Male WebP:   ${exercise.media.male?.animationWebp}');
}
```

### 2. Drop In Ready-to-Use Flutter Widgets

#### `ExerciseAnimationPlayer`

Plays ExerciseDeck's looping HD WebP animations across all 6 platforms, with built-in **Male / Female switching**, **Start / End / Poster frame fallback**, and an optional **brand logo overlay** for white-label fitness apps:

```dart
ExerciseAnimationPlayer.fromExercise(
  exercise: exercise,
  initialVariant: MediaVariant.female,
  autoPlay: true,
  brandLogo: Image.asset('assets/your_logo.png', height: 24),
  brandLogoAlignment: Alignment.topRight,
  onVariantChanged: (variant) {
    // Persist the user's preferred character variant
  },
)
```

> Want native MP4 playback via `video_player` or `media_kit`, or offline caching via `cached_network_image` (Pro & Business tiers)? Pass `videoBuilder` or `imageBuilder` to customize rendering while keeping all player controls and overlays.

#### `ExerciseCard`

Material 3 exercise card combining `ExerciseAnimationPlayer`, localized title, primary muscle, equipment, difficulty badge, and coaching overview:

```dart
ExerciseCard(
  exercise: exercise,
  brandLogo: const Text('YOUR GYM'),
  onTap: () => Navigator.pushNamed(context, '/exercise', arguments: exercise),
)
```

#### `WorkoutPlanBuilderView`

Turn onboarding preferences directly into a multi-day workout schedule powered by `POST /v1/plans/recommend` — complete with warm-ups, sets, reps, rest timers, RPE, tempo, weekly muscle volume, and built-in handling for tier-locked days:

```dart
WorkoutPlanBuilderView(
  client: client,
  brandLogo: Image.asset('assets/your_logo.png', height: 20),
  onExerciseTap: (exercise) {
    // Open your exercise detail screen
  },
  onUpgradeTap: () {
    // Launch https://exercisedeck.com/#pricing
  },
)
```

---

## Full API Coverage

| Method | Endpoint | Description |
| :--- | :--- | :--- |
| `client.listExercises(...)` | `GET /v1/exercises` | Full-text search, multi-facet filtering, sorting, and pagination |
| `client.getExercise(idOrSlug)` | `GET /v1/exercises/{idOrSlug}` | Single exercise detail with full coaching cues & signed media |
| `client.getExercisesBatch(ids)` | `POST /v1/exercises/batch` | Hydrate saved workouts or favorites in one batch request |
| `client.getRandomExercises(...)` | `GET /v1/exercises/random` | Random workout generators and daily movement challenges |
| `client.getLanguages()` | `GET /v1/languages` | All 6 supported languages (`en`, `es`, `fr`, `de`, `pt`, `it`) |
| `client.getMuscles()` | `GET /v1/muscles` | All 17 primary muscle groups with localized names & counts |
| `client.getEquipment()` | `GET /v1/equipment` | Equipment types with localized names & counts |
| `client.getCategories()` | `GET /v1/categories` | Exercise categories with localized names & counts |
| `client.getStats()` | `GET /v1/stats` | Catalog totals and active subscription tier capabilities |
| `client.getAccountUsage()` | `GET /v1/account/usage` | Live monthly quota, rate limits, and media hit usage |
| `client.getPlansMeta()` | `GET /v1/plans/meta` | Supported workout goals, levels, equipment presets, and tier limits |
| `client.listPlans(...)` | `GET /v1/plans` | Browse & filter 18 curated workout plan blueprints |
| `client.getPlan(slug, ...)` | `GET /v1/plans/{slug}` | Fetch a curated plan with live equipment & duration adaptation |
| `client.recommendPlan(req)` | `POST /v1/plans/recommend` | Generate personalized multi-day plans from onboarding inputs |
| `client.getHealth()` | `GET /health` | Unauthenticated API health and catalog count check |

---

## Generating Personalized Workout Plans Programmatically

```dart
final response = await client.recommendPlan(
  const WorkoutPlanRequest(
    goal: WorkoutGoal.gluteFocus,
    level: ExerciseDifficulty.intermediate,
    daysPerWeek: 4,
    durationMinutes: 45,
    equipment: ['dumbbell', 'body only'],
    focusMuscles: ['glutes', 'abdominals'],
    excludeMuscles: ['lower_back'],
    language: ExerciseLanguage.en,
    gender: ExerciseGender.both,
  ),
);

print(response.plan.title);
for (final day in response.plan.schedule) {
  if (day.locked) {
    print('Day ${day.day} locked: ${day.previewExerciseNames.join(', ')}');
  } else {
    print('Day ${day.day} (${day.name}): ${day.exercises.length} exercises');
  }
}
```

---

## Typed Exception Handling & Rate/Quota Monitoring

Every error returned by the ExerciseDeck API maps to a dedicated exception subclass so your app can gracefully retry, notify the user, or prompt an upgrade:

```dart
try {
  final result = await client.listExercises(limit: 20);
  print('Remaining monthly quota: ${client.lastQuota?.remaining}');
} on ExerciseDeckAuthException {
  // HTTP 401: Missing or invalid API key
} on ExerciseDeckRateLimitException catch (e) {
  // HTTP 429: Per-minute burst limit reached — wait e.retryAfterSeconds
} on ExerciseDeckQuotaExceededException catch (e) {
  // HTTP 429: Monthly quota exhausted — upgrade at e.upgradeUrl
} on ExerciseDeckTierLimitException catch (e) {
  // HTTP 403 distinct exercise cap or HTTP 400 tier page/batch limit
} on ExerciseDeckNotFoundException {
  // HTTP 404: Exercise or plan slug not found
} on ExerciseDeckValidationException {
  // HTTP 400: Invalid parameter values
} on ExerciseDeckNetworkException {
  // Connectivity, timeout, or JSON parsing failure
}
```

---

## ExerciseDeck Plans — Start Free, Scale to Production

Prototype for free right away, then upgrade to clean unwatermarked 720p HD loops, multi-day workout plan hydration, and offline caching as your Flutter app grows:

| Plan | Price | Monthly Requests | Media Quality | Hydrated Plan Days | Offline Caching |
| :--- | :--- | :--- | :--- | :--- | :--- |
| **Free Prototype** | Free | 500 / mo | 360p (watermarked) | Day 1 preview | — |
| **Starter** | $19 / mo | 5,000 / mo | **720p HD Clean** | Up to 4 days | — |
| **Pro** | $49 / mo | 50,000 / mo | **720p HD Clean** | Up to 6 days | **Included** |
| **Business** | $149 / mo | 500,000 / mo | **720p HD Clean** | All 7 days | **Included** |

- 🌐 **Sign up & get your instant API key**: [https://exercisedeck.com](https://exercisedeck.com)
- 📚 **Interactive API Docs & Live Playground**: [https://api.exercisedeck.com/docs](https://api.exercisedeck.com/docs)
- 💻 **GitHub Repository & Issues**: [https://github.com/zaai123/exercisedeck](https://github.com/zaai123/exercisedeck)

---

## License

MIT — see the `LICENSE` file in the package root for details.
