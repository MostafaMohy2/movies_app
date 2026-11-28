import 'package:injectable/injectable.dart';
import 'package:movies_app/core/network/api_result.dart';
import '../entities/profile_movie_entity.dart';
import '../repositories/profile_repository.dart';

@injectable
class AddToHistoryUseCase {
  final ProfileRepository _repository;

  const AddToHistoryUseCase(this._repository);

  Future<ApiResult<void>> call(ProfileMovieEntity movie) =>
      _repository.addToHistory(movie);
}
