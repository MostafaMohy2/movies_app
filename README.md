# Movies App (`movies_app`)

A cross-platform Flutter movie discovery application built with feature-first Clean Architecture, `BaseCubit` state management, Firebase Authentication & Cloud Firestore, and English/Arabic (`en` / `ar`) localization with full RTL support.

## Features

- **Onboarding & Authentication**: Multi-step onboarding flow, email/password sign-in and registration, Google Sign-In, password reset, and avatar selection (`auth`, `onboarding`).
- **Home**: Curated "Available Now" carousel and genre-grouped movie sections with quick navigation to full genre lists (`home`).
- **Browse**: Genre filter tabs with paginated movie discovery and infinite scroll (`browse`).
- **Search**: Debounced movie search with paginated results (`search`).
- **Movie Details**: Hero poster, rating/runtime/likes stats, screenshots, cast, genres, similar movie recommendations, automatic history tracking, and watchlist bookmarking (`movie_details`).
- **Profile**: User profile header with Watch List and History counters, tabbed Watch List & History grids, profile editing (name, phone, avatar, password reset, account deletion), and sign-out (`profile`).
- **Localization & Theme**: Dark-first Material 3 theme (`AppTheme.darkTheme`) with `en` (LTR) and `ar` (RTL) support via `flutter_localizations` + `gen-l10n`.

## Tech Stack

| Concern | Implementation |
| :--- | :--- |
| Framework | Flutter (Dart `^3.12.2`) |
| State Management | `flutter_bloc` (`BaseCubit<T, A, NE>`) |
| Dependency Injection | `get_it` (`sl`) + `injectable` |
| Networking | `dio` + `retrofit` + `ApiResult` / `safeCall` |
| Backend / Auth | `firebase_core`, `firebase_auth`, `google_sign_in`, `cloud_firestore` |
| UI & Responsiveness | `flutter_screenutil`, `google_fonts`, `cached_network_image`, `flutter_svg` |
| Localization | `flutter_localizations`, `intl` (`lib/core/l10n/*.arb`) |
| Testing | `flutter_test`, `bloc_test`, `mocktail` |

## Project Structure

```text
lib/
├── main.dart                     # App entrypoint (MoviesApp, ScreenUtilInit, initServiceLocator)
├── firebase_options.dart         # Generated FlutterFire configuration
├── core/
│   ├── base/                     # BaseCubit<T, A, NE>
│   ├── common_ui/                # Shared UI primitives (MovieCard, AppButton, inputs, etc.)
│   ├── config/                   # App-level configuration & locale Cubit
│   ├── di/                       # Service locator (sl), DiModule, service_locator.config.dart
│   ├── entities/                 # Shared domain entities (MovieEntity)
│   ├── l10n/                     # ARB localization sources & generated AppLocalizations
│   ├── network/                  # ApiResult, Resources, Errors, ErrorParser, safeCall
│   ├── routing/                  # Routes & AppRouter
│   ├── theme/                    # AppColors, AppTypography, AppTheme
│   └── utils/                    # Validators, dialogs, extensions
└── features/
    ├── auth/
    ├── browse/
    ├── home/
    ├── movie_details/
    ├── onboarding/
    └── profile/
```

## Getting Started

### Prerequisites

- Flutter SDK (with Dart `^3.12.2`)
- Firebase project configuration (`android/app/google-services.json`, `lib/firebase_options.dart`)

### Setup & Run

```bash
# 1. Install dependencies & generate localizations
flutter pub get

# 2. (If you modify @injectable or @RestApi classes) Regenerate DI / Retrofit code
dart run build_runner build --delete-conflicting-outputs

# 3. (If you modify ARB files) Regenerate localizations
flutter gen-l10n

# 4. Run the app
flutter run
```

## Demo Video


https://github.com/user-attachments/assets/f5fa1ba4-0ae8-4b96-a985-64792e03b1cd


## Verification

```bash
# Check formatting
dart format --output=none --set-exit-if-changed lib/ test/

# Run static analysis
flutter analyze --no-fatal-infos

# Run unit and widget tests
flutter test
```
