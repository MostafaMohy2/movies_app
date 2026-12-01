import 'package:injectable/injectable.dart';
import '../../../core/entities/movie_entity.dart';
import '../../../core/network/api_result.dart';
import 'browse_repository.dart';

@injectable
class DiscoverMoviesUseCase {
  const DiscoverMoviesUseCase(this._repository);
  final BrowseRepository _repository;
  Future<ApiResult<List<MovieEntity>>> call(String genre, int page) =>
      _repository.discoverMovies(genre, page);
}
