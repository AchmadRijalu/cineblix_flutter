# Cineblix

Movie and TV show catalog app built with Flutter, powered by [TMDB](https://www.themoviedb.org/).
Final project for Dicoding's **Menjadi Flutter Developer Expert** course.

## Features

- Browse movies and TV shows: now playing, popular, top rated, on the air
- Movie and TV detail with recommendations
- TV seasons and episodes
- "See more" lists per category
- Search movies and TV shows (stale requests cancelled via `restartable()`)
- Watchlist stored locally with SQLite
- Light and dark theme

## Course Criteria

| Criteria | Implementation |
|---|---|
| Modularization | App split into feature packages under `modules/` |
| Clean Architecture | Each feature has `data`, `domain`, `presentation` layers |
| State management | BLoC (`flutter_bloc`) |
| Dependency injection | `get_it`, one `injection.dart` per module |
| SSL pinning | Dio trusts only the bundled Amazon Root CA 1 certificate |
| CI | Codemagic: analyze, test, build APK on push/PR to `main` |
| Firebase | Crashlytics (fatal + async errors) and Analytics (screen tracking) |
| Testing | Unit, bloc, widget and integration tests |

## Architecture

```
lib/                  App shell: main, composition root (injection), navigation
modules/
  core/               Network (Dio), errors, styles, shared widgets, utils
  home/               Home page
  detail_movie/       Movie detail
  tv_detail/          TV show detail
  season/             TV season and episodes
  see_more/           Category lists
  search/             Search
  watchlist/          Local watchlist (sqflite)
  about/              About page
  test_support/       Shared test fakes (dev only)
```

Each feature module follows the dependency rule:

```
presentation (Page, Bloc) ──► domain (Entity, UseCase, Repository) ◄── data (Model, DataSource, RepositoryImpl)
```

- Errors cross layers as `Either<Failure, T>` (`fpdart`).
- Feature modules don't import each other's pages; navigation callbacks are wired in `lib/navigation.dart`.

More detail in [docs/ARCHITECTURE.md](docs/ARCHITECTURE.md).

## Tech Stack

Flutter 3.41 · Dart 3.11 · flutter_bloc · get_it · dio · fpdart · equatable · sqflite · google_fonts · Firebase Crashlytics & Analytics

## Getting Started

### Requirements

- Flutter 3.41.x
- A TMDB v3 API key

### Setup

1. Copy the env template and add your API key:

   ```bash
   cp env.example.json env.json
   ```

   ```json
   { "TMDB_API_KEY": "your_tmdb_v3_api_key" }
   ```

   `env.json` is git-ignored.

2. Get packages for the app and every module:

   ```bash
   flutter pub get && for m in modules/*/; do (cd "$m" && flutter pub get); done
   ```

3. Run:

   ```bash
   flutter run --dart-define-from-file=env.json
   ```

### Build APK

```bash
flutter build apk --release --dart-define-from-file=env.json
```

## Testing

App tests:

```bash
flutter test
```

All module tests:

```bash
for m in modules/*/; do [ -d "$m/test" ] && (cd "$m" && flutter test); done
```

Integration test (needs a device or emulator, uses a fake Dio so no API key needed):

```bash
flutter test integration_test
```

## CI

[codemagic.yaml](codemagic.yaml) runs on every push and pull request to `main`:
get packages, `flutter analyze`, run all tests, build release APK.
`TMDB_API_KEY` comes from the `tmdb` environment group in Codemagic.

## Evidence

| Codemagic CI | Firebase Crashlytics |
|---|---|
| ![CI](Attachments/CI%20CodeMagic%20Evidence.png) | ![Crashlytics](Attachments/crashlytics-evidence.png) |

## Credits

Movie and TV data from [TMDB](https://www.themoviedb.org/). This product uses the TMDB API but is not endorsed or certified by TMDB.
