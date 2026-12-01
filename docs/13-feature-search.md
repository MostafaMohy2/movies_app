# Search feature

Search is available at `Routes.search` and from the Home search navigation item. Selecting a result opens `Routes.movieDetails` with the movie ID. The page owns an injectable SearchCubit and disposes it when closed.

SearchMoviesUseCase delegates to SearchRepository, implemented by SearchRepositoryImpl using the existing `list_movies.json` endpoint. Queries are debounced; stale responses are ignored. Results load in pages on scroll, with a shimmer for the first request and a progress indicator or retry control for subsequent requests. Clearing the query resets results.
