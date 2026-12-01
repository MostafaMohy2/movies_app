# Browse

Browse loads paginated movie lists by genre through `BrowseDataSource`, `BrowseRepository`, `BrowseRepositoryImpl`, and `DiscoverMoviesUseCase`. The screen-scoped `BrowseCubit` exposes `Resources` and navigation effects. Pagination retains existing results and offers a retry after failure; changing genres discards stale responses.

`Routes.browse` opens `BrowsePage`; home navigation index 2 opens it. Movie cards navigate to `Routes.movieDetails` with a `MovieEntity`. Screen and genre labels are localized in English and Arabic.
