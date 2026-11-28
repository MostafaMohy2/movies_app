import 'package:injectable/injectable.dart';
import 'package:movies_app/core/network/api_result.dart';
import '../repositories/profile_repository.dart';

@injectable
class SendResetPasswordUseCase {
  final ProfileRepository _repository;

  const SendResetPasswordUseCase(this._repository);

  Future<ApiResult<void>> call(String email) =>
      _repository.sendResetPassword(email: email);
}
