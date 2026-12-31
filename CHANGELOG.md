# Changelog

All notable changes to this project will be documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.1.0/),
and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## 1.0.2

- Documented the official ExerciseDeck MCP server (`exercisedeck-mcp`) in `README.md` with setup configs for Cursor, Claude Desktop, Antigravity, Windsurf, and VS Code, all 7 MCP tools, resources, and Flutter prompts.

## 1.0.1

- Updated `README.md` animation and screenshot links to absolute GitHub raw URLs so all visuals render immediately on pub.dev.

## 1.0.0

- Initial public release of the official `exercisedeck` Flutter SDK and UI widget package supporting all 6 Flutter platforms (Android, iOS, Web, macOS, Windows, Linux).
- Added typed `ExerciseDeckClient` covering `/health`, `/v1/exercises`, `/v1/exercises/{idOrSlug}`, `/v1/exercises/batch`, `/v1/exercises/random`, `/v1/languages`, `/v1/muscles`, `/v1/equipment`, `/v1/categories`, `/v1/stats`, `/v1/account/usage`, `/v1/plans/meta`, `/v1/plans`, `/v1/plans/{slug}`, and `POST /v1/plans/recommend`.
- Added full 6-language support (`en`, `es`, `fr`, `de`, `pt`, `it`) and rate-limit/quota header inspection (`lastRateLimit`, `lastQuota`).
- Added typed exception hierarchy (`ExerciseDeckAuthException`, `ExerciseDeckRateLimitException`, `ExerciseDeckQuotaExceededException`, `ExerciseDeckTierLimitException`, `ExerciseDeckNotFoundException`, `ExerciseDeckValidationException`, `ExerciseDeckNetworkException`).
- Added ready-to-use widgets: `ExerciseAnimationPlayer`, `ExerciseCard`, and `WorkoutPlanBuilderView` with Male/Female variant switching, poster/start/end frame fallback, and optional brand logo overlay.
- Added complete example Flutter app, Dartdoc API comments, and unit + widget test suites.
