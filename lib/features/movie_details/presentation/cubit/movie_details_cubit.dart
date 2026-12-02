import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';
import '../../../../core/entities/movie_entity.dart';
import '../../../../core/network/api_result.dart';
import '../../../../core/network/resources.dart';
import '../../../profile/domain/entities/profile_movie_entity.dart';
import '../../../profile/domain/use_cases/add_to_history_usecase.dart';
import '../../../profile/domain/use_cases/get_watch_list_usecase.dart';
import '../../../profile/domain/use_cases/toggle_watch_list_usecase.dart';
import '../../domain/entities/movie_details_entity.dart';
import '../../domain/use_cases/get_movie_details_use_case.dart';
import '../../domain/use_cases/get_movie_suggestions_use_case.dart';
import 'movie_details_state.dart';

@injectable
class MovieDetailsCubit extends Cubit<MovieDetailsState> {
  final GetMovieDetailsUseCase _getMovieDetailsUseCase;
  final GetMovieSuggestionsUseCase _getMovieSuggestionsUseCase;
  final AddToHistoryUseCase _addToHistoryUseCase;
  final ToggleWatchListUseCase _toggleWatchListUseCase;
  final GetWatchListUseCase _getWatchListUseCase;

  MovieDetailsCubit(
    this._getMovieDetailsUseCase,
    this._getMovieSuggestionsUseCase,
    this._addToHistoryUseCase,
    this._toggleWatchListUseCase,
    this._getWatchListUseCase,
  ) : super(const MovieDetailsState());

  Future<void> loadMovieDetails(int movieId) async {
    emit(
      state.copyWith(
        detailsResource: const Resources.loading(),
        suggestionsResource: const Resources.loading(),
      ),
    );

    final (detailsResult, suggestionsResult) = await (
      _getMovieDetailsUseCase(movieId),
      _getMovieSuggestionsUseCase(movieId),
    ).wait;

    final nextDetails = switch (detailsResult) {
      Success<MovieDetailsEntity>(:final data) => Resources.success(data: data),
      Failure<MovieDetailsEntity>(:final exception, :final message) =>
        Resources<MovieDetailsEntity>.failure(
          exception: exception,
          message: message,
        ),
    };

    final nextSuggestions = switch (suggestionsResult) {
      Success<List<MovieEntity>>(:final data) => Resources.success(data: data),
      Failure<List<MovieEntity>>(:final exception, :final message) =>
        Resources<List<MovieEntity>>.failure(
          exception: exception,
          message: message,
        ),
    };

    final isBookmarked = switch (detailsResult) {
      Success<MovieDetailsEntity>(:final data?) => await _syncProfileOnLoad(
        data,
      ),
      _ => state.isBookmarked,
    };

    emit(
      state.copyWith(
        detailsResource: nextDetails,
        suggestionsResource: nextSuggestions,
        isBookmarked: isBookmarked,
      ),
    );
  }

  Future<bool> _syncProfileOnLoad(MovieDetailsEntity details) async {
    final (_, watchListResult) = await (
      _addToHistoryUseCase(_toProfileMovie(details)),
      _getWatchListUseCase(),
    ).wait;

    return switch (watchListResult) {
      Success<List<ProfileMovieEntity>>(:final data?) => data.any(
        (movie) => movie.movieId == details.id,
      ),
      _ => state.isBookmarked,
    };
  }

  Future<void> toggleBookmark() async {
    final details = state.detailsResource.data;
    if (details == null) return;

    final previous = state.isBookmarked;
    emit(state.copyWith(isBookmarked: !previous, clearBookmarkError: true));

    final result = await _toggleWatchListUseCase(_toProfileMovie(details));
    switch (result) {
      case Success<bool>(:final data?):
        if (data != state.isBookmarked) {
          emit(state.copyWith(isBookmarked: data));
        }
      case Success<bool>():
        break;
      case Failure<bool>(:final message):
        emit(state.copyWith(isBookmarked: previous, bookmarkError: message));
    }
  }

  ProfileMovieEntity _toProfileMovie(MovieDetailsEntity details) {
    return ProfileMovieEntity(
      movieId: details.id,
      title: details.title,
      posterUrl: details.posterUrl,
      rating: details.rating,
      timestamp: DateTime.now().toUtc(),
    );
  }
}
