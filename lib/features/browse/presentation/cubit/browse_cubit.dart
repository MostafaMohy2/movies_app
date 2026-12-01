import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';
import '../../../../core/entities/movie_entity.dart';
import '../../../../core/network/api_result.dart';
import '../../data/browse_repository.dart';

class BrowseState {
  const BrowseState({
    this.genreId = 'Action',
    this.movies = const [],
    this.loading = false,
    this.loadingMore = false,
    this.error,
    this.page = 0,
    this.hasMore = true,
  });
  final String genreId;
  final List<MovieEntity> movies;
  final bool loading;
  final bool loadingMore;
  final String? error;
  final int page;
  final bool hasMore;
}

@injectable
class BrowseCubit extends Cubit<BrowseState> {
  BrowseCubit(this._repository) : super(const BrowseState());
  final BrowseRepository _repository;
  int _requestId = 0;

  Future<void> selectGenre(String genreId) async {
    final requestId = ++_requestId;
    emit(BrowseState(genreId: genreId, loading: true));
    final result = await _repository.discoverMovies(genreId, 1);
    if (isClosed || requestId != _requestId) return;
    switch (result) {
      case Success(:final data):
        final movies = data ?? [];
        emit(
          BrowseState(
            genreId: genreId,
            movies: movies,
            page: 1,
            hasMore: movies.isNotEmpty,
          ),
        );
      case Failure(:final message):
        emit(BrowseState(genreId: genreId, error: message));
    }
  }

  Future<void> loadMore() async {
    if (state.loading ||
        state.loadingMore ||
        !state.hasMore ||
        state.error != null) {
      return;
    }
    final previous = state;
    final requestId = _requestId;
    emit(
      BrowseState(
        genreId: previous.genreId,
        movies: previous.movies,
        page: previous.page,
        loadingMore: true,
      ),
    );
    final result = await _repository.discoverMovies(
      previous.genreId,
      previous.page + 1,
    );
    if (isClosed || requestId != _requestId) return;
    switch (result) {
      case Success(:final data):
        final movies = data ?? [];
        emit(
          BrowseState(
            genreId: previous.genreId,
            movies: [...previous.movies, ...movies],
            page: previous.page + 1,
            hasMore: movies.isNotEmpty,
          ),
        );
      case Failure():
        emit(
          BrowseState(
            genreId: previous.genreId,
            movies: previous.movies,
            page: previous.page,
          ),
        );
    }
  }
}
