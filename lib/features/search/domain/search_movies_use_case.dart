import 'package:injectable/injectable.dart';
import 'package:movies_app/core/entities/movie_entity.dart';
import 'package:movies_app/core/network/api_result.dart';
import 'search_repository.dart';

@injectable
class SearchMoviesUseCase {
  final SearchRepository repository;
  SearchMoviesUseCase(this.repository);
  Future<ApiResult<List<MovieEntity>>> call(String query, int page) =>
      repository.search(query, page);
}
