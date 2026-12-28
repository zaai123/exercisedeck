/// Official Flutter SDK and ready-to-use widgets for the ExerciseDeck API.
///
/// Use [ExerciseDeckClient] to query 1,000+ illustrated exercises across 6
/// languages (`en`, `es`, `fr`, `de`, `pt`, `it`), fetch metadata, inspect
/// usage quotas, browse curated workout plans, and generate personalized
/// multi-day workout schedules via `POST /v1/plans/recommend`.
///
/// Drop [ExerciseAnimationPlayer], [ExerciseCard], and
/// [WorkoutPlanBuilderView] directly into any Flutter app on Android, iOS,
/// Web, macOS, Windows, and Linux.
///
/// @docImport 'src/client.dart';
/// @docImport 'src/widgets/exercise_animation_player.dart';
/// @docImport 'src/widgets/exercise_card.dart';
/// @docImport 'src/widgets/workout_plan_builder_view.dart';
library;

export 'src/client.dart';
export 'src/exceptions.dart';
export 'src/models/enums.dart';
export 'src/models/exercise.dart';
export 'src/models/metadata.dart';
export 'src/models/responses.dart';
export 'src/models/workout_plan.dart';
export 'src/widgets/exercise_animation_player.dart';
export 'src/widgets/exercise_card.dart';
export 'src/widgets/workout_plan_builder_view.dart';
