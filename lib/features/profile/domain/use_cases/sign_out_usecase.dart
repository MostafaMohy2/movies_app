import 'package:injectable/injectable.dart';
import 'package:movies_app/core/network/api_result.dart';
import '../repositories/profile_repository.dart';

@injectable
class SignOutUseCase {
  final ProfileRepository _repository;

  const SignOutUseCase(this._repository);

  Future<ApiResult<void>> call() => _repository.signOut();
}
