import 'package:movies_app/core/network/api_result.dart';
import '../entities/profile_movie_entity.dart';
import '../entities/user_profile_entity.dart';

abstract interface class ProfileRepository {
  Future<ApiResult<UserProfileEntity>> getUserProfile();

  Future<ApiResult<UserProfileEntity>> updateUserProfile({
    required String name,
    required String phone,
    required String avatarAsset,
  });

  Future<ApiResult<void>> deleteAccount();

  Future<ApiResult<void>> sendResetPassword({required String email});

  Future<ApiResult<List<ProfileMovieEntity>>> getWatchList();

  Future<ApiResult<bool>> toggleWatchList(ProfileMovieEntity movie);

  Future<ApiResult<List<ProfileMovieEntity>>> getHistory();

  Future<ApiResult<void>> addToHistory(ProfileMovieEntity movie);

  Future<ApiResult<void>> signOut();
}
