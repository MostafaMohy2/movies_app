import 'package:injectable/injectable.dart';
import 'package:movies_app/core/network/api_result.dart';
import '../entities/profile_movie_entity.dart';
import '../repositories/profile_repository.dart';

@injectable
class GetHistoryUseCase {
  final ProfileRepository _repository;

  const GetHistoryUseCase(this._repository);

  Future<ApiResult<List<ProfileMovieEntity>>> call() =>
      _repository.getHistory();
}
