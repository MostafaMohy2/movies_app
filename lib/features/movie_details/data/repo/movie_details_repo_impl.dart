import 'package:injectable/injectable.dart';
import '../../../../core/entities/movie_entity.dart';
import '../../../../core/network/api_result.dart';
import '../../../../core/network/safe_call.dart';
import '../../domain/entities/movie_details_entity.dart';
import '../../domain/repo/movie_details_repo.dart';
import '../data_source/movie_details_api_client.dart';
import '../mapper/movie_details_mapper.dart';
import '../models/movie_details_response_dto.dart';

@Injectable(as: MovieDetailsRepo)
class MovieDetailsRepoImpl implements MovieDetailsRepo {
  final MovieDetailsApiClient apiClient;
  final MovieDetailsMapper mapper;

  const MovieDetailsRepoImpl(this.apiClient, this.mapper);

  @override
  Future<ApiResult<MovieDetailsEntity>> getMovieDetails(int movieId) {
    return safeCall<MovieDetailsEntity>(() async {
      final response = await apiClient.getMovieDetails(movieId: movieId);
      final dto = response.data?.movie ?? const MovieDetailsDto();
      return mapper.dtoToEntity(dto);
    });
  }

  @override
  Future<ApiResult<List<MovieEntity>>> getMovieSuggestions(int movieId) {
    return safeCall<List<MovieEntity>>(() async {
      final response = await apiClient.getMovieSuggestions(movieId: movieId);
      return mapper.suggestionsToEntities(response.data?.movies);
    });
  }
}
