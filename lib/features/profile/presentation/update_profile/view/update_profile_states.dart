import 'package:movies_app/core/network/resources.dart';
import '../../../domain/entities/user_profile_entity.dart';

class UpdateProfileState {
  final String name;
  final String phone;
  final String email;
  final String selectedAvatarAsset;
  final bool isAvatarPickerOpen;
  final Resources<UserProfileEntity> updateResource;
  final Resources<void> deleteResource;
  final Resources<void> resetPasswordResource;

  UpdateProfileState({
    this.name = '',
    this.phone = '',
    this.email = '',
    String? selectedAvatarAsset,
    this.isAvatarPickerOpen = false,
    this.updateResource = const Resources.initial(),
    this.deleteResource = const Resources.initial(),
    this.resetPasswordResource = const Resources.initial(),
  }) : selectedAvatarAsset = selectedAvatarAsset ?? kProfileAvatarAssets.first;

  bool get isAnyLoading =>
      updateResource.isLoading ||
      deleteResource.isLoading ||
      resetPasswordResource.isLoading;

  UpdateProfileState copyWith({
    String? name,
    String? phone,
    String? email,
    String? selectedAvatarAsset,
    bool? isAvatarPickerOpen,
    Resources<UserProfileEntity>? updateResource,
    Resources<void>? deleteResource,
    Resources<void>? resetPasswordResource,
  }) => UpdateProfileState(
    name: name ?? this.name,
    phone: phone ?? this.phone,
    email: email ?? this.email,
    selectedAvatarAsset: selectedAvatarAsset ?? this.selectedAvatarAsset,
    isAvatarPickerOpen: isAvatarPickerOpen ?? this.isAvatarPickerOpen,
    updateResource: updateResource ?? this.updateResource,
    deleteResource: deleteResource ?? this.deleteResource,
    resetPasswordResource: resetPasswordResource ?? this.resetPasswordResource,
  );
}

sealed class UpdateProfileAction {
  const UpdateProfileAction();
}

class InitUpdateProfileAction extends UpdateProfileAction {
  final UserProfileEntity? profile;

  const InitUpdateProfileAction(this.profile);
}

class ToggleAvatarPickerAction extends UpdateProfileAction {
  const ToggleAvatarPickerAction();
}

class SelectUpdateAvatarAction extends UpdateProfileAction {
  final String avatarAsset;

  const SelectUpdateAvatarAction(this.avatarAsset);
}

class SubmitUpdateProfileAction extends UpdateProfileAction {
  final String name;
  final String phone;

  const SubmitUpdateProfileAction({required this.name, required this.phone});
}

class SendResetPasswordAction extends UpdateProfileAction {
  const SendResetPasswordAction();
}

class DeleteAccountAction extends UpdateProfileAction {
  const DeleteAccountAction();
}

class NavigateBackAction extends UpdateProfileAction {
  const NavigateBackAction();
}

sealed class UpdateProfileNavigationAction {
  const UpdateProfileNavigationAction();
}

class NavigateBackWithProfileResult extends UpdateProfileNavigationAction {
  final UserProfileEntity updatedProfile;

  const NavigateBackWithProfileResult(this.updatedProfile);
}

class NavigateBackFromUpdateProfile extends UpdateProfileNavigationAction {
  const NavigateBackFromUpdateProfile();
}

class NavigateToLoginAfterDelete extends UpdateProfileNavigationAction {
  const NavigateToLoginAfterDelete();
}

class ShowResetPasswordSuccessToast extends UpdateProfileNavigationAction {
  const ShowResetPasswordSuccessToast();
}

class ShowUpdateProfileErrorToast extends UpdateProfileNavigationAction {
  final String errorMessage;

  const ShowUpdateProfileErrorToast(this.errorMessage);
}
