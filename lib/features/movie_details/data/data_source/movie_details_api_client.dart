import 'package:dio/dio.dart';
import 'package:injectable/injectable.dart';
import 'package:retrofit/retrofit.dart';
import '../../../home/data/models/movie_dto.dart';
import '../models/movie_details_response_dto.dart';

part 'movie_details_api_client.g.dart';

@injectable
@RestApi()
abstract class MovieDetailsApiClient {
  @factoryMethod
  factory MovieDetailsApiClient(Dio dio) = _MovieDetailsApiClient;

  @GET('movie_details.json')
  Future<MovieDetailsResponseDto> getMovieDetails({
    @Query('movie_id') required int movieId,
    @Query('with_images') bool withImages = true,
    @Query('with_cast') bool withCast = true,
  });

  @GET('movie_suggestions.json')
  Future<MoviesResponseDto> getMovieSuggestions({
    @Query('movie_id') required int movieId,
  });
}
