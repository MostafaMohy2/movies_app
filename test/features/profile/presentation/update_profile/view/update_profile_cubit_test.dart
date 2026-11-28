import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:movies_app/core/network/api_result.dart';
import 'package:movies_app/core/network/errors.dart';
import 'package:movies_app/features/profile/domain/entities/user_profile_entity.dart';
import 'package:movies_app/features/profile/domain/use_cases/delete_account_usecase.dart';
import 'package:movies_app/features/profile/domain/use_cases/get_user_profile_usecase.dart';
import 'package:movies_app/features/profile/domain/use_cases/send_reset_password_usecase.dart';
import 'package:movies_app/features/profile/domain/use_cases/update_user_profile_usecase.dart';
import 'package:movies_app/features/profile/presentation/update_profile/view/update_profile_cubit.dart';
import 'package:movies_app/features/profile/presentation/update_profile/view/update_profile_states.dart';

class _MockGetUserProfileUseCase extends Mock
    implements GetUserProfileUseCase {}

class _MockUpdateUserProfileUseCase extends Mock
    implements UpdateUserProfileUseCase {}

class _MockDeleteAccountUseCase extends Mock implements DeleteAccountUseCase {}

class _MockSendResetPasswordUseCase extends Mock
    implements SendResetPasswordUseCase {}

