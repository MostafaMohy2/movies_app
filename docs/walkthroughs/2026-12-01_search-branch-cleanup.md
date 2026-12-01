# Search branch cleanup

**Date:** 2026-12-01

Restored the development startup and onboarding flow, removed the branch's browse implementation, and kept search accessible from Home with shimmer during pagination.

**Files changed:** `lib/main.dart`, `lib/features/onboarding/presentation/pages/onboarding_page.dart`, `lib/core/routing/app_router.dart`, `lib/features/search/presentation/pages/search_page.dart`, `lib/features/search/presentation/cubit/search_cubit.dart`, the three removed browse implementation files, `test/widget_test.dart`, `docs/01-project-overview.md`, `docs/09-network-layer.md`, `docs/13-feature-search.md`, and this walkthrough and its index.

**API changes:** None. The network inventory was corrected to describe the search repository.

**Widgets:** Search reuses its existing shimmer for pagination; no shared widget changed.

**DI:** No changes.

**Routing:** Startup and onboarding return to login as on development. The browse router entry was removed; Home opens search, whose app bar supports returning.

**Localization:** Existing English and Arabic search keys cover the visible text; no keys changed.

**Platform impact:** Dart only.

**Code generation:** Not required; annotations and ARB sources were unchanged.

**Testing:** See the task's verification results for formatting, analysis, and tests. No coverage measurement was added.

**Known limitations / follow-ups:** The browse route constant remains declared as on development, but is not handled by the router.
