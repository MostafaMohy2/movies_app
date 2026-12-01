import 'package:dio/dio.dart';

import '../../../core/di/service_locator.dart';
import '../../../core/entities/movie_entity.dart';
import '../../../core/network/api_result.dart';
import '../../../core/network/safe_call.dart';

class BrowseRepository {
  static const _listMoviesUrl =
      'https://movies-api.accel.li/api/v2/list_movies.json';

  Future<ApiResult<List<MovieEntity>>> discoverMovies(String genre, int page) {
    return _listMovies({'genre': genre, 'page': page});
  }

  Future<ApiResult<List<MovieEntity>>> searchMovies(String query, int page) {
    return _listMovies({'query_term': query, 'page': page});
  }

  Future<ApiResult<List<MovieEntity>>> _listMovies(
    Map<String, dynamic> parameters,
  ) {
    return safeCall(() async {
      final response = await sl<Dio>().get<Map<String, dynamic>>(
        _listMoviesUrl,
        queryParameters: parameters,
      );
      final body = response.data;
      if (body?['status'] != 'ok') {
        throw FormatException(
          body?['status_message']?.toString() ?? 'Unable to load movies',
        );
      }
      final data = body?['data'] as Map<String, dynamic>?;
      final results = data?['movies'] as List<dynamic>? ?? [];
      return results.map((item) {
        final movie = item as Map<String, dynamic>;
        return MovieEntity(
          id: movie['id'] as int,
          image: movie['medium_cover_image'] as String? ?? '',
          rating: (movie['rating'] as num?)?.toDouble() ?? 0,
        );
      }).toList();
    });
  }
}
