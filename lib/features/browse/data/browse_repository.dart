import 'package:injectable/injectable.dart';
import '../../../core/entities/movie_entity.dart';
import '../../../core/network/api_result.dart';
import '../../../core/network/safe_call.dart';
import '../domain/browse_repository.dart';
import 'browse_data_source.dart';

@LazySingleton(as: BrowseRepository)
class BrowseRepositoryImpl implements BrowseRepository {
  BrowseRepositoryImpl(this._source);
  final BrowseDataSource _source;
  @override
  Future<ApiResult<List<MovieEntity>>> discoverMovies(String genre, int page) =>
      safeCall(() async {
        final response = (await _source.discoverMovies(genre, page)).json;
        if (response['status'] != 'ok') {
          throw const FormatException('Invalid movie response');
        }
        final data = response['data'] as Map<String, dynamic>?;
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
