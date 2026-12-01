# Search feature

Search is available at `Routes.search` and from the Home search navigation item. Selecting a result opens `Routes.movieDetails` with the movie ID. The page owns an injectable SearchCubit and disposes it when closed.

SearchMoviesUseCase delegates to SearchRepository, implemented by SearchRepositoryImpl using the existing `list_movies.json` endpoint. Queries are debounced; stale responses are ignored. Results load in pages on scroll, with shimmer loading for both the first and subsequent requests and a retry control on failure. Clearing the query resets results. The app bar provides back navigation, and visible search text uses English and Arabic localizations.
