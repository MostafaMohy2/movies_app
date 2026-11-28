import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:movies_app/core/theme/app_colors.dart';
import '../../../domain/entities/user_profile_entity.dart';

class AvatarPickerGrid extends StatelessWidget {
  final String selectedAvatarAsset;
  final ValueChanged<String> onAvatarSelected;

  const AvatarPickerGrid({
    super.key,
    required this.selectedAvatarAsset,
    required this.onAvatarSelected,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsetsDirectional.all(16.r),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(20.r),
      ),
      child: GridView.builder(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        itemCount: kProfileAvatarAssets.length,
        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 3,
          crossAxisSpacing: 14.w,
          mainAxisSpacing: 14.h,
        ),
        itemBuilder: (_, index) {
          final asset = kProfileAvatarAssets[index];
          final isSelected = asset == selectedAvatarAsset;
          return GestureDetector(
            onTap: () => onAvatarSelected(asset),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              padding: EdgeInsetsDirectional.all(8.r),
              decoration: BoxDecoration(
                color: isSelected
                    ? AppColors.primary.withValues(alpha: 0.45)
                    : AppColors.transparent,
                borderRadius: BorderRadius.circular(18.r),
                border: Border.all(
                  color: AppColors.primary,
                  width: isSelected ? 2 : 1,
                ),
              ),
              child: Image.asset(asset, fit: BoxFit.contain),
            ),
          );
        },
      ),
    );
  }
}
