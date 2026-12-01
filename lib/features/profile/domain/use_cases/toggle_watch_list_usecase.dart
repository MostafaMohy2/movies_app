import 'package:injectable/injectable.dart';
import 'package:movies_app/core/network/api_result.dart';
import '../entities/profile_movie_entity.dart';
import '../repositories/profile_repository.dart';

@injectable
class ToggleWatchListUseCase {
  final ProfileRepository _repository;

  const ToggleWatchListUseCase(this._repository);

  Future<ApiResult<bool>> call(ProfileMovieEntity movie) =>
      _repository.toggleWatchList(movie);
}
