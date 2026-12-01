import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:movies_app/core/common_ui/buttons/app_button.dart';
import 'package:movies_app/core/common_ui/inputs/app_text_field.dart';
import 'package:movies_app/core/di/service_locator.dart';
import 'package:movies_app/core/routing/routes.dart';
import 'package:movies_app/core/theme/app_colors.dart';
import 'package:movies_app/core/theme/app_typography.dart';
import 'package:movies_app/core/utils/build_context_extensions.dart';
import 'package:movies_app/core/utils/validator.dart';
import '../../../domain/entities/user_profile_entity.dart';
import '../widgets/avatar_picker_grid.dart';
import 'update_profile_cubit.dart';
import 'update_profile_states.dart';

class UpdateProfilePage extends StatefulWidget {
  final UserProfileEntity? initialProfile;

  const UpdateProfilePage({super.key, this.initialProfile});

  @override
  State<UpdateProfilePage> createState() => _UpdateProfilePageState();
}

class _UpdateProfilePageState extends State<UpdateProfilePage> {
  final UpdateProfileCubit _cubit = sl<UpdateProfileCubit>();
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late final TextEditingController _phoneController;
  StreamSubscription<UpdateProfileNavigationAction>? _navSub;
  bool _controllersSeeded = false;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(
      text: widget.initialProfile?.name ?? '',
    );
    _phoneController = TextEditingController(
      text: widget.initialProfile?.phone ?? '',
    );
    _controllersSeeded = widget.initialProfile != null;
    _navSub = _cubit.navigation.listen(_handleNavigation);
    _cubit.doAction(InitUpdateProfileAction(widget.initialProfile));
  }

  void _handleNavigation(UpdateProfileNavigationAction action) {
    switch (action) {
      case NavigateBackWithProfileResult(:final updatedProfile):
        context.showSnackBar(
          SnackBar(
            content: Text(context.locale.profileUpdated),
            backgroundColor: AppColors.success,
          ),
        );
        Navigator.pop(context, updatedProfile);
      case NavigateBackFromUpdateProfile():
        Navigator.pop(context);
      case NavigateToLoginAfterDelete():
        Navigator.pushNamedAndRemoveUntil(context, Routes.login, (_) => false);
      case ShowResetPasswordSuccessToast():
        context.showSnackBar(
          SnackBar(
            content: Text(context.locale.resetEmailSent),
            backgroundColor: AppColors.success,
          ),
        );
      case ShowUpdateProfileErrorToast(:final errorMessage):
        context.showErrorSnackBar(errorMessage);
    }
  }

  @override
  void dispose() {
    _navSub?.cancel();
    _nameController.dispose();
    _phoneController.dispose();
    _cubit.close();
    super.dispose();
  }

  void _onUpdatePressed() {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    _cubit.doAction(
      SubmitUpdateProfileAction(
        name: _nameController.text.trim(),
        phone: _phoneController.text.trim(),
      ),
    );
  }

  Future<void> _confirmDeleteAccount() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.surface,
        title: Text(
          context.locale.deleteAccountConfirmTitle,
          style: AppTypography.titleMedium,
        ),
        content: Text(
          context.locale.deleteAccountConfirmMessage,
          style: AppTypography.bodyMedium,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(
              context.locale.cancel,
              style: AppTypography.bodyLarge.copyWith(
                color: AppColors.textSecondary,
              ),
            ),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(
              context.locale.delete,
              style: AppTypography.bodyLarge.copyWith(color: AppColors.red),
            ),
          ),
        ],
      ),
    );
    if (confirmed == true && mounted) {
      _cubit.doAction(const DeleteAccountAction());
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider.value(
      value: _cubit,
      child: BlocListener<UpdateProfileCubit, UpdateProfileState>(
        listenWhen: (prev, curr) =>
            !_controllersSeeded &&
            (prev.name != curr.name || prev.phone != curr.phone),
        listener: (_, state) {
          _nameController.text = state.name;
          _phoneController.text = state.phone;
          _controllersSeeded = true;
        },
        child: Scaffold(
          backgroundColor: AppColors.background,
          appBar: _buildAppBar(context),
          body: SafeArea(
            child: LayoutBuilder(
              builder: (context, constraints) => SingleChildScrollView(
                padding: EdgeInsetsDirectional.symmetric(
                  horizontal: 20.w,
                  vertical: 12.h,
                ),
                child: ConstrainedBox(
                  constraints: BoxConstraints(
                    minHeight: (constraints.maxHeight - 24.h).clamp(
                      0.0,
                      double.infinity,
                    ),
                  ),
                  child: Form(
                    key: _formKey,
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        _buildUpperSection(context),
                        _buildBottomSection(context),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  PreferredSizeWidget _buildAppBar(BuildContext context) {
    return AppBar(
      backgroundColor: AppColors.background,
      elevation: 0,
      centerTitle: true,
      leading: BlocBuilder<UpdateProfileCubit, UpdateProfileState>(
        buildWhen: (prev, curr) =>
            prev.isAvatarPickerOpen != curr.isAvatarPickerOpen,
        builder: (_, state) => AnimatedOpacity(
          duration: const Duration(milliseconds: 200),
          opacity: state.isAvatarPickerOpen ? 0.3 : 1.0,
          child: IconButton(
            tooltip: context.locale.back,
            icon: const Icon(
              Icons.arrow_back_rounded,
              color: AppColors.primary,
            ),
            onPressed: () => _cubit.doAction(const NavigateBackAction()),
          ),
        ),
      ),
      title: Text(
        context.locale.updateProfile,
        style: AppTypography.titleMedium.copyWith(color: AppColors.primary),
      ),
    );
  }

  Widget _buildUpperSection(BuildContext context) {
    return BlocBuilder<UpdateProfileCubit, UpdateProfileState>(
      buildWhen: (prev, curr) =>
          prev.isAvatarPickerOpen != curr.isAvatarPickerOpen ||
          prev.selectedAvatarAsset != curr.selectedAvatarAsset,
      builder: (_, state) => GestureDetector(
        behavior: HitTestBehavior.translucent,
        onTap: state.isAvatarPickerOpen
            ? () => _cubit.doAction(const ToggleAvatarPickerAction())
            : null,
        child: AnimatedOpacity(
          duration: const Duration(milliseconds: 200),
          opacity: state.isAvatarPickerOpen ? 0.3 : 1.0,
          child: AbsorbPointer(
            absorbing: state.isAvatarPickerOpen,
            child: Column(
              children: [
                Text(
                  context.locale.pickAvatar,
                  style: AppTypography.bodyMedium.copyWith(
                    color: AppColors.primary,
                    fontSize: 13.sp,
                  ),
                ),
                SizedBox(height: 16.h),
                GestureDetector(
                  onTap: () =>
                      _cubit.doAction(const ToggleAvatarPickerAction()),
                  child: CircleAvatar(
                    radius: 68.r,
                    backgroundColor: AppColors.surface,
                    backgroundImage: AssetImage(
                      resolveProfileAvatarAsset(state.selectedAvatarAsset),
                    ),
                  ),
                ),
                SizedBox(height: 28.h),
                _buildNameField(context),
                SizedBox(height: 16.h),
                _buildPhoneField(context),
                SizedBox(height: 12.h),
                _buildResetPasswordLink(context),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildNameField(BuildContext context) {
    return AppTextField(
      controller: _nameController,
      hintText: context.locale.name,
      prefixIcon: Icons.person_rounded,
      textInputAction: TextInputAction.next,
      validator: (v) => Validator.nameValidator(v, context.locale),
    );
  }

  Widget _buildPhoneField(BuildContext context) {
    return AppTextField(
      controller: _phoneController,
      hintText: context.locale.phoneNumber,
      prefixIcon: Icons.call_rounded,
      keyboardType: TextInputType.phone,
      textInputAction: TextInputAction.done,
      validator: (v) => Validator.phoneValidator(v, context.locale),
    );
  }

  Widget _buildResetPasswordLink(BuildContext context) {
    return Align(
      alignment: AlignmentDirectional.centerStart,
      child: TextButton(
        style: TextButton.styleFrom(
          padding: EdgeInsets.zero,
          minimumSize: Size.zero,
          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
        ),
        onPressed: () => _cubit.doAction(const SendResetPasswordAction()),
        child: Text(
          context.locale.resetPassword,
          style: AppTypography.titleMedium.copyWith(
            fontWeight: FontWeight.w400,
          ),
        ),
      ),
    );
  }

  Widget _buildBottomSection(BuildContext context) {
    return Padding(
      padding: EdgeInsetsDirectional.only(top: 20.h),
      child: BlocBuilder<UpdateProfileCubit, UpdateProfileState>(
        builder: (ctx, state) {
          if (state.isAvatarPickerOpen) {
            return AvatarPickerGrid(
              selectedAvatarAsset: state.selectedAvatarAsset,
              onAvatarSelected: (asset) =>
                  _cubit.doAction(SelectUpdateAvatarAction(asset)),
            );
          }
          return Column(
            children: [
              AppButton(
                label: context.locale.deleteAccount,
                backgroundColor: AppColors.red,
                foregroundColor: AppColors.white,
                isLoading: state.deleteResource.isLoading,
                isEnabled: !state.isAnyLoading,
                onPressed: _confirmDeleteAccount,
              ),
              SizedBox(height: 16.h),
              AppButton(
                label: context.locale.updateData,
                isLoading: state.updateResource.isLoading,
                isEnabled: !state.isAnyLoading,
                onPressed: _onUpdatePressed,
              ),
            ],
          );
        },
      ),
    );
  }
}
