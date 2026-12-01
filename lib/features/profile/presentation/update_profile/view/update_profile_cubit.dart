import 'package:injectable/injectable.dart';
import 'package:movies_app/core/base/base_cubit.dart';
import 'package:movies_app/core/network/api_result.dart';
import 'package:movies_app/core/network/resources.dart';
import '../../../domain/entities/user_profile_entity.dart';
import '../../../domain/use_cases/delete_account_usecase.dart';
import '../../../domain/use_cases/get_user_profile_usecase.dart';
import '../../../domain/use_cases/send_reset_password_usecase.dart';
import '../../../domain/use_cases/update_user_profile_usecase.dart';
import 'update_profile_states.dart';

@injectable
class UpdateProfileCubit
    extends
        BaseCubit<
          UpdateProfileState,
          UpdateProfileAction,
          UpdateProfileNavigationAction
        > {
  final GetUserProfileUseCase _getUserProfileUseCase;
  final UpdateUserProfileUseCase _updateUserProfileUseCase;
  final DeleteAccountUseCase _deleteAccountUseCase;
  final SendResetPasswordUseCase _sendResetPasswordUseCase;

  UpdateProfileCubit(
    this._getUserProfileUseCase,
    this._updateUserProfileUseCase,
    this._deleteAccountUseCase,
    this._sendResetPasswordUseCase,
  ) : super(UpdateProfileState());

  @override
  Future<void> doAction(UpdateProfileAction action) async {
    switch (action) {
      case InitUpdateProfileAction(:final profile):
        await _init(profile);
      case ToggleAvatarPickerAction():
        emit(state.copyWith(isAvatarPickerOpen: !state.isAvatarPickerOpen));
      case SelectUpdateAvatarAction(:final avatarAsset):
        emit(state.copyWith(selectedAvatarAsset: avatarAsset));
      case SubmitUpdateProfileAction(:final name, :final phone):
        await _updateProfile(name: name, phone: phone);
      case SendResetPasswordAction():
        await _sendResetPassword();
      case DeleteAccountAction():
        await _deleteAccount();
      case NavigateBackAction():
        emitNavigation(const NavigateBackFromUpdateProfile());
    }
  }

  Future<void> _init(UserProfileEntity? profile) async {
    final p = profile;
    if (p != null) {
      emit(
        state.copyWith(
          name: p.name,
          phone: p.phone,
          email: p.email,
          selectedAvatarAsset: resolveProfileAvatarAsset(p.avatarAsset),
        ),
      );
      return;
    }
    final result = await _getUserProfileUseCase();
    switch (result) {
      case Success<UserProfileEntity>(:final data):
        final entity = data;
        if (entity == null) return;
        emit(
          state.copyWith(
            name: entity.name,
            phone: entity.phone,
            email: entity.email,
            selectedAvatarAsset: resolveProfileAvatarAsset(entity.avatarAsset),
          ),
        );
      case Failure<UserProfileEntity>(:final message):
        emitNavigation(ShowUpdateProfileErrorToast(message));
    }
  }

  Future<void> _updateProfile({
    required String name,
    required String phone,
  }) async {
    if (state.isAnyLoading) return;
    emit(state.copyWith(updateResource: const Resources.loading()));
    final result = await _updateUserProfileUseCase(
      UpdateUserProfileParams(
        name: name,
        phone: phone,
        avatarAsset: state.selectedAvatarAsset,
      ),
    );
    switch (result) {
      case Success<UserProfileEntity>(:final data):
        final updatedEntity = data;
        if (updatedEntity == null) return;
        emit(
          state.copyWith(
            name: updatedEntity.name,
            phone: updatedEntity.phone,
            selectedAvatarAsset: updatedEntity.avatarAsset,
            updateResource: Resources.success(data: updatedEntity),
          ),
        );
        emitNavigation(NavigateBackWithProfileResult(updatedEntity));
      case Failure<UserProfileEntity>(:final exception, :final message):
        emit(
          state.copyWith(
            updateResource: Resources.failure(
              exception: exception,
              message: message,
            ),
          ),
        );
        emitNavigation(ShowUpdateProfileErrorToast(message));
    }
  }

  Future<void> _sendResetPassword() async {
    if (state.isAnyLoading || state.email.isEmpty) return;
    emit(state.copyWith(resetPasswordResource: const Resources.loading()));
    final result = await _sendResetPasswordUseCase(state.email);
    switch (result) {
      case Success<void>():
        emit(state.copyWith(resetPasswordResource: const Resources.success()));
        emitNavigation(const ShowResetPasswordSuccessToast());
      case Failure<void>(:final exception, :final message):
        emit(
          state.copyWith(
            resetPasswordResource: Resources.failure(
              exception: exception,
              message: message,
            ),
          ),
        );
        emitNavigation(ShowUpdateProfileErrorToast(message));
    }
  }

  Future<void> _deleteAccount() async {
    if (state.isAnyLoading) return;
    emit(state.copyWith(deleteResource: const Resources.loading()));
    final result = await _deleteAccountUseCase();
    switch (result) {
      case Success<void>():
        emit(state.copyWith(deleteResource: const Resources.success()));
        emitNavigation(const NavigateToLoginAfterDelete());
      case Failure<void>(:final exception, :final message):
        emit(
          state.copyWith(
            deleteResource: Resources.failure(
              exception: exception,
              message: message,
            ),
          ),
        );
        emitNavigation(ShowUpdateProfileErrorToast(message));
    }
  }
}
