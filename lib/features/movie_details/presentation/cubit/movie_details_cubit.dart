import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';
import '../../../../core/entities/movie_entity.dart';
import '../../../../core/network/api_result.dart';
import '../../../../core/network/resources.dart';
import '../../domain/entities/movie_details_entity.dart';
import '../../domain/use_cases/get_movie_details_use_case.dart';
import '../../domain/use_cases/get_movie_suggestions_use_case.dart';
import 'movie_details_state.dart';

@injectable
class MovieDetailsCubit extends Cubit<MovieDetailsState> {
  final GetMovieDetailsUseCase _getMovieDetailsUseCase;
  final GetMovieSuggestionsUseCase _getMovieSuggestionsUseCase;

  MovieDetailsCubit(
    this._getMovieDetailsUseCase,
    this._getMovieSuggestionsUseCase,
  ) : super(const MovieDetailsState());

  Future<void> loadMovieDetails(int movieId) async {
    emit(
      state.copyWith(
        detailsResource: const Resources.loading(),
        suggestionsResource: const Resources.loading(),
      ),
    );

    final results = await Future.wait([
      _getMovieDetailsUseCase(movieId),
      _getMovieSuggestionsUseCase(movieId),
    ]);

    final detailsResult = results[0] as ApiResult<MovieDetailsEntity>;
    final suggestionsResult = results[1] as ApiResult<List<MovieEntity>>;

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

    emit(
      state.copyWith(
        detailsResource: nextDetails,
        suggestionsResource: nextSuggestions,
      ),
    );
  }

  void toggleBookmark() {
    emit(state.copyWith(isBookmarked: !state.isBookmarked));
  }
}