void main() {
  late _MockGetUserProfileUseCase mockGetProfile;
  late _MockUpdateUserProfileUseCase mockUpdateProfile;
  late _MockDeleteAccountUseCase mockDeleteAccount;
  late _MockSendResetPasswordUseCase mockSendReset;
  late UpdateProfileCubit cubit;

  final tProfile = UserProfileEntity(
    uid: 'u1',
    name: 'John Safwat',
    email: 'john@example.com',
    phone: '01200000000',
    avatarAsset: kProfileAvatarAssets.first,
  );

  setUpAll(() {
    registerFallbackValue(
      const UpdateUserProfileParams(name: '', phone: '', avatarAsset: ''),
    );
  });

  setUp(() {
    mockGetProfile = _MockGetUserProfileUseCase();
    mockUpdateProfile = _MockUpdateUserProfileUseCase();
    mockDeleteAccount = _MockDeleteAccountUseCase();
    mockSendReset = _MockSendResetPasswordUseCase();
    cubit = UpdateProfileCubit(
      mockGetProfile,
      mockUpdateProfile,
      mockDeleteAccount,
      mockSendReset,
    );
  });

  tearDown(() async {
    await cubit.close();
  });

  group('UpdateProfileCubit', () {
    test('initUpdateProfileAction seeds state from provided profile', () async {
      await cubit.doAction(InitUpdateProfileAction(tProfile));
      expect(cubit.state.name, 'John Safwat');
      expect(cubit.state.phone, '01200000000');
      expect(cubit.state.email, 'john@example.com');
    });

    test(
      'toggleAvatarPickerAction and selectUpdateAvatarAction update state',
      () async {
        await cubit.doAction(const ToggleAvatarPickerAction());
        expect(cubit.state.isAvatarPickerOpen, isTrue);

        final nextAvatar = kProfileAvatarAssets[2];
        await cubit.doAction(SelectUpdateAvatarAction(nextAvatar));
        expect(cubit.state.selectedAvatarAsset, nextAvatar);
      },
    );

    test(
      'initUpdateProfileAction pre-selects the correct avatar from entity',
      () async {
        final customAvatar = kProfileAvatarAssets[3];
        final profileWithAvatar = tProfile.copyWith(avatarAsset: customAvatar);

        await cubit.doAction(InitUpdateProfileAction(profileWithAvatar));

        expect(cubit.state.selectedAvatarAsset, customAvatar);
      },
    );

    test(
      'selectUpdateAvatarAction does not close avatar picker automatically',
      () async {
        await cubit.doAction(const ToggleAvatarPickerAction());
        expect(cubit.state.isAvatarPickerOpen, isTrue);

        await cubit.doAction(SelectUpdateAvatarAction(kProfileAvatarAssets[1]));

        // picker stays open until user explicitly toggles it again
        expect(cubit.state.isAvatarPickerOpen, isTrue);
        expect(cubit.state.selectedAvatarAsset, kProfileAvatarAssets[1]);
      },
    );

    test(
      'submitUpdateProfileAction persists selectedAvatarAsset in params',
      () async {
        final chosenAvatar = kProfileAvatarAssets[4];
        await cubit.doAction(InitUpdateProfileAction(tProfile));
        await cubit.doAction(SelectUpdateAvatarAction(chosenAvatar));

        final updated = tProfile.copyWith(avatarAsset: chosenAvatar);
        UpdateUserProfileParams? capturedParams;
        when(() => mockUpdateProfile(any())).thenAnswer((invocation) async {
          capturedParams =
              invocation.positionalArguments.first as UpdateUserProfileParams;
          return Success(updated);
        });

        await cubit.doAction(
          const SubmitUpdateProfileAction(
            name: 'John Safwat',
            phone: '01200000000',
          ),
        );

        expect(capturedParams?.avatarAsset, chosenAvatar);
        expect(cubit.state.selectedAvatarAsset, chosenAvatar);
      },
    );

    test(
      'submitUpdateProfileAction success reflects updated avatar in navigation result',
      () async {
        final chosenAvatar = kProfileAvatarAssets[5];
        final updated = tProfile.copyWith(avatarAsset: chosenAvatar);

        await cubit.doAction(InitUpdateProfileAction(tProfile));
        await cubit.doAction(SelectUpdateAvatarAction(chosenAvatar));

        when(
          () => mockUpdateProfile(any()),
        ).thenAnswer((_) async => Success(updated));

        final navFuture = cubit.navigation.first;
        await cubit.doAction(
          const SubmitUpdateProfileAction(
            name: 'John Safwat',
            phone: '01200000000',
          ),
        );

        final nav = await navFuture;
        expect(nav, isA<NavigateBackWithProfileResult>());
        expect(
          (nav as NavigateBackWithProfileResult).updatedProfile.avatarAsset,
          chosenAvatar,
        );
      },
    );

    test(
      'submitUpdateProfileAction success emits NavigateBackWithProfileResult',
      () async {
        final updated = tProfile.copyWith(name: 'Updated Name');
        when(
          () => mockUpdateProfile(any()),
        ).thenAnswer((_) async => Success(updated));

        final navFuture = cubit.navigation.first;
        await cubit.doAction(
          const SubmitUpdateProfileAction(
            name: 'Updated Name',
            phone: '01200000000',
          ),
        );

        expect(cubit.state.updateResource.isSuccess, isTrue);
        final nav = await navFuture;
        expect(nav, isA<NavigateBackWithProfileResult>());
        expect(
          (nav as NavigateBackWithProfileResult).updatedProfile.name,
          'Updated Name',
        );
      },
    );

    test(
      'sendResetPasswordAction emits ShowResetPasswordSuccessToast',
      () async {
        await cubit.doAction(InitUpdateProfileAction(tProfile));
        when(
          () => mockSendReset(tProfile.email),
        ).thenAnswer((_) async => const Success(null));

        final navFuture = cubit.navigation.first;
        await cubit.doAction(const SendResetPasswordAction());

        expect(cubit.state.resetPasswordResource.isSuccess, isTrue);
        expect(await navFuture, isA<ShowResetPasswordSuccessToast>());
      },
    );

    test(
      'deleteAccountAction success emits NavigateToLoginAfterDelete',
      () async {
        when(
          () => mockDeleteAccount(),
        ).thenAnswer((_) async => const Success(null));

        final navFuture = cubit.navigation.first;
        await cubit.doAction(const DeleteAccountAction());

        expect(cubit.state.deleteResource.isSuccess, isTrue);
        expect(await navFuture, isA<NavigateToLoginAfterDelete>());
      },
    );

    test(
      'deleteAccountAction failure emits ShowUpdateProfileErrorToast',
      () async {
        when(() => mockDeleteAccount()).thenAnswer(
          (_) async => const Failure(
            exception: LoginRequired(message: 'Requires recent login'),
            message: 'Requires recent login',
          ),
        );

        final navFuture = cubit.navigation.first;
        await cubit.doAction(const DeleteAccountAction());

        expect(cubit.state.deleteResource.isError, isTrue);
        final nav = await navFuture;
        expect(nav, isA<ShowUpdateProfileErrorToast>());
      },
    );
  });
}
