# Walkthrough: Regenerate `service_locator.config.dart` for `AppConfigCubit` & `auth` DI

- **Date**: 2026-12-01
- **Summary**: Regenerated `lib/core/di/service_locator.config.dart` on `feat/movie-details` after merging `origin/development` so `AppConfigCubit` and the `auth` feature dependencies (`AuthDiModule`, `AuthRemoteDataSource`, `AuthRepository`, auth use cases, and auth cubits) are registered in GetIt, resolving the `StateError` on startup.
- **Files changed**:
  - Modified `lib/core/di/service_locator.config.dart`
  - Created `docs/walkthroughs/2026-12-01_regenerate-service-locator-config.md`
  - Modified `docs/walkthroughs/README.md`
- **API changes**: None.
- **Widgets**: No shared `lib/core/common_ui/` widgets added or modified.
- **DI**: Regenerated `lib/core/di/service_locator.config.dart` via `build_runner` to register `AppConfigCubit` (`@lazySingleton`) and `auth` feature bindings (`AuthDiModule`, `AuthFirebaseDataSourceImpl`, `AuthRepositoryImpl`, `LoginWithEmailUseCase`, `LoginWithGoogleUseCase`, `RegisterUserUseCase`, `SendPasswordResetUseCase`, `LoginCubit`, `RegisterCubit`, `ForgotPasswordCubit`).
- **Routing**: None.
- **Localization**: None.
- **Platform impact**: None.
- **Code generation**: Ran `dart run build_runner clean` and `dart run build_runner build --build-filter="lib/core/di/service_locator.config.dart"`.
- **Testing**: Verified with `dart format --output=none --set-exit-if-changed .` (95 files, 0 changed), `flutter analyze --no-fatal-infos` (no issues), and `flutter test` (34/34 tests passed).
- **Known limitations / follow-ups**: Commit and push `service_locator.config.dart` and walkthrough docs to `origin/feat/movie-details` before merging into `development`.
