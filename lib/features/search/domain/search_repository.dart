import 'package:movies_app/core/entities/movie_entity.dart';
import 'package:movies_app/core/network/api_result.dart';

abstract interface class SearchRepository {
  Future<ApiResult<List<MovieEntity>>> search(String query, int page);
}
