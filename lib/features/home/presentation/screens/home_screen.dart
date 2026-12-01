import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/di/service_locator.dart';
import '../../../../core/routing/routes.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';
import '../cubit/home_cubit.dart';
import '../cubit/home_state.dart';
import '../widgets/available_now_carousel.dart';
import '../widgets/genre_movies_section.dart';
import '../widgets/home_backdrop_background.dart';
import '../widgets/home_shimmer.dart';
import 'genre_movies_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => sl<HomeCubit>()..initHome(),
      child: const _HomeScreenContent(),
    );
  }
}

class _HomeScreenContent extends StatelessWidget {
  const _HomeScreenContent();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: BlocBuilder<HomeCubit, HomeState>(
        builder: (context, state) {
          final isCarouselLoading = state.availableNowResource.isLoading;

          if (isCarouselLoading && state.availableNowResource.data == null) {
            return const SafeArea(child: HomeShimmer());
          }

          if (state.availableNowResource.isError &&
              (state.availableNowResource.data?.isEmpty ?? true)) {
            return _HomeErrorView(
              message:
                  state.availableNowResource.message ??
                  'Failed to load movies. Please check your connection.',
              onRetry: () => context.read<HomeCubit>().initHome(),
            );
          }

          final carouselMovies = state.availableNowResource.data ?? const [];
          final selectedBackdrop =
              (carouselMovies.isNotEmpty &&
                  state.selectedCarouselIndex < carouselMovies.length)
              ? carouselMovies[state.selectedCarouselIndex].image
              : '';

          return Stack(
            children: [
              // 1. Dynamic Blurred Backdrop
              Positioned.fill(
                child: HomeBackdropBackground(imageUrl: selectedBackdrop),
              ),

              // 2. Scrollable Body
              SafeArea(
                bottom: false,
                child: RefreshIndicator(
                  color: AppColors.primary,
                  backgroundColor: AppColors.surface,
                  onRefresh: () => context.read<HomeCubit>().initHome(),
                  child: SingleChildScrollView(
                    physics: const AlwaysScrollableScrollPhysics(),
                    padding: const EdgeInsets.only(bottom: 110),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        // Available Now Carousel
                        AvailableNowCarousel(
                          movies: carouselMovies,
                          selectedIndex: state.selectedCarouselIndex,
                          onPageChanged: (index) {
                            context.read<HomeCubit>().onCarouselPageChanged(
                              index,
                            );
                          },
                        ),

                        // Genre Sections
                        for (final genre in HomeCubit.homeGenres) ...[
                          const SizedBox(height: 16),
                          _buildGenreSection(context, state, genre),
                        ],
                      ],
                    ),
                  ),
                ),
              ),

              // 3. Floating Bottom Navigation Bar
              Positioned(
                left: 20,
                right: 20,
                bottom: 24,
                child: _HomeBottomNavBar(
                  currentIndex: state.currentBottomNavIndex,
                  onTap: (index) {
                    if (index == 1) {
                      Navigator.pushNamed(context, Routes.search);
                      return;
                    }
                    if (index == 2) {
                      Navigator.pushNamed(context, Routes.browse);
                      return;
                    }
                    if (index == 3) {
                      Navigator.pushNamed(context, Routes.profile);
                      return;
                    }
                    context.read<HomeCubit>().onBottomNavTapped(index);
                  },
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildGenreSection(
    BuildContext context,
    HomeState state,
    String genre,
  ) {
    final resource = state.genreMoviesMap[genre];
    final movies = resource?.data ?? const [];
    final isLoading = resource?.isLoading ?? false;

    if (isLoading && movies.isEmpty) {
      return const Padding(
        padding: EdgeInsets.symmetric(vertical: 24),
        child: Center(
          child: CircularProgressIndicator(
            strokeWidth: 2,
            valueColor: AlwaysStoppedAnimation<Color>(AppColors.primary),
          ),
        ),
      );
    }

    if (movies.isEmpty) {
      return const SizedBox.shrink();
    }

    return GenreMoviesSection(
      title: genre,
      movies: movies,
      onSeeMore: () {
        Navigator.pushNamed(
          context,
          Routes.genreMovies,
          arguments: GenreMoviesArgs(genre: genre, initialMovies: movies),
        );
      },
    );
  }
}

class _HomeErrorView extends StatelessWidget {
  final String message;
  final VoidCallback onRetry;

  const _HomeErrorView({required this.message, required this.onRetry});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.error_outline_rounded,
              color: AppColors.actionRed,
              size: 48,
            ),
            const SizedBox(height: 12),
            Text(
              message,
              style: AppTypography.bodyLarge.copyWith(
                color: AppColors.textSecondary,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: onRetry,
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                foregroundColor: AppColors.black,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: const Text('Retry'),
            ),
          ],
        ),
      ),
    );
  }
}

class _HomeBottomNavBar extends StatelessWidget {
  final int currentIndex;
  final ValueChanged<int> onTap;

  const _HomeBottomNavBar({required this.currentIndex, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 64,
      decoration: BoxDecoration(
        color: AppColors.navBarBackground.withValues(alpha: 0.95),
        borderRadius: BorderRadius.circular(32),
        border: Border.all(
          color: AppColors.white.withValues(alpha: 0.08),
          width: 0.8,
        ),
        boxShadow: [
          BoxShadow(
            color: AppColors.black.withValues(alpha: 0.5),
            blurRadius: 20,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _NavBarItem(
            icon: Icons.home_rounded,
            isSelected: currentIndex == 0,
            onTap: () => onTap(0),
          ),
          _NavBarItem(
            icon: Icons.search_rounded,
            isSelected: currentIndex == 1,
            onTap: () => onTap(1),
          ),
          _NavBarItem(
            icon: Icons.explore_outlined,
            isSelected: currentIndex == 2,
            onTap: () => onTap(2),
          ),
          _NavBarItem(
            icon: Icons.person_outline_rounded,
            isSelected: currentIndex == 3,
            onTap: () => onTap(3),
          ),
        ],
      ),
    );
  }
}

class _NavBarItem extends StatelessWidget {
  final IconData icon;
  final bool isSelected;
  final VoidCallback onTap;

  const _NavBarItem({
    required this.icon,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return IconButton(
      onPressed: onTap,
      splashRadius: 24,
      icon: Icon(
        icon,
        color: isSelected ? AppColors.primary : AppColors.textSecondary,
        size: 26,
      ),
    );
  }
}
