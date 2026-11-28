import 'package:injectable/injectable.dart';
import 'package:movies_app/core/network/api_result.dart';
import '../entities/user_profile_entity.dart';
import '../repositories/profile_repository.dart';

class UpdateUserProfileParams {
  final String name;
  final String phone;
  final String avatarAsset;

  const UpdateUserProfileParams({
    required this.name,
    required this.phone,
    required this.avatarAsset,
  });
}

@injectable
class UpdateUserProfileUseCase {
  final ProfileRepository _repository;

  const UpdateUserProfileUseCase(this._repository);

  Future<ApiResult<UserProfileEntity>> call(UpdateUserProfileParams params) =>
      _repository.updateUserProfile(
        name: params.name,
        phone: params.phone,
        avatarAsset: params.avatarAsset,
      );
}
