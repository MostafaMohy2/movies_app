import 'package:movies_app/core/network/resources.dart';
import '../../../domain/entities/profile_movie_entity.dart';
import '../../../domain/entities/user_profile_entity.dart';

enum ProfileTab { watchList, history }

class ProfileState {
  final Resources<UserProfileEntity> profileResource;
  final Resources<List<ProfileMovieEntity>> watchListResource;
  final Resources<List<ProfileMovieEntity>> historyResource;
  final Resources<void> signOutResource;
  final ProfileTab selectedTab;

  const ProfileState({
    this.profileResource = const Resources.initial(),
    this.watchListResource = const Resources.initial(),
    this.historyResource = const Resources.initial(),
    this.signOutResource = const Resources.initial(),
    this.selectedTab = ProfileTab.watchList,
  });

  ProfileState copyWith({
    Resources<UserProfileEntity>? profileResource,
    Resources<List<ProfileMovieEntity>>? watchListResource,
    Resources<List<ProfileMovieEntity>>? historyResource,
    Resources<void>? signOutResource,
    ProfileTab? selectedTab,
  }) => ProfileState(
    profileResource: profileResource ?? this.profileResource,
    watchListResource: watchListResource ?? this.watchListResource,
    historyResource: historyResource ?? this.historyResource,
    signOutResource: signOutResource ?? this.signOutResource,
    selectedTab: selectedTab ?? this.selectedTab,
  );
}

sealed class ProfileAction {
  const ProfileAction();
}

class LoadProfileDataAction extends ProfileAction {
  const LoadProfileDataAction();
}

class RefreshProfileMoviesAction extends ProfileAction {
  const RefreshProfileMoviesAction();
}

class SelectProfileTabAction extends ProfileAction {
  final ProfileTab tab;

  const SelectProfileTabAction(this.tab);
}

class ApplyUpdatedProfileAction extends ProfileAction {
  final UserProfileEntity profile;

  const ApplyUpdatedProfileAction(this.profile);
}

class NavigateToEditProfileAction extends ProfileAction {
  const NavigateToEditProfileAction();
}

class SignOutAction extends ProfileAction {
  const SignOutAction();
}

sealed class ProfileNavigationAction {
  const ProfileNavigationAction();
}

class NavigateToUpdateProfileScreen extends ProfileNavigationAction {
  final UserProfileEntity? profile;

  const NavigateToUpdateProfileScreen(this.profile);
}

class NavigateToLoginScreen extends ProfileNavigationAction {
  const NavigateToLoginScreen();
}

class ShowProfileErrorToast extends ProfileNavigationAction {
  final String errorMessage;

  const ShowProfileErrorToast(this.errorMessage);
}
