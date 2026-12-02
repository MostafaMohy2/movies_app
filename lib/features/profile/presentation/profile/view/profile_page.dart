import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:movies_app/core/di/service_locator.dart';
import 'package:movies_app/core/routing/routes.dart';
import 'package:movies_app/core/theme/app_colors.dart';
import 'package:movies_app/core/utils/build_context_extensions.dart';
import '../../../domain/entities/user_profile_entity.dart';
import '../widgets/profile_bottom_nav_bar.dart';
import '../widgets/profile_header.dart';
import '../widgets/profile_movies_grid.dart';
import '../widgets/profile_tabs_bar.dart';
import 'profile_cubit.dart';
import 'profile_states.dart';

class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  final ProfileCubit _cubit = sl<ProfileCubit>();
  StreamSubscription<ProfileNavigationAction>? _navSub;

  @override
  void initState() {
    super.initState();
    _navSub = _cubit.navigation.listen(_handleNavigation);
    _cubit.doAction(const LoadProfileDataAction());
  }

  Future<void> _handleNavigation(ProfileNavigationAction action) async {
    switch (action) {
      case NavigateToUpdateProfileScreen(:final profile):
        final updated = await Navigator.pushNamed(
          context,
          Routes.updateProfile,
          arguments: profile,
        );
        if (updated is UserProfileEntity && mounted) {
          _cubit.doAction(ApplyUpdatedProfileAction(updated));
        }
      case NavigateToLoginScreen():
        Navigator.pushNamedAndRemoveUntil(context, Routes.login, (_) => false);
      case ShowProfileErrorToast(:final errorMessage):
        context.showErrorSnackBar(errorMessage);
    }
  }

  @override
  void dispose() {
    _navSub?.cancel();
    _cubit.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider.value(
      value: _cubit,
      child: Scaffold(
        backgroundColor: AppColors.background,
        bottomNavigationBar: const ProfileBottomNavBar(),
        body: SafeArea(
          child: Column(
            children: [
              BlocBuilder<ProfileCubit, ProfileState>(
                builder: (ctx, state) => _buildHeader(state),
              ),
              BlocBuilder<ProfileCubit, ProfileState>(
                buildWhen: (prev, curr) => prev.selectedTab != curr.selectedTab,
                builder: (_, state) => ProfileTabsBar(
                  selectedTab: state.selectedTab,
                  onTabSelected: (tab) =>
                      _cubit.doAction(SelectProfileTabAction(tab)),
                ),
              ),
              Expanded(
                child: BlocBuilder<ProfileCubit, ProfileState>(
                  builder: (_, state) => ProfileMoviesGrid(
                    resource: state.selectedTab == ProfileTab.watchList
                        ? state.watchListResource
                        : state.historyResource,
                    onMovieReturned: () =>
                        _cubit.doAction(const RefreshProfileMoviesAction()),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeader(ProfileState state) {
    final profile = state.profileResource.data;
    return ProfileHeader(
      name: profile?.name ?? '',
      avatarAsset: resolveProfileAvatarAsset(profile?.avatarAsset),
      watchListCount: state.watchListResource.data?.length ?? 0,
      historyCount: state.historyResource.data?.length ?? 0,
      isSigningOut: state.signOutResource.isLoading,
      onEditProfile: () => _cubit.doAction(const NavigateToEditProfileAction()),
      onSignOut: () => _cubit.doAction(const SignOutAction()),
    );
  }
}
