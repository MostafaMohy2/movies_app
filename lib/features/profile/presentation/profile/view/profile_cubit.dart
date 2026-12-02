import 'package:injectable/injectable.dart';
import 'package:movies_app/core/base/base_cubit.dart';
import 'package:movies_app/core/network/api_result.dart';
import 'package:movies_app/core/network/resources.dart';
import '../../../domain/entities/profile_movie_entity.dart';
import '../../../domain/entities/user_profile_entity.dart';
import '../../../domain/use_cases/get_history_usecase.dart';
import '../../../domain/use_cases/get_user_profile_usecase.dart';
import '../../../domain/use_cases/get_watch_list_usecase.dart';
import '../../../domain/use_cases/sign_out_usecase.dart';
import 'profile_states.dart';

@injectable
class ProfileCubit
    extends BaseCubit<ProfileState, ProfileAction, ProfileNavigationAction> {
  final GetUserProfileUseCase _getUserProfileUseCase;
  final GetWatchListUseCase _getWatchListUseCase;
  final GetHistoryUseCase _getHistoryUseCase;
  final SignOutUseCase _signOutUseCase;

  ProfileCubit(
    this._getUserProfileUseCase,
    this._getWatchListUseCase,
    this._getHistoryUseCase,
    this._signOutUseCase,
  ) : super(const ProfileState());

  @override
  Future<void> doAction(ProfileAction action) async {
    switch (action) {
      case LoadProfileDataAction():
        await _loadAll();
      case RefreshProfileMoviesAction():
        await Future.wait([_loadWatchList(), _loadHistory()]);
      case SelectProfileTabAction(:final tab):
        emit(state.copyWith(selectedTab: tab));
      case ApplyUpdatedProfileAction(:final profile):
        emit(state.copyWith(profileResource: Resources.success(data: profile)));
      case NavigateToEditProfileAction():
        emitNavigation(
          NavigateToUpdateProfileScreen(state.profileResource.data),
        );
      case SignOutAction():
        await _signOut();
    }
  }

  Future<void> _loadAll() async {
    emit(
      state.copyWith(
        profileResource: const Resources.loading(),
        watchListResource: const Resources.loading(),
        historyResource: const Resources.loading(),
      ),
    );
    await Future.wait([_loadProfile(), _loadWatchList(), _loadHistory()]);
  }

  Future<void> _loadProfile() async {
    final result = await _getUserProfileUseCase();
    switch (result) {
      case Success<UserProfileEntity>(:final data):
        emit(state.copyWith(profileResource: Resources.success(data: data)));
      case Failure<UserProfileEntity>(:final exception, :final message):
        emit(
          state.copyWith(
            profileResource: Resources.failure(
              exception: exception,
              message: message,
            ),
          ),
        );
        emitNavigation(ShowProfileErrorToast(message));
    }
  }

  Future<void> _loadWatchList() async {
    final result = await _getWatchListUseCase();
    switch (result) {
      case Success<List<ProfileMovieEntity>>(:final data):
        emit(state.copyWith(watchListResource: Resources.success(data: data)));
      case Failure<List<ProfileMovieEntity>>(:final exception, :final message):
        emit(
          state.copyWith(
            watchListResource: Resources.failure(
              exception: exception,
              message: message,
            ),
          ),
        );
    }
  }

  Future<void> _loadHistory() async {
    final result = await _getHistoryUseCase();
    switch (result) {
      case Success<List<ProfileMovieEntity>>(:final data):
        emit(state.copyWith(historyResource: Resources.success(data: data)));
      case Failure<List<ProfileMovieEntity>>(:final exception, :final message):
        emit(
          state.copyWith(
            historyResource: Resources.failure(
              exception: exception,
              message: message,
            ),
          ),
        );
    }
  }

  Future<void> _signOut() async {
    if (state.signOutResource.isLoading) return;
    emit(state.copyWith(signOutResource: const Resources.loading()));
    final result = await _signOutUseCase();
    switch (result) {
      case Success<void>():
        emit(state.copyWith(signOutResource: const Resources.success()));
        emitNavigation(const NavigateToLoginScreen());
      case Failure<void>(:final exception, :final message):
        emit(
          state.copyWith(
            signOutResource: Resources.failure(
              exception: exception,
              message: message,
            ),
          ),
        );
        emitNavigation(ShowProfileErrorToast(message));
    }
  }
}
