import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../../core/theme/app_colors.dart';

class MovieDetailsStatsRow extends StatelessWidget {
  final int likeCount;
  final int runtime;
  final double rating;

  const MovieDetailsStatsRow({
    super.key,
    required this.likeCount,
    required this.runtime,
    required this.rating,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: _StatPill(icon: Icons.favorite_rounded, value: '$likeCount'),
        ),
        SizedBox(width: 12.w),
        Expanded(
          child: _StatPill(icon: Icons.access_time_filled, value: '$runtime'),
        ),
        SizedBox(width: 12.w),
        Expanded(
          child: _StatPill(
            icon: Icons.star_rounded,
            value: rating.toStringAsFixed(1),
          ),
        ),
      ],
    );
  }
}

class _StatPill extends StatelessWidget {
  final IconData icon;
  final String value;

  const _StatPill({required this.icon, required this.value});

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 46.h,
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16.r),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, color: AppColors.primary, size: 22.sp),
          SizedBox(width: 8.w),
          Text(
            value,
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
              color: AppColors.white,
              fontWeight: FontWeight.bold,
              fontSize: 17.sp,
            ),
          ),
        ],
      ),
    );
  }
}
