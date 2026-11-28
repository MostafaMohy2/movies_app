import 'package:injectable/injectable.dart';
import 'package:movies_app/core/network/api_result.dart';
import 'package:movies_app/core/network/safe_call.dart';
import '../../domain/entities/profile_movie_entity.dart';
import '../../domain/entities/user_profile_entity.dart';
import '../../domain/repositories/profile_repository.dart';
import '../data_sources/profile_remote_data_source.dart';
import '../models/profile_movie_model.dart';

@LazySingleton(as: ProfileRepository)
class ProfileRepositoryImpl implements ProfileRepository {
  final ProfileRemoteDataSource _remoteDataSource;

  const ProfileRepositoryImpl(this._remoteDataSource);

  @override
  Future<ApiResult<UserProfileEntity>> getUserProfile() => safeCall(() async {
    final model = await _remoteDataSource.getUserProfile();
    return model.toEntity();
  });

  @override
  Future<ApiResult<UserProfileEntity>> updateUserProfile({
    required String name,
    required String phone,
    required String avatarAsset,
  }) => safeCall(() async {
    final model = await _remoteDataSource.updateUserProfile(
      name: name,
      phone: phone,
      avatarAsset: avatarAsset,
    );
    return model.toEntity();
  });

  @override
  Future<ApiResult<void>> deleteAccount() =>
      safeCall(() => _remoteDataSource.deleteAccount());

  @override
  Future<ApiResult<void>> sendResetPassword({required String email}) =>
      safeCall(() => _remoteDataSource.sendResetPassword(email: email));

  @override
  Future<ApiResult<List<ProfileMovieEntity>>> getWatchList() =>
      safeCall(() async {
        final models = await _remoteDataSource.getWatchList();
        return models.map((m) => m.toEntity()).toList();
      });

  @override
  Future<ApiResult<bool>> toggleWatchList(ProfileMovieEntity movie) => safeCall(
    () =>
        _remoteDataSource.toggleWatchList(ProfileMovieModel.fromEntity(movie)),
  );

  @override
  Future<ApiResult<List<ProfileMovieEntity>>> getHistory() =>
      safeCall(() async {
        final models = await _remoteDataSource.getHistory();
        return models.map((m) => m.toEntity()).toList();
      });

  @override
  Future<ApiResult<void>> addToHistory(ProfileMovieEntity movie) => safeCall(
    () => _remoteDataSource.addToHistory(ProfileMovieModel.fromEntity(movie)),
  );

  @override
  Future<ApiResult<void>> signOut() =>
      safeCall(() => _remoteDataSource.signOut());
}
