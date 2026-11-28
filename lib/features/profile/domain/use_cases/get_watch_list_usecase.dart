import 'package:injectable/injectable.dart';
import 'package:movies_app/core/network/api_result.dart';
import '../entities/profile_movie_entity.dart';
import '../repositories/profile_repository.dart';

@injectable
class GetWatchListUseCase {
  final ProfileRepository _repository;

  const GetWatchListUseCase(this._repository);

  Future<ApiResult<List<ProfileMovieEntity>>> call() =>
      _repository.getWatchList();
}
