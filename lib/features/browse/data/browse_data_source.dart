import 'package:dio/dio.dart';
import 'package:injectable/injectable.dart';
import 'package:retrofit/retrofit.dart';
part 'browse_data_source.g.dart';

@lazySingleton
@RestApi()
abstract class BrowseDataSource {
  @factoryMethod
  factory BrowseDataSource(Dio dio) = _BrowseDataSource;
  @GET('list_movies.json')
  Future<BrowseResponse> discoverMovies(
    @Query('genre') String genre,
    @Query('page') int page,
  );
}

class BrowseResponse {
  BrowseResponse(this.json);
  final Map<String, dynamic> json;
  factory BrowseResponse.fromJson(Map<String, dynamic> json) =>
      BrowseResponse(json);
}
