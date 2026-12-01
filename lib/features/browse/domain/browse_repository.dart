import '../../../core/entities/movie_entity.dart';
import '../../../core/network/api_result.dart';

abstract class BrowseRepository {
  Future<ApiResult<List<MovieEntity>>> discoverMovies(String genre, int page);
}
