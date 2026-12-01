import 'package:dio/dio.dart';
import 'package:injectable/injectable.dart';
import 'package:movies_app/core/entities/movie_entity.dart';
import 'package:movies_app/core/network/api_result.dart';
import 'package:movies_app/core/network/safe_call.dart';
import '../domain/search_repository.dart';

@LazySingleton(as: SearchRepository)
class SearchRepositoryImpl implements SearchRepository {
  final Dio dio;
  SearchRepositoryImpl(this.dio);
  @override
  Future<ApiResult<List<MovieEntity>>> search(String query, int page) =>
      safeCall(() async {
        final response = await dio.get<Map<String, dynamic>>(
          'https://movies-api.accel.li/api/v2/list_movies.json',
          queryParameters: {'query_term': query, 'page': page},
        );
        final body = response.data;
        if (body?['status'] != 'ok') throw const FormatException();
        final data = body?['data'] as Map<String, dynamic>?;
        final movies = data?['movies'] as List<dynamic>? ?? [];
        return movies.map((item) {
          final movie = item as Map<String, dynamic>;
          return MovieEntity(
            id: movie['id'] as int,
            image: movie['medium_cover_image'] as String? ?? '',
            rating: (movie['rating'] as num?)?.toDouble() ?? 0,
          );
        }).toList();
      });
}
