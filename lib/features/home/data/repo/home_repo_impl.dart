import 'package:injectable/injectable.dart';
import '../../../../core/entities/movie_entity.dart';
import '../../../../core/network/api_result.dart';
import '../../../../core/network/safe_call.dart';
import '../../domain/repo/home_repo.dart';
import '../data_source/home_api_client.dart';
import '../mapper/home_mapper.dart';

@Injectable(as: HomeRepo)
class HomeRepoImpl implements HomeRepo {
  final HomeApiClient apiClient;
  final HomeMapper homeMapper;

  HomeRepoImpl(this.apiClient, this.homeMapper);

  @override
  Future<ApiResult<List<MovieEntity>>> getAvailableNowMovies({
    int limit = 10,
  }) async {
    return safeCall<List<MovieEntity>>(() async {
      final response = await apiClient.getAvailableNowMovies(limit: limit);
      final movies = homeMapper.dtoListToEntities(response.data?.movies);
      return movies;
    });
  }

  @override
  Future<ApiResult<List<MovieEntity>>> getMoviesByGenre({
    required String genre,
    int limit = 20,
    int page = 1,
  }) async {
    return safeCall<List<MovieEntity>>(() async {
      final response = await apiClient.getMoviesByGenre(
        genre: genre.toLowerCase(),
        limit: limit,
        page: page,
      );
      final movies = homeMapper.dtoListToEntities(response.data?.movies);
      return movies;
    });
  }
}
