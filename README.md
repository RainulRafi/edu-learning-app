# Edu Learning

A Flutter app for students who learn on weak or unstable internet connections.
It keeps courses and lessons readable offline, and does not lose progress.

## Features

- Sign in with automatic session renewal
- My courses with completion percentage
- Lesson list with a "Continue" button for the next unfinished lesson
- Previously opened courses and text lessons work offline
- "Mark as completed" works offline and syncs later
- Clear offline, "waiting to sync", error and retry states

## Technology

| Area | Choice |
|---|---|
| Framework | Flutter 3.47.4 (Dart 3.13.3) |
| State management | Riverpod |
| Networking | Dio |
| Routing | go_router |
| Sign-in tokens | flutter_secure_storage |
| Offline data | shared_preferences |
| Connectivity | connectivity_plus |
| CI | GitHub Actions: format check, analyze, test |

## Architecture

```
lib/
  core/
    network/   API client, token refresh, error messages
    storage/   secure tokens, offline store
    router/    routes and sign-in redirect
    theme/
  features/
    auth/      data/  presentation/
    courses/   data/  presentation/
```

Screens read state from Riverpod providers. Providers use repositories.
Repositories decide whether data comes from the phone or the server.

## Run

```
flutter pub get
flutter run
```

To use another server: `flutter run --dart-define=API_BASE_URL=<url>`

## Test

```
flutter analyze
flutter test
```

## Known limitations

- Student role only
- No video or audio player, so those lessons cannot be played
- Notes, bookmarks, quizzes, payments and chat are not included
- Course percentages can be out of date while offline
- A course must be opened once online before it works offline
- Cached course data is not encrypted (sign-in tokens are)