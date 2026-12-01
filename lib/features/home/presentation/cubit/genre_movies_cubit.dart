import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';
import '../../../../core/entities/movie_entity.dart';
import '../../../../core/network/api_result.dart';
import '../../domain/use_cases/get_movies_by_genre_use_case.dart';
import 'genre_movies_state.dart';

@injectable
class GenreMoviesCubit extends Cubit<GenreMoviesState> {
  static const int _pageSize = 20;

  final GetMoviesByGenreUseCase _getMoviesByGenreUseCase;
  String _genre = '';

  GenreMoviesCubit(this._getMoviesByGenreUseCase)
    : super(const GenreMoviesState());

  Future<void> init(
    String genre, {
    List<MovieEntity> initialMovies = const [],
  }) async {
    _genre = genre;
    if (initialMovies.isNotEmpty) {
      emit(
        GenreMoviesState(
          movies: List<MovieEntity>.unmodifiable(initialMovies),
          currentPage: 1,
          hasMore: initialMovies.length >= _pageSize,
        ),
      );
      return;
    }
    await refresh();
  }

  Future<void> refresh() async {
    if (_genre.isEmpty || isClosed) return;

    emit(
      state.copyWith(
        isLoading: true,
        isLoadingMore: false,
        clearErrorMessage: true,
        clearPaginationError: true,
      ),
    );

    final result = await _getMoviesByGenreUseCase(
      genre: _genre,
      limit: _pageSize,
      page: 1,
    );

    if (isClosed) return;

    switch (result) {
      case Success<List<MovieEntity>>(:final data):
        final fetched = data ?? const [];
        emit(
          state.copyWith(
            movies: List<MovieEntity>.unmodifiable(fetched),
            currentPage: 1,
            isLoading: false,
            hasMore: fetched.length >= _pageSize,
            clearErrorMessage: true,
          ),
        );
      case Failure<List<MovieEntity>>(:final message):
        emit(
          state.copyWith(
            isLoading: false,
            errorMessage: message.isNotEmpty
                ? message
                : 'Failed to load $_genre movies.',
          ),
        );
    }
  }

  Future<void> loadNextPage() async {
    if (state.isLoading ||
        state.isLoadingMore ||
        !state.hasMore ||
        isClosed ||
        _genre.isEmpty) {
      return;
    }

    emit(state.copyWith(isLoadingMore: true, clearPaginationError: true));

    final nextPage = state.currentPage + 1;
    final result = await _getMoviesByGenreUseCase(
      genre: _genre,
      limit: _pageSize,
      page: nextPage,
    );

    if (isClosed) return;

    switch (result) {
      case Success<List<MovieEntity>>(:final data):
        final fetched = data ?? const [];
        final existingIds = state.movies.map((m) => m.id).toSet();
        final newMovies = fetched
            .where((m) => !existingIds.contains(m.id))
            .toList();

        emit(
          state.copyWith(
            movies: List<MovieEntity>.unmodifiable([
              ...state.movies,
              ...newMovies,
            ]),
            currentPage: nextPage,
            isLoadingMore: false,
            hasMore: fetched.length >= _pageSize && newMovies.isNotEmpty,
            clearPaginationError: true,
          ),
        );
      case Failure<List<MovieEntity>>(:final message):
        emit(
          state.copyWith(
            isLoadingMore: false,
            paginationErrorMessage: message.isNotEmpty
                ? message
                : 'Failed to load more $_genre movies.',
          ),
        );
    }
  }
}
