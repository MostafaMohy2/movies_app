import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../../core/di/service_locator.dart';
import '../../../../core/entities/movie_entity.dart';
import '../../../../core/network/resources.dart';
import '../../../../core/theme/app_colors.dart';
import '../../domain/entities/movie_details_entity.dart';
import '../cubit/movie_details_cubit.dart';
import '../cubit/movie_details_state.dart';
import '../widgets/movie_details_hero.dart';
import '../widgets/movie_details_sections.dart';
import '../widgets/movie_details_shimmer.dart';
import '../widgets/movie_details_stats_row.dart';

class MovieDetailsScreen extends StatelessWidget {
  final int movieId;

  /// Optional hook for the Watchlist feature to sync bookmark taps.
  final VoidCallback? onBookmarkTap;

  /// Optional hook for the History / Player feature to handle Watch taps.
  final VoidCallback? onWatchTap;

  const MovieDetailsScreen({
    super.key,
    required this.movieId,
    this.onBookmarkTap,
    this.onWatchTap,
  });

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => sl<MovieDetailsCubit>()..loadMovieDetails(movieId),
      child: _MovieDetailsView(
        movieId: movieId,
        onBookmarkTap: onBookmarkTap,
        onWatchTap: onWatchTap,
      ),
    );
  }
}

class _MovieDetailsView extends StatelessWidget {
  final int movieId;
  final VoidCallback? onBookmarkTap;
  final VoidCallback? onWatchTap;

  const _MovieDetailsView({
    required this.movieId,
    this.onBookmarkTap,
    this.onWatchTap,
  });

  void _handleWatchAction(BuildContext context) {
    if (onWatchTap != null) {
      onWatchTap!();
      return;
    }
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Playback will be connected soon.'),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: BlocConsumer<MovieDetailsCubit, MovieDetailsState>(
        listenWhen: (prev, curr) =>
            curr.bookmarkError != null &&
            curr.bookmarkError != prev.bookmarkError,
        listener: (context, state) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(state.bookmarkError!),
              behavior: SnackBarBehavior.floating,
            ),
          );
        },
        builder: (context, state) {
          final details = state.detailsResource;
          return switch (details.status) {
            Status.initial || Status.loading => const MovieDetailsShimmer(),
            Status.error => _ErrorState(
              message: details.message ?? 'Failed to load movie details.',
              onRetry: () =>
                  context.read<MovieDetailsCubit>().loadMovieDetails(movieId),
            ),
            Status.success => _MovieDetailsContent(
              movie: details.data!,
              suggestionsResource: state.suggestionsResource,
              isBookmarked: state.isBookmarked,
              onBookmarkTap: () {
                context.read<MovieDetailsCubit>().toggleBookmark();
                onBookmarkTap?.call();
              },
              onWatchTap: () => _handleWatchAction(context),
            ),
          };
        },
      ),
    );
  }
}

class _MovieDetailsContent extends StatelessWidget {
  final MovieDetailsEntity movie;
  final Resources<List<MovieEntity>> suggestionsResource;
  final bool isBookmarked;
  final VoidCallback onBookmarkTap;
  final VoidCallback onWatchTap;

  const _MovieDetailsContent({
    required this.movie,
    required this.suggestionsResource,
    required this.isBookmarked,
    required this.onBookmarkTap,
    required this.onWatchTap,
  });

  @override
  Widget build(BuildContext context) {
    final similarMovies = suggestionsResource.data ?? const <MovieEntity>[];

    return SingleChildScrollView(
      padding: EdgeInsets.only(bottom: 32.h),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          MovieDetailsHero(
            movie: movie,
            isBookmarked: isBookmarked,
            onBackTap: () => Navigator.of(context).pop(),
            onBookmarkTap: onBookmarkTap,
            onPlayTap: onWatchTap,
          ),
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 16.w),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(height: 8.h),
                SizedBox(
                  width: double.infinity,
                  height: 52.h,
                  child: FilledButton(
                    style: FilledButton.styleFrom(
                      backgroundColor: AppColors.red,
                      foregroundColor: AppColors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14.r),
                      ),
                    ),
                    onPressed: onWatchTap,
                    child: Text(
                      'Watch',
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        color: AppColors.white,
                        fontWeight: FontWeight.bold,
                        fontSize: 18.sp,
                      ),
                    ),
                  ),
                ),
                SizedBox(height: 16.h),
                MovieDetailsStatsRow(
                  likeCount: movie.likeCount,
                  runtime: movie.runtime,
                  rating: movie.rating,
                ),
                if (movie.screenshots.isNotEmpty) ...[
                  SizedBox(height: 22.h),
                  MovieScreenshotsSection(screenshots: movie.screenshots),
                ],
                if (similarMovies.isNotEmpty) ...[
                  SizedBox(height: 22.h),
                  MovieSimilarSection(movies: similarMovies),
                ],
                if (movie.description.isNotEmpty) ...[
                  SizedBox(height: 22.h),
                  const MovieSectionTitle(title: 'Summary'),
                  SizedBox(height: 10.h),
                  Text(
                    movie.description,
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: AppColors.white.withValues(alpha: 0.9),
                      fontSize: 14.sp,
                      height: 1.5,
                    ),
                  ),
                ],
                if (movie.cast.isNotEmpty) ...[
                  SizedBox(height: 22.h),
                  MovieCastSection(cast: movie.cast),
                ],
                if (movie.genres.isNotEmpty) ...[
                  SizedBox(height: 22.h),
                  MovieGenresSection(genres: movie.genres),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ErrorState extends StatelessWidget {
  final String message;
  final VoidCallback onRetry;

  const _ErrorState({required this.message, required this.onRetry});

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.error_outline_rounded,
                color: AppColors.red,
                size: 48,
              ),
              const SizedBox(height: 12),
              Text(
                message,
                textAlign: TextAlign.center,
                style: Theme.of(
                  context,
                ).textTheme.bodyMedium?.copyWith(color: AppColors.white),
              ),
              const SizedBox(height: 16),
              FilledButton(
                style: FilledButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  foregroundColor: AppColors.black,
                ),
                onPressed: onRetry,
                child: const Text('Retry'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
