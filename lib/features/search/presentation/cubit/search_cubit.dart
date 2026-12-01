import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/entities/movie_entity.dart';
import '../../../../core/network/api_result.dart';
import '../../../browse/data/browse_repository.dart';

class SearchState {
  const SearchState({
    this.query = '',
    this.movies = const [],
    this.loading = false,
    this.loadingMore = false,
    this.error,
    this.page = 0,
    this.hasMore = false,
  });
  final String query;
  final List<MovieEntity> movies;
  final bool loading;
  final bool loadingMore;
  final String? error;
  final int page;
  final bool hasMore;
}

class SearchCubit extends Cubit<SearchState> {
  SearchCubit(this._repository) : super(const SearchState());
  final BrowseRepository _repository;
  Timer? _debounce;
  int _generation = 0;

  void search(String value) {
    _debounce?.cancel();
    final query = value.trim();
    final generation = ++_generation;
    if (query.isEmpty) {
      emit(const SearchState());
      return;
    }
    emit(SearchState(query: query, loading: true));
    _debounce = Timer(
      const Duration(milliseconds: 400),
      () => _fetch(query, generation),
    );
  }

  Future<void> _fetch(String query, int generation) async {
    final result = await _repository.searchMovies(query, 1);
    if (isClosed || generation != _generation) return;
    switch (result) {
      case Success(:final data):
        final movies = data ?? [];
        emit(
          SearchState(
            query: query,
            movies: movies,
            page: 1,
            hasMore: movies.length == 20,
          ),
        );
      case Failure(:final message):
        emit(SearchState(query: query, error: message));
    }
  }

  Future<void> loadMore() async {
    final previous = state;
    if (previous.loading ||
        previous.loadingMore ||
        !previous.hasMore ||
        previous.error != null)
      return;
    final generation = _generation;
    emit(
      SearchState(
        query: previous.query,
        movies: previous.movies,
        page: previous.page,
        hasMore: true,
        loadingMore: true,
      ),
    );
    final result = await _repository.searchMovies(
      previous.query,
      previous.page + 1,
    );
    if (isClosed || generation != _generation) return;
    switch (result) {
      case Success(:final data):
        final movies = data ?? [];
        emit(
          SearchState(
            query: previous.query,
            movies: [...previous.movies, ...movies],
            page: previous.page + 1,
            hasMore: movies.length == 20,
          ),
        );
      case Failure():
        emit(
          SearchState(
            query: previous.query,
            movies: previous.movies,
            page: previous.page,
            hasMore: false,
          ),
        );
    }
  }

  @override
  Future<void> close() {
    _debounce?.cancel();
    return super.close();
  }
}
