import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors.dart';

class HomeShimmer extends StatefulWidget {
  const HomeShimmer({super.key});

  @override
  State<HomeShimmer> createState() => _HomeShimmerState();
}

class _HomeShimmerState extends State<HomeShimmer>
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

  Widget _buildPlaceholder({
    required double width,
    required double height,
    double borderRadius = 8,
  }) {
    return AnimatedBuilder(
      animation: _animation,
      builder: (context, child) {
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
        children: [
          const SizedBox(height: 20),

          // Available Now title shimmer
          _buildPlaceholder(width: 180, height: 28, borderRadius: 14),

          const SizedBox(height: 18),

          // Carousel cards shimmer (center large, side smaller)
          SizedBox(
            height: 300,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                _buildPlaceholder(width: 50, height: 230, borderRadius: 16),
                const SizedBox(width: 14),
                _buildPlaceholder(width: 190, height: 280, borderRadius: 20),
                const SizedBox(width: 14),
                _buildPlaceholder(width: 50, height: 230, borderRadius: 16),
              ],
            ),
          ),

          const SizedBox(height: 12),

          // Watch Now shimmer
          _buildPlaceholder(width: 140, height: 28, borderRadius: 14),

          const SizedBox(height: 24),

          // Section Header shimmer
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                _buildPlaceholder(width: 90, height: 20),
                _buildPlaceholder(width: 60, height: 16),
              ],
            ),
          ),

          const SizedBox(height: 12),

          // Horizontal cards shimmer
          SizedBox(
            height: 185,
            child: ListView.separated(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              scrollDirection: Axis.horizontal,
              itemCount: 4,
              separatorBuilder: (context, index) => const SizedBox(width: 12),
              itemBuilder: (context, index) =>
                  _buildPlaceholder(width: 122, height: 185, borderRadius: 16),
            ),
          ),
        ],
      ),
    );
  }
}
