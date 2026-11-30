import '../../../../core/entities/movie_entity.dart';
import '../../../../core/network/api_result.dart';

abstract interface class HomeRepo {
  Future<ApiResult<List<MovieEntity>>> getAvailableNowMovies({int limit = 10});

  Future<ApiResult<List<MovieEntity>>> getMoviesByGenre({
    required String genre,
    int limit = 20,
    int page = 1,
  });
}
