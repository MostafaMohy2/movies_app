import 'package:flutter/material.dart';
import '../../../../core/common_ui/movie_card/movie_card.dart';
import '../../../../core/entities/movie_entity.dart';
import '../../../../core/routing/routes.dart';
import '../../../../core/theme/app_colors.dart';

class AvailableNowCarousel extends StatefulWidget {
  final List<MovieEntity> movies;
  final ValueChanged<int> onPageChanged;
  final int selectedIndex;

  const AvailableNowCarousel({
    super.key,
    required this.movies,
    required this.onPageChanged,
    required this.selectedIndex,
  });

  @override
  State<AvailableNowCarousel> createState() => _AvailableNowCarouselState();
}

class _AvailableNowCarouselState extends State<AvailableNowCarousel> {
  late final PageController _pageController;

  @override
  void initState() {
    super.initState();
    _pageController = PageController(
      viewportFraction: 0.58,
      initialPage: widget.selectedIndex,
    );
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (widget.movies.isEmpty) {
      return const SizedBox.shrink();
    }

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        const SizedBox(height: 12),

        // Available Now Script Title Image
        Image.asset(
          'assets/images/available_now.png',
          height: 38,
          fit: BoxFit.contain,
          semanticLabel: 'Available Now',
        ),

        const SizedBox(height: 14),

        // 3D-Like Carousel
        SizedBox(
          height: 310,
          child: PageView.builder(
            controller: _pageController,
            itemCount: widget.movies.length,
            onPageChanged: widget.onPageChanged,
            itemBuilder: (context, index) {
              final movie = widget.movies[index];
              return AnimatedBuilder(
                animation: _pageController,
                builder: (context, child) {
                  double value = 0.0;
                  if (_pageController.position.haveDimensions) {
                    value = index - (_pageController.page ?? 0);
                    value = (1 - (value.abs() * 0.22)).clamp(0.78, 1.0);
                  } else {
                    value = index == widget.selectedIndex ? 1.0 : 0.82;
                  }

                  final isFocused = index == widget.selectedIndex;

                  return Center(
                    child: Transform.scale(
                      scale: value,
                      child: Container(
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(20),
                          boxShadow: isFocused
                              ? [
                                  BoxShadow(
                                    color: AppColors.black.withValues(
                                      alpha: 0.6,
                                    ),
                                    blurRadius: 18,
                                    offset: const Offset(0, 8),
                                  ),
                                ]
                              : null,
                        ),
                        child: MovieCard(
                          movie: movie,
                          borderRadius: 20,
                          onTap: () {
                            Navigator.pushNamed(
                              context,
                              Routes.movieDetails,
                              arguments: movie,
                            );
                          },
                        ),
                      ),
                    ),
                  );
                },
              );
            },
          ),
        ),

        const SizedBox(height: 8),

        // Watch Now Script Action Image
        Image.asset(
          'assets/images/watch_now.png',
          height: 48,
          fit: BoxFit.contain,
          semanticLabel: 'Watch Now',
        ),
      ],
    );
  }
}
