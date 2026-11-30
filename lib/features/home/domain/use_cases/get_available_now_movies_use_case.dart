import 'package:injectable/injectable.dart';
import '../../../../core/entities/movie_entity.dart';
import '../../../../core/network/api_result.dart';
import '../repo/home_repo.dart';

@injectable
class GetAvailableNowMoviesUseCase {
  final HomeRepo _repository;

  const GetAvailableNowMoviesUseCase(this._repository);

  Future<ApiResult<List<MovieEntity>>> call({int limit = 10}) {
    return _repository.getAvailableNowMovies(limit: limit);
  }
}
