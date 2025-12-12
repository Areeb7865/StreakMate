# Changelog

## [1.0.0] - 2025-12-12

### Added
- **Project Scaffold**: Initialized Flutter project `streakmate` with Riverpod, Hive, and other core dependencies.
- **Data Models**: Created `Task`, `Subject`, `StudySession`, and `Habit` Hive models with TypeAdapters.
- **Offline Storage**: Implemented `DbService` for encrypted local storage and session persistence using `hive` and `flutter_secure_storage`.
- **Timer Feature**: Added Pomodoro-style timer (25/5 min) that saves `StudySession` records to local DB upon completion.
- **Tasks Feature**: Implemented `TasksScreen` for creating, listing, toggling, and deleting tasks.
- **Native Bridge**: Added platform channel integration (`NativeBridge.kt` and `native_bridge.dart`) for Android Foreground Service and Usage Stats (stubbed).
- **Cloud Function**: Created Firebase Cloud Function `weeklyReport` (Node.js/TypeScript) to generate AI summaries using OpenAI.
- **Testing**: Added unit tests for models and integration tests for database logic.

### Notes
- Native Android features require running on a real device or emulator.
- Cloud functions require Firebase Emulator or deployment.
