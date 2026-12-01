import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:movies_app/core/routing/routes.dart';
import 'package:movies_app/core/theme/app_colors.dart';

class ProfileBottomNavBar extends StatelessWidget {
  const ProfileBottomNavBar({super.key});

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      top: false,
      child: Container(
        height: 58.h,
        margin: EdgeInsetsDirectional.fromSTEB(12.w, 0, 12.w, 10.h),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(16.r),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: [
            _NavIconButton(
              icon: Icons.home_rounded,
              isActive: false,
              onTap: () => Navigator.pushReplacementNamed(context, Routes.home),
            ),
            _NavIconButton(
              icon: Icons.search_rounded,
              isActive: false,
              onTap: () =>
                  Navigator.pushReplacementNamed(context, Routes.search),
            ),
            _NavIconButton(
              icon: Icons.explore_rounded,
              isActive: false,
              onTap: () =>
                  Navigator.pushReplacementNamed(context, Routes.browse),
            ),
            const _NavIconButton(
              icon: Icons.account_circle_rounded,
              isActive: true,
              onTap: null,
            ),
          ],
        ),
      ),
    );
  }
}

class _NavIconButton extends StatelessWidget {
  final IconData icon;
  final bool isActive;
  final VoidCallback? onTap;

  const _NavIconButton({
    required this.icon,
    required this.isActive,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return IconButton(
      onPressed: onTap,
      icon: Icon(
        icon,
        size: 26.r,
        color: isActive ? AppColors.primary : AppColors.white,
      ),
    );
  }
}
