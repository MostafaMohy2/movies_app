import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:movies_app/core/common_ui/buttons/app_button.dart';
import 'package:movies_app/core/theme/app_colors.dart';
import 'package:movies_app/core/theme/app_typography.dart';
import 'package:movies_app/core/utils/build_context_extensions.dart';

class ProfileHeader extends StatelessWidget {
  final String name;
  final String avatarAsset;
  final int watchListCount;
  final int historyCount;
  final bool isSigningOut;
  final VoidCallback onEditProfile;
  final VoidCallback onSignOut;

  const ProfileHeader({
    super.key,
    required this.name,
    required this.avatarAsset,
    required this.watchListCount,
    required this.historyCount,
    required this.isSigningOut,
    required this.onEditProfile,
    required this.onSignOut,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      color: AppColors.surface.withValues(alpha: 0.65),
      padding: EdgeInsetsDirectional.fromSTEB(20.w, 18.h, 20.w, 16.h),
      child: Column(
        children: [
          Row(
            children: [
              _AvatarAndName(name: name, avatarAsset: avatarAsset),
              SizedBox(width: 24.w),
              Expanded(
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    Expanded(
                      child: _StatCounter(
                        count: watchListCount,
                        label: context.locale.wishList,
                      ),
                    ),
                    Expanded(
                      child: _StatCounter(
                        count: historyCount,
                        label: context.locale.history,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          SizedBox(height: 22.h),
          Row(
            children: [
              Expanded(
                flex: 2,
                child: AppButton(
                  label: context.locale.editProfile,
                  height: 52.h,
                  onPressed: onEditProfile,
                ),
              ),
              SizedBox(width: 12.w),
              Expanded(
                flex: 1,
                child: AppButton(
                  label: context.locale.exit,
                  height: 52.h,
                  backgroundColor: AppColors.red,
                  foregroundColor: AppColors.white,
                  isLoading: isSigningOut,
                  trailing: Icon(
                    Icons.exit_to_app_rounded,
                    color: AppColors.white,
                    size: 20.r,
                  ),
                  onPressed: onSignOut,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _AvatarAndName extends StatelessWidget {
  final String name;
  final String avatarAsset;

  const _AvatarAndName({required this.name, required this.avatarAsset});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        CircleAvatar(
          radius: 48.r,
          backgroundColor: AppColors.surface,
          backgroundImage: AssetImage(avatarAsset),
        ),
        SizedBox(height: 12.h),
        ConstrainedBox(
          constraints: BoxConstraints(maxWidth: 120.w),
          child: Text(
            name.isEmpty ? '...' : name,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            textAlign: TextAlign.center,
            style: AppTypography.titleLarge.copyWith(
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
      ],
    );
  }
}

class _StatCounter extends StatelessWidget {
  final int count;
  final String label;

  const _StatCounter({required this.count, required this.label});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(
          '$count',
          style: AppTypography.headingLarge.copyWith(
            fontSize: 34.sp,
            fontWeight: FontWeight.bold,
          ),
        ),
        SizedBox(height: 8.h),
        Text(
          label,
          style: AppTypography.titleLarge.copyWith(fontWeight: FontWeight.w700),
        ),
      ],
    );
  }
}
