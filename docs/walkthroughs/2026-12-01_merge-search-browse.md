# Merge development into browse

- **Date:** 2026-12-01
- **Summary:** Integrated search alongside browse, preserving both routes, home navigation destinations, and feature implementations.
- **Files changed:** Merge resolutions in `docs/01-project-overview.md`, `docs/09-network-layer.md`, `docs/walkthroughs/README.md`, `lib/core/routing/app_router.dart`, `lib/features/home/presentation/screens/home_screen.dart`, `test/widget_test.dart`, and the retained browse files; incoming search files and documentation are included in the merge.
- **API changes:** Search and browse use the existing list endpoint; both are recorded in `docs/09-network-layer.md`.
- **Widgets:** No shared widgets changed.
- **DI:** Regenerated `service_locator.config.dart` with registrations for both features.
- **Routing:** Search and browse routes both resolve; home navigation indexes 1 and 2 open search and browse respectively.
- **Localization:** No localization changes.
- **Platform impact:** Dart only.
- **Code generation:** Ran build_runner; the installed version reports that `--delete-conflicting-outputs` is ignored.
- **Testing:** Dart format check, Flutter analysis, and all 37 Flutter tests passed. Analysis reported four informational browse lints. Coverage was not measured.
- **Known limitations / follow-ups:** Complete the merge commit manually.
