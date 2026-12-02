import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:movies_app/core/network/api_result.dart';
import 'package:movies_app/core/network/errors.dart';
import 'package:movies_app/features/profile/domain/entities/profile_movie_entity.dart';
import 'package:movies_app/features/profile/domain/entities/user_profile_entity.dart';
import 'package:movies_app/features/profile/domain/use_cases/get_history_usecase.dart';
import 'package:movies_app/features/profile/domain/use_cases/get_user_profile_usecase.dart';
import 'package:movies_app/features/profile/domain/use_cases/get_watch_list_usecase.dart';
import 'package:movies_app/features/profile/domain/use_cases/sign_out_usecase.dart';
import 'package:movies_app/features/profile/presentation/profile/view/profile_cubit.dart';
import 'package:movies_app/features/profile/presentation/profile/view/profile_states.dart';

class _MockGetUserProfileUseCase extends Mock
    implements GetUserProfileUseCase {}

class _MockGetWatchListUseCase extends Mock implements GetWatchListUseCase {}

class _MockGetHistoryUseCase extends Mock implements GetHistoryUseCase {}

class _MockSignOutUseCase extends Mock implements SignOutUseCase {}

void main() {
  late _MockGetUserProfileUseCase mockGetProfile;
  late _MockGetWatchListUseCase mockGetWatchList;
  late _MockGetHistoryUseCase mockGetHistory;
  late _MockSignOutUseCase mockSignOut;
  late ProfileCubit cubit;

  final tProfile = UserProfileEntity(
    uid: 'u1',
    name: 'John Safwat',
    email: 'john@example.com',
    phone: '01200000000',
    avatarAsset: kProfileAvatarAssets.first,
  );

  final tMovies = [
    ProfileMovieEntity(
      movieId: 10,
      title: 'Inception',
      posterUrl: 'https://example.com/poster.jpg',
      rating: 8.8,
      timestamp: DateTime(2026, 1, 1),
    ),
  ];

  setUp(() {
    mockGetProfile = _MockGetUserProfileUseCase();
    mockGetWatchList = _MockGetWatchListUseCase();
    mockGetHistory = _MockGetHistoryUseCase();
    mockSignOut = _MockSignOutUseCase();
    cubit = ProfileCubit(
      mockGetProfile,
      mockGetWatchList,
      mockGetHistory,
      mockSignOut,
    );
  });

  tearDown(() async {
    await cubit.close();
  });

  group('ProfileCubit', () {
    test('initial state has watchList tab selected and initial resources', () {
      expect(cubit.state.selectedTab, ProfileTab.watchList);
      expect(cubit.state.profileResource.isInitial, isTrue);
      expect(cubit.state.watchListResource.isInitial, isTrue);
      expect(cubit.state.historyResource.isInitial, isTrue);
    });

    test(
      'loadProfileDataAction populates profile, watchList, and history',
      () async {
        when(() => mockGetProfile()).thenAnswer((_) async => Success(tProfile));
        when(
          () => mockGetWatchList(),
        ).thenAnswer((_) async => Success(tMovies));
        when(() => mockGetHistory()).thenAnswer((_) async => const Success([]));

        await cubit.doAction(const LoadProfileDataAction());

        expect(cubit.state.profileResource.isSuccess, isTrue);
        expect(cubit.state.profileResource.data?.name, 'John Safwat');
        expect(cubit.state.watchListResource.data?.length, 1);
        expect(cubit.state.historyResource.data, isEmpty);
      },
    );

    test('selectProfileTabAction switches selected tab', () async {
      await cubit.doAction(const SelectProfileTabAction(ProfileTab.history));
      expect(cubit.state.selectedTab, ProfileTab.history);
    });

    test(
      'navigateToEditProfileAction emits NavigateToUpdateProfileScreen',
      () async {
        final navFuture = cubit.navigation.first;
        await cubit.doAction(const NavigateToEditProfileAction());
        expect(await navFuture, isA<NavigateToUpdateProfileScreen>());
      },
    );

    test('signOutAction success emits NavigateToLoginScreen', () async {
      when(() => mockSignOut()).thenAnswer((_) async => const Success(null));

      final navFuture = cubit.navigation.first;
      await cubit.doAction(const SignOutAction());

      expect(cubit.state.signOutResource.isSuccess, isTrue);
      expect(await navFuture, isA<NavigateToLoginScreen>());
    });

    test('signOutAction failure emits ShowProfileErrorToast', () async {
      when(() => mockSignOut()).thenAnswer(
        (_) async => const Failure(
          exception: JustMessage('Sign out failed'),
          message: 'Sign out failed',
        ),
      );

      final navFuture = cubit.navigation.first;
      await cubit.doAction(const SignOutAction());

      expect(cubit.state.signOutResource.isError, isTrue);
      final nav = await navFuture;
      expect(nav, isA<ShowProfileErrorToast>());
      expect((nav as ShowProfileErrorToast).errorMessage, 'Sign out failed');
    });

    test(
      'applyUpdatedProfileAction instantly reflects new avatar without network call',
      () async {
        final newAvatar = kProfileAvatarAssets[3];
        final updatedProfile = tProfile.copyWith(
          name: 'Updated Name',
          avatarAsset: newAvatar,
        );

        await cubit.doAction(ApplyUpdatedProfileAction(updatedProfile));

        expect(cubit.state.profileResource.isSuccess, isTrue);
        expect(cubit.state.profileResource.data?.avatarAsset, newAvatar);
        expect(cubit.state.profileResource.data?.name, 'Updated Name');
      },
    );

    test(
      'refreshProfileMoviesAction reloads watchList and history without calling getProfile',
      () async {
        when(
          () => mockGetWatchList(),
        ).thenAnswer((_) async => Success(tMovies));
        when(() => mockGetHistory()).thenAnswer((_) async => Success(tMovies));

        await cubit.doAction(const RefreshProfileMoviesAction());

        expect(cubit.state.watchListResource.data?.length, 1);
        expect(cubit.state.historyResource.data?.length, 1);
        verifyNever(() => mockGetProfile());
      },
    );
  });
}
