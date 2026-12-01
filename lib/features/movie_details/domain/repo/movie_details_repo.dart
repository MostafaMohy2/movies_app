import '../../../../core/entities/movie_entity.dart';
import '../../../../core/network/api_result.dart';
import '../entities/movie_details_entity.dart';

abstract interface class MovieDetailsRepo {
  Future<ApiResult<MovieDetailsEntity>> getMovieDetails(int movieId);

  Future<ApiResult<List<MovieEntity>>> getMovieSuggestions(int movieId);
}
