// NOTE (profile branch): Routes.initial points to ProfilePage for dev/testing.
// When merging back to main, revert app_router.dart (Routes.initial → Routes.login)
// and restore this test to expect LoginPage + mock LoginCubit.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:movies_app/core/config/app_config_cubit.dart';
import 'package:movies_app/core/config/app_config_states.dart';
import 'package:movies_app/core/di/service_locator.dart';
import 'package:movies_app/core/network/resources.dart';
import 'package:movies_app/features/profile/domain/entities/user_profile_entity.dart';
import 'package:movies_app/features/profile/presentation/profile/view/profile_cubit.dart';
import 'package:movies_app/features/profile/presentation/profile/view/profile_page.dart';
import 'package:movies_app/features/profile/presentation/profile/view/profile_states.dart';
import 'package:movies_app/main.dart';

class _MockAppConfigCubit extends Mock implements AppConfigCubit {}

class _MockProfileCubit extends Mock implements ProfileCubit {}

void main() {
  late _MockAppConfigCubit mockAppConfigCubit;
  late _MockProfileCubit mockProfileCubit;

  setUpAll(() {
    registerFallbackValue(LoadAppConfigAction());
    registerFallbackValue(const LoadProfileDataAction());
  });

  setUp(() async {
    await sl.reset();
    mockAppConfigCubit = _MockAppConfigCubit();
    mockProfileCubit = _MockProfileCubit();

    when(() => mockAppConfigCubit.state).thenReturn(const AppConfigStates());
    when(
      () => mockAppConfigCubit.stream,
    ).thenAnswer((_) => const Stream<AppConfigStates>.empty());
    when(() => mockAppConfigCubit.doAction(any())).thenAnswer((_) async {});
    when(() => mockAppConfigCubit.close()).thenAnswer((_) async {});

    when(() => mockProfileCubit.state).thenReturn(
      ProfileState(
        profileResource: Resources.success(
          data: UserProfileEntity(
            uid: 'test-uid',
            name: 'Test User',
            email: 'test@example.com',
            phone: '01200000000',
            avatarAsset: kProfileAvatarAssets.first,
          ),
        ),
      ),
    );
    when(
      () => mockProfileCubit.stream,
    ).thenAnswer((_) => const Stream<ProfileState>.empty());
    when(
      () => mockProfileCubit.navigation,
    ).thenAnswer((_) => const Stream<ProfileNavigationAction>.empty());
    when(() => mockProfileCubit.doAction(any())).thenAnswer((_) async {});
    when(() => mockProfileCubit.close()).thenAnswer((_) async {});

    sl.registerSingleton<AppConfigCubit>(mockAppConfigCubit);
    sl.registerFactory<ProfileCubit>(() => mockProfileCubit);
  });

  tearDown(() async {
    await sl.reset();
  });

  testWidgets(
    'App opens on ProfilePage (profile branch: Routes.initial → profile)',
    (WidgetTester tester) async {
      await tester.pumpWidget(const MoviesApp());
      await tester.pump();
      expect(find.byType(ProfilePage), findsOneWidget);
      expect(find.byType(MaterialApp), findsOneWidget);
    },
  );
}
