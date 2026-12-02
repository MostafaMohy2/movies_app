# Walkthrough — History-to-Watchlist Sync, Lint Cleanup & README

**Date**: 2026-12-02

## Summary

Fixed the issue where saving (bookmarking) a movie opened from the Profile History (or Watch List) tab did not update the Profile Watch List, History order, or header counters upon returning. Also surfaced bookmark toggle errors in `MovieDetailsScreen`, resolved the remaining 4 `curly_braces_in_flow_control_structures` lints in `browse`, updated `pubspec.yaml` and `docs/01-project-overview.md`, and replaced the default `README.md` with project documentation.

## Files Changed

- `lib/features/profile/presentation/profile/view/profile_states.dart` — added `RefreshProfileMoviesAction`.
- `lib/features/profile/presentation/profile/view/profile_cubit.dart` — handled `RefreshProfileMoviesAction` by reloading Watch List and History without resetting the profile header.
- `lib/features/profile/presentation/profile/widgets/profile_movies_grid.dart` — awaited `Navigator.pushNamed` to `Routes.movieDetails` and invoked `onMovieReturned`.
- `lib/features/profile/presentation/profile/view/profile_page.dart` — wired `onMovieReturned` to dispatch `RefreshProfileMoviesAction`.
- `lib/features/movie_details/presentation/cubit/movie_details_state.dart` — added `bookmarkError` and `clearBookmarkError`.
- `lib/features/movie_details/presentation/cubit/movie_details_cubit.dart` — populated `bookmarkError` on `toggleWatchList` failure.
- `lib/features/movie_details/presentation/screens/movie_details_screen.dart` — switched to `BlocConsumer` to show a `SnackBar` when `bookmarkError` is emitted.
- `lib/features/browse/data/browse_repository.dart`, `lib/features/browse/presentation/cubit/browse_cubit.dart`, `lib/features/browse/presentation/pages/browse_page.dart` — wrapped single-statement `if` bodies in braces.
- `test/features/profile/presentation/profile/view/profile_cubit_test.dart` — added test for `RefreshProfileMoviesAction`.
- `README.md`, `pubspec.yaml`, `docs/01-project-overview.md`, `docs/walkthroughs/README.md`.

## API / DI / Routing / Localization / Platform Impact

- **API changes**: None.
- **Widgets**: No new `lib/core/common_ui/` widgets; `ProfileMoviesGrid` gained an optional `onMovieReturned` callback.
- **DI**: None.
- **Routing**: None (`docs/01-project-overview.md` updated to reflect existing `Routes.profile` and `Routes.updateProfile`).
- **Localization**: None.
- **Platform impact**: None.
- **Code generation**: Not required.

## Testing

- Added `refreshProfileMoviesAction reloads watchList and history without calling getProfile` in `test/features/profile/presentation/profile/view/profile_cubit_test.dart`.
- Verified `dart format`, `flutter analyze --no-fatal-infos`, and `flutter test` after all edits.

## Known Limitations / Follow-ups

- Hardcoded English strings in `lib/features/movie_details/` (`Watch`, `Summary`, `Similar`, `Retry`, error/playback messages) remain to be localized into `app_en.arb` / `app_ar.arb`.
- `android/app/google-services.json` is currently tracked in git despite `.gitignore`; decide whether to untrack before public submission.
