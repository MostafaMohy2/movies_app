import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../../core/theme/app_colors.dart';

class MovieDetailsShimmer extends StatefulWidget {
  const MovieDetailsShimmer({super.key});

  @override
  State<MovieDetailsShimmer> createState() => _MovieDetailsShimmerState();
}

class _MovieDetailsShimmerState extends State<MovieDetailsShimmer>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _animation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1400),
    )..repeat(reverse: true);
    _animation = Tween<double>(
      begin: 0.35,
      end: 0.75,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeInOut));
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Widget _box({
    double? width,
    required double height,
    double borderRadius = 12,
  }) {
    return AnimatedBuilder(
      animation: _animation,
      builder: (context, _) {
        return Container(
          width: width,
          height: height,
          decoration: BoxDecoration(
            color: AppColors.surface.withValues(alpha: _animation.value),
            borderRadius: BorderRadius.circular(borderRadius),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      physics: const NeverScrollableScrollPhysics(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _box(width: double.infinity, height: 460.h, borderRadius: 0),
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 16.h),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _box(
                  width: double.infinity,
                  height: 50.h,
                  borderRadius: 14.r,
                ),
                SizedBox(height: 16.h),
                Row(
                  children: [
                    Expanded(child: _box(height: 44.h, borderRadius: 16.r)),
                    SizedBox(width: 12.w),
                    Expanded(child: _box(height: 44.h, borderRadius: 16.r)),
                    SizedBox(width: 12.w),
                    Expanded(child: _box(height: 44.h, borderRadius: 16.r)),
                  ],
                ),
                SizedBox(height: 24.h),
                _box(width: 130.w, height: 22.h, borderRadius: 6.r),
                SizedBox(height: 12.h),
                _box(
                  width: double.infinity,
                  height: 150.h,
                  borderRadius: 16.r,
                ),
                SizedBox(height: 12.h),
                _box(
                  width: double.infinity,
                  height: 150.h,
                  borderRadius: 16.r,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
