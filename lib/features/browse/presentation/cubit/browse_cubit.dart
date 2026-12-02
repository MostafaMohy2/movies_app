import 'package:injectable/injectable.dart';
import '../../../../core/base/base_cubit.dart';
import '../../../../core/entities/movie_entity.dart';
import '../../../../core/network/api_result.dart';
import '../../../../core/network/resources.dart';
import '../../domain/discover_movies_use_case.dart';

class BrowseState {
  const BrowseState({
    this.genre = 'Action',
    this.movies = const Resources.initial(),
    this.page = 0,
    this.hasMore = true,
    this.loadingMore = false,
    this.moreFailed = false,
  });
  final String genre;
  final Resources<List<MovieEntity>> movies;
  final int page;
  final bool hasMore;
  final bool loadingMore;
  final bool moreFailed;
  BrowseState copyWith({
    String? genre,
    Resources<List<MovieEntity>>? movies,
    int? page,
    bool? hasMore,
    bool? loadingMore,
    bool? moreFailed,
  }) => BrowseState(
    genre: genre ?? this.genre,
    movies: movies ?? this.movies,
    page: page ?? this.page,
    hasMore: hasMore ?? this.hasMore,
    loadingMore: loadingMore ?? this.loadingMore,
    moreFailed: moreFailed ?? this.moreFailed,
  );
}

sealed class BrowseAction {}

class SelectGenre extends BrowseAction {
  SelectGenre(this.genre);
  final String genre;
}

class LoadMore extends BrowseAction {}

class OpenMovie extends BrowseAction {
  OpenMovie(this.movie);
  final MovieEntity movie;
}

sealed class BrowseNavigationAction {}

class OpenMovieDetails extends BrowseNavigationAction {
  OpenMovieDetails(this.movie);
  final MovieEntity movie;
}

@injectable
class BrowseCubit
    extends BaseCubit<BrowseState, BrowseAction, BrowseNavigationAction> {
  BrowseCubit(this._discover) : super(const BrowseState());
  final DiscoverMoviesUseCase _discover;
  int _requestId = 0;
  @override
  Future<void> doAction(BrowseAction action) async {
    switch (action) {
      case SelectGenre(:final genre):
        await _selectGenre(genre);
      case LoadMore():
        await _loadMore();
      case OpenMovie(:final movie):
        emitNavigation(OpenMovieDetails(movie));
    }
  }

  Future<void> _selectGenre(String genre) async {
    final request = ++_requestId;
    emit(BrowseState(genre: genre, movies: const Resources.loading()));
    final result = await _discover(genre, 1);
    if (isClosed || request != _requestId) return;
    switch (result) {
      case Success(:final data):
        final movies = data ?? [];
        emit(
          state.copyWith(
            movies: Resources.success(data: movies),
            page: 1,
            hasMore: movies.isNotEmpty,
          ),
        );
      case Failure(:final exception, :final message):
        emit(
          state.copyWith(
            movies: Resources.failure(exception: exception, message: message),
          ),
        );
    }
  }

  Future<void> _loadMore() async {
    if (state.movies.isLoading ||
        !state.movies.isSuccess ||
        state.loadingMore ||
        !state.hasMore) {
      return;
    }
    final previous = state;
    final request = _requestId;
    emit(state.copyWith(loadingMore: true, moreFailed: false));
    final result = await _discover(previous.genre, previous.page + 1);
    if (isClosed || request != _requestId) return;
    switch (result) {
      case Success(:final data):
        final movies = data ?? [];
        emit(
          state.copyWith(
            movies: Resources.success(
              data: [...?previous.movies.data, ...movies],
            ),
            page: previous.page + 1,
            hasMore: movies.isNotEmpty,
            loadingMore: false,
          ),
        );
      case Failure():
        emit(state.copyWith(loadingMore: false, moreFailed: true));
    }
  }
}
