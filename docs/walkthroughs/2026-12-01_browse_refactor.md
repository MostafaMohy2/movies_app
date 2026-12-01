# Browse architecture refactor

**Date:** 2026-12-01

Browse now uses feature-scoped Retrofit, a repository interface, safeCall and an injectable use case. Its BaseCubit manages pagination and movie navigation; the page supports localized genres, retry, shimmer and back navigation.

**Files changed:** browse data, domain and presentation files; home screen navigation; English and Arabic ARB and generated localizations; generated DI; browse Cubit test; network and browse documentation.

**API changes:** `GET list_movies.json` documented in `docs/09-network-layer.md`. **Widgets:** no shared widget changed. **DI:** browse data source, repository, use case and Cubit registered; configuration regenerated. **Routing:** home index 2 opens browse; cards open movie details. **Localization:** browse and genre keys added in both locales. **Platform impact:** Dart only. **Code generation:** build_runner and gen-l10n run. **Testing:** browse pagination regression and full Flutter test suite; formatter and analyzer. **Limitations:** search routing depends on the existing search route implementation.
