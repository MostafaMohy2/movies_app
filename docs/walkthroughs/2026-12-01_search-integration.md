# Search integration

Date: 2026-12-01

Search is connected to Home navigation and movie details, with paginated results, loading and retry states, and injectable dependencies.

Files changed: search presentation, domain and data files; Home screen; DI generated configuration; search tests; project overview and network documentation; this walkthrough and index.

API: existing list_movies.json endpoint, documented in docs/09-network-layer.md. Widgets: feature-local search shimmer; no shared catalogue changes. DI: SearchCubit, SearchMoviesUseCase and SearchRepositoryImpl; injectable generation required. Routing: existing search and movie-details routes, passing the movie ID. Localization: existing strings reused; no new keys. Platform impact: Dart only. Code generation: build_runner for DI. Testing: search Cubit tests, format, analysis and Flutter tests; 36 tests passed; overall line coverage 26.5%, below the 70% target. Known limitations: pagination uses the existing 20-item page-size convention.

