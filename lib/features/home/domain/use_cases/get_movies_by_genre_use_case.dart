import 'package:injectable/injectable.dart';
import '../../../../core/entities/movie_entity.dart';
import '../../../../core/network/api_result.dart';
import '../repo/home_repo.dart';

@injectable
class GetMoviesByGenreUseCase {
  final HomeRepo _repository;

  const GetMoviesByGenreUseCase(this._repository);

  Future<ApiResult<List<MovieEntity>>> call({
    required String genre,
    int limit = 20,
    int page = 1,
  }) {
    return _repository.getMoviesByGenre(genre: genre, limit: limit, page: page);
  }
}
