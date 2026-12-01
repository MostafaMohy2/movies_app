import 'dart:async';
import 'package:injectable/injectable.dart';
import 'package:movies_app/core/base/base_cubit.dart';
import 'package:movies_app/core/entities/movie_entity.dart';
import 'package:movies_app/core/network/api_result.dart';
import 'package:movies_app/core/network/resources.dart';
import '../../domain/search_movies_use_case.dart';

class SearchState {
  final String query;
  final Resources<List<MovieEntity>> results;
  final int page;
  final bool hasMore, loadingMore, loadMoreError;
  const SearchState({
    this.query = '',
    this.results = const Resources.initial(),
    this.page = 0,
    this.hasMore = false,
    this.loadingMore = false,
    this.loadMoreError = false,
  });
  SearchState copyWith({
    String? query,
    Resources<List<MovieEntity>>? results,
    int? page,
    bool? hasMore,
    bool? loadingMore,
    bool? loadMoreError,
  }) => SearchState(
    query: query ?? this.query,
    results: results ?? this.results,
    page: page ?? this.page,
    hasMore: hasMore ?? this.hasMore,
    loadingMore: loadingMore ?? this.loadingMore,
    loadMoreError: loadMoreError ?? this.loadMoreError,
  );
}

sealed class SearchAction {}

class SearchQueryChanged extends SearchAction {
  final String query;
  SearchQueryChanged(this.query);
}

class SearchLoadMore extends SearchAction {}

class SearchRetry extends SearchAction {}

class SearchMovieSelected extends SearchAction {
  final int id;
  SearchMovieSelected(this.id);
}

sealed class SearchNavigationAction {}

class OpenMovieDetails extends SearchNavigationAction {
  final int id;
  OpenMovieDetails(this.id);
}

@injectable
class SearchCubit
    extends BaseCubit<SearchState, SearchAction, SearchNavigationAction> {
  final SearchMoviesUseCase _search;
  Timer? _debounce;
  int _generation = 0;
  SearchCubit(this._search) : super(const SearchState());
  @override
  Future<void> doAction(SearchAction action) async {
    switch (action) {
      case SearchQueryChanged(:final query):
        _changeQuery(query);
      case SearchLoadMore():
        await _loadMore();
      case SearchRetry():
        _changeQuery(state.query);
      case SearchMovieSelected(:final id):
        emitNavigation(OpenMovieDetails(id));
    }
  }

  void _changeQuery(String value) {
    _debounce?.cancel();
    final query = value.trim();
    final generation = ++_generation;
    if (query.isEmpty) {
      emit(const SearchState());
      return;
    }
    emit(SearchState(query: query, results: const Resources.loading()));
    _debounce = Timer(
      const Duration(milliseconds: 400),
      () => _fetchFirst(query, generation),
    );
  }

  Future<void> _fetchFirst(String query, int generation) async {
    final result = await _search(query, 1);
    if (isClosed || generation != _generation) return;
    switch (result) {
      case Success<List<MovieEntity>>(:final data):
        final movies = data ?? [];
        emit(
          state.copyWith(
            results: Resources.success(data: movies),
            page: 1,
            hasMore: movies.length == 20,
          ),
        );
      case Failure<List<MovieEntity>>(:final exception, :final message):
        emit(
          state.copyWith(
            results: Resources.failure(exception: exception, message: message),
          ),
        );
    }
  }

  Future<void> _loadMore() async {
    final previous = state;
    if (previous.loadingMore ||
        !previous.hasMore ||
        previous.results.isLoading) {
      return;
    }
    final generation = _generation;
    emit(state.copyWith(loadingMore: true, loadMoreError: false));
    final result = await _search(previous.query, previous.page + 1);
    if (isClosed || generation != _generation) return;
    switch (result) {
      case Success<List<MovieEntity>>(:final data):
        final movies = data ?? [];
        emit(
          state.copyWith(
            results: Resources.success(
              data: [...?previous.results.data, ...movies],
            ),
            page: previous.page + 1,
            hasMore: movies.length == 20,
            loadingMore: false,
          ),
        );
      case Failure<List<MovieEntity>>():
        emit(state.copyWith(loadingMore: false, loadMoreError: true));
    }
  }

  @override
  Future<void> close() {
    _debounce?.cancel();
    return super.close();
  }
}
