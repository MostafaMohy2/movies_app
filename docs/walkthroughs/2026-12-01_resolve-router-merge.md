# Router merge resolution

- Date: 2026-12-01
- Summary: Preserved the search and browse routes alongside the routes from development when resolving the router merge conflict.
- Files changed: `lib/core/routing/app_router.dart`, `docs/01-project-overview.md`, this walkthrough, and `docs/walkthroughs/README.md`.
- API changes: None; network documentation unchanged.
- Widgets: No widgets changed; shared UI catalogue unchanged.
- DI: No registrations changed.
- Routing: Retained onboarding, authentication, home, genre movies, movie details, search, and browse routes and their existing arguments.
- Localization: No changes.
- Platform impact: Dart routing only.
- Code generation: None.
- Testing: Format, analysis, and tests were attempted but did not produce output in this environment.
- Known limitations: Profile routes remain declared but unhandled. The broader merge requires verification.
