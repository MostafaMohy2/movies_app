import 'package:injectable/injectable.dart';
import 'package:movies_app/core/network/api_result.dart';
import '../entities/user_profile_entity.dart';
import '../repositories/profile_repository.dart';

@injectable
class GetUserProfileUseCase {
  final ProfileRepository _repository;

  const GetUserProfileUseCase(this._repository);

  Future<ApiResult<UserProfileEntity>> call() => _repository.getUserProfile();
}
