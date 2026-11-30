import 'package:dio/dio.dart';
import 'package:injectable/injectable.dart';
import 'package:retrofit/retrofit.dart';
import '../models/movie_dto.dart';

part 'home_api_client.g.dart';

@injectable
@RestApi()
abstract class HomeApiClient {
  @factoryMethod
  factory HomeApiClient(Dio dio) = _HomeApiClient;

  @GET('list_movies.json')
  Future<MoviesResponseDto> getAvailableNowMovies({
    @Query('limit') int limit = 10,
    @Query('sort_by') String sortBy = 'year',
    @Query('minimum_rating') int minimumRating = 7,
  });

  @GET('list_movies.json')
  Future<MoviesResponseDto> getMoviesByGenre({
    @Query('genre') required String genre,
    @Query('limit') int limit = 20,
    @Query('page') int page = 1,
  });
}
