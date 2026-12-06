# Job Tracker (Bewerbungs-Tracker)

An offline-first Flutter app for keeping track of your job applications: add applications, move them through the hiring pipeline, get reminded to follow up, and see how your search is going. The UI is localized in **German, English and Arabic** and follows the device language.

<p align="center">
  <img src="docs/screenshots/list.png" width="240" alt="Application list" />
  <img src="docs/screenshots/form.png" width="240" alt="Add application" />
  <img src="docs/screenshots/stats.png" width="240" alt="Statistics" />
</p>

## Features

- **Track applications**: company, position, notes and application date.
- **Status pipeline**: `Applied → Interview → Offer / Rejected`, changed from the popup menu on each list item.
- **Follow-up reminders**: pick a follow-up date and get a local notification at that time. Changing or deleting the application updates or cancels the reminder.
- **Statistics**: total applications, response rate, applications per week (last 8 weeks) and a breakdown by status, drawn with `fl_chart`.
- **Swipe to delete** on list items.
- **Offline-first with optional cloud sync**: all data lives in a local SQLite database. If a Supabase project is configured, changes sync in the background; otherwise the app works fully offline.
- **Light and dark theme** (Material 3, indigo seed color).
- **Localization**: `de`, `en`, `ar` (including RTL).

## Architecture

The project follows a feature-first Clean Architecture with three layers per feature:

```
lib/
├── main.dart / main_dev.dart / main_staging.dart / main_prod.dart   # flavor entry points
├── bootstrap.dart            # DI setup, sync start, runApp
├── app.dart                  # MaterialApp.router, theming, l10n, BlocProvider
├── core/
│   ├── config/               # FlavorConfig (dev / staging / prod, Supabase settings)
│   ├── database/             # Drift database + connection
│   ├── di/                   # get_it composition root
│   ├── result/               # Result<T> (Ok / Err) and failure types
│   ├── router/               # go_router configuration
│   └── sync/                 # SyncService (start, after writes, on reconnect)
├── features/applications/
│   ├── domain/               # entities, repository + scheduler interfaces, use cases
│   ├── data/                 # Drift repository, remote data sources, reminders, mappers
│   └── presentation/         # ApplicationsCubit, pages (list, form, stats)
└── l10n/                     # ARB files and generated localizations
```

Key design decisions:

- **State management**: `flutter_bloc` (a single `ApplicationsCubit` with `Loading / Empty / Loaded / Error` states).
- **Dependency injection**: `get_it`, configured per flavor in `core/di/injection.dart`.
- **Navigation**: `go_router` with routes `/`, `/form` (create or edit) and `/stats`.
- **Local source of truth**: Drift (SQLite). The UI only reads from the local database via streams.
- **Sync strategy**: rows are flagged `synced = false` on every local change and pushed by `SyncService`. Conflicts are resolved with **last-write-wins** on `updatedAt`. Deletions are soft deletes (tombstones) so they can be synced too. Sync runs on app start, after every local write, and when connectivity returns.
- **Decorator for reminders**: `ReminderApplicationRepository` wraps the Drift repository so notifications stay in step with saves and deletes, without the Cubit or database knowing about notifications. A notification failure never makes saving fail.
- **Error handling**: repositories return `Result<T>` instead of throwing.

## Tech stack

| Area | Package |
| --- | --- |
| State management | `flutter_bloc`, `equatable` |
| Navigation | `go_router` |
| Dependency injection | `get_it` |
| Local database | `drift`, `path_provider`, `path` |
| Backend (optional) | `supabase_flutter` |
| Connectivity | `connectivity_plus` |
| Notifications | `flutter_local_notifications`, `timezone` |
| Charts | `fl_chart` |
| Localization | `flutter_localizations`, `intl` |
| IDs | `uuid` |
| Testing | `flutter_test`, `bloc_test`, `mocktail` |

## Getting started

### Prerequisites

- Flutter SDK (stable channel, Dart 3 with sealed classes and `interface class`)
- Android Studio / Xcode, or a connected device or emulator

### Install and run

```bash
git clone <your-repo-url>
cd job_tracker
flutter pub get

# generate Drift and localization code (if not already generated)
dart run build_runner build --delete-conflicting-outputs
flutter gen-l10n

# run (defaults to the dev flavor, offline mode)
flutter run
```

### Flavors

Each flavor has its own entry point:

```bash
flutter run -t lib/main_dev.dart
flutter run -t lib/main_staging.dart
flutter run -t lib/main_prod.dart
```

`lib/main.dart` is the default for `flutter run` and starts the dev flavor.

### Enabling cloud sync (optional)

Backend settings are passed with `--dart-define`, so no keys are stored in the repository:

```bash
flutter run -t lib/main_dev.dart \
  --dart-define=SUPABASE_URL=https://<your-project>.supabase.co \
  --dart-define=SUPABASE_ANON_KEY=<your-anon-key>
```

When both values are set, the app signs in **anonymously** to Supabase and syncs the `applications` table. Without them, a no-op in-memory remote is used and everything stays on the device.

The `applications` table must match the columns the app reads and writes:

| Column | Type | Notes |
| --- | --- | --- |
| `id` | text / uuid (primary key) | |
| `company` | text | |
| `position` | text | |
| `status` | int | index of `ApplicationStatus` (0 applied, 1 interview, 2 offer, 3 rejected) |
| `applied_at` | timestamptz | |
| `notes` | text | |
| `follow_up_at` | timestamptz, nullable | |
| `updated_at` | timestamptz | used for last-write-wins |
| `deleted` | boolean | soft-delete flag |

Enable Anonymous sign-ins in your Supabase auth settings and add row level security policies so each user only sees their own rows.

## Testing

```bash
# unit and widget tests
flutter test

# golden tests (tagged, run separately)
flutter test --tags golden

# update golden files
flutter test --tags golden --update-goldens
```

The test suite covers:

| Area | Tests |
| --- | --- |
| Domain | `change_status`, `compute_stats`, `applications_per_week` |
| Data | Drift repository (including sync behavior), reminder repository decorator |
| Core | `SyncService` |
| Presentation | `ApplicationsCubit`, `ApplicationsPage` widget tests |
| Golden | list screen snapshots per locale |

## Localization

Strings live in `lib/l10n/app_en.arb`, `app_de.arb` and `app_ar.arb`. To add a language, create `app_<code>.arb` with the same keys and run `flutter gen-l10n`.

## Notifications

Reminders use `flutter_local_notifications` and are scheduled at the exact follow-up time (Android: inexact scheduling while idle, so delivery may be delayed slightly by the OS). On Android 13+ the app asks for the notification permission on first launch.

## Roadmap ideas

- Edit status via drag and drop between pipeline columns
- Search and filter on the list
- Export applications as CSV
- Real user accounts instead of anonymous sign-in

## License

Add your license here (for example MIT).