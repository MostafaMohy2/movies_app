import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:movies_app/core/theme/app_colors.dart';
import 'package:movies_app/core/theme/app_typography.dart';
import 'package:movies_app/core/utils/build_context_extensions.dart';
import '../view/profile_states.dart';

class ProfileTabsBar extends StatelessWidget {
  final ProfileTab selectedTab;
  final ValueChanged<ProfileTab> onTabSelected;

  const ProfileTabsBar({
    super.key,
    required this.selectedTab,
    required this.onTabSelected,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      color: AppColors.surface.withValues(alpha: 0.65),
      child: Row(
        children: [
          Expanded(
            child: _TabButton(
              icon: Icons.format_list_bulleted_rounded,
              label: context.locale.watchList,
              isSelected: selectedTab == ProfileTab.watchList,
              onTap: () => onTabSelected(ProfileTab.watchList),
            ),
          ),
          Expanded(
            child: _TabButton(
              icon: Icons.folder_rounded,
              label: context.locale.history,
              isSelected: selectedTab == ProfileTab.history,
              onTap: () => onTabSelected(ProfileTab.history),
            ),
          ),
        ],
      ),
    );
  }
}

class _TabButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  const _TabButton({
    required this.icon,
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          SizedBox(height: 10.h),
          Icon(icon, color: AppColors.primary, size: 30.r),
          SizedBox(height: 6.h),
          Text(
            label,
            style: AppTypography.titleMedium.copyWith(
              fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400,
            ),
          ),
          SizedBox(height: 10.h),
          AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            height: 3.h,
            color: isSelected ? AppColors.primary : AppColors.transparent,
          ),
        ],
      ),
    );
  }
}
