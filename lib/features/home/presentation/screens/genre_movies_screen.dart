import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/common_ui/movie_card/movie_card.dart';
import '../../../../core/di/service_locator.dart';
import '../../../../core/entities/movie_entity.dart';
import '../../../../core/routing/routes.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';
import '../cubit/genre_movies_cubit.dart';
import '../cubit/genre_movies_state.dart';

class GenreMoviesArgs {
  final String genre;
  final List<MovieEntity> initialMovies;

  const GenreMoviesArgs({required this.genre, this.initialMovies = const []});
}

class GenreMoviesScreen extends StatelessWidget {
  final String genre;
  final List<MovieEntity> initialMovies;

  const GenreMoviesScreen({
    super.key,
    required this.genre,
    this.initialMovies = const [],
  });

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) =>
          sl<GenreMoviesCubit>()..init(genre, initialMovies: initialMovies),
      child: _GenreMoviesView(genre: genre),
    );
  }
}

class _GenreMoviesView extends StatefulWidget {
  final String genre;

  const _GenreMoviesView({required this.genre});

  @override
  State<_GenreMoviesView> createState() => _GenreMoviesViewState();
}

class _GenreMoviesViewState extends State<_GenreMoviesView> {
  late final ScrollController _scrollController;

  @override
  void initState() {
    super.initState();
    _scrollController = ScrollController()..addListener(_onScroll);
  }

  @override
  void dispose() {
    _scrollController
      ..removeListener(_onScroll)
      ..dispose();
    super.dispose();
  }

  void _onScroll() {
    if (!_scrollController.hasClients) return;
    final position = _scrollController.position;
    if (position.pixels >= position.maxScrollExtent - 300) {
      context.read<GenreMoviesCubit>().loadNextPage();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        elevation: 0,
        iconTheme: const IconThemeData(color: AppColors.textPrimary),
        title: Text(widget.genre, style: AppTypography.headingMedium),
        centerTitle: true,
      ),
      body: BlocBuilder<GenreMoviesCubit, GenreMoviesState>(
        builder: (context, state) {
          if (state.isLoading && state.movies.isEmpty) {
            return const Center(
              child: CircularProgressIndicator(
                strokeWidth: 2,
                valueColor: AlwaysStoppedAnimation<Color>(AppColors.primary),
              ),
            );
          }

          if (state.errorMessage != null && state.movies.isEmpty) {
            return _GenreErrorView(
              message: state.errorMessage!,
              onRetry: () => context.read<GenreMoviesCubit>().refresh(),
            );
          }

          if (state.movies.isEmpty) {
            return Center(
              child: Text(
                'No ${widget.genre} movies found.',
                style: AppTypography.bodyLarge.copyWith(
                  color: AppColors.textSecondary,
                ),
              ),
            );
          }

          return RefreshIndicator(
            color: AppColors.primary,
            backgroundColor: AppColors.surface,
            onRefresh: () => context.read<GenreMoviesCubit>().refresh(),
            child: LayoutBuilder(
              builder: (context, constraints) {
                final crossAxisCount = constraints.maxWidth >= 600 ? 3 : 2;
                return CustomScrollView(
                  controller: _scrollController,
                  physics: const AlwaysScrollableScrollPhysics(),
                  slivers: [
                    SliverPadding(
                      padding: const EdgeInsets.all(16),
                      sliver: SliverGrid(
                        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: crossAxisCount,
                          childAspectRatio: 2 / 3,
                          crossAxisSpacing: 16,
                          mainAxisSpacing: 16,
                        ),
                        delegate: SliverChildBuilderDelegate((context, index) {
                          final movie = state.movies[index];
                          return MovieCard(
                            movie: movie,
                            borderRadius: 16,
                            onTap: () {
                              Navigator.pushNamed(
                                context,
                                Routes.movieDetails,
                                arguments: movie,
                              );
                            },
                          );
                        }, childCount: state.movies.length),
                      ),
                    ),
                    if (state.isLoadingMore)
                      const SliverToBoxAdapter(
                        child: Padding(
                          padding: EdgeInsets.symmetric(vertical: 20),
                          child: Center(
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              valueColor: AlwaysStoppedAnimation<Color>(
                                AppColors.primary,
                              ),
                            ),
                          ),
                        ),
                      )
                    else if (state.paginationErrorMessage != null)
                      SliverToBoxAdapter(
                        child: Padding(
                          padding: const EdgeInsets.symmetric(vertical: 16),
                          child: Center(
                            child: TextButton.icon(
                              onPressed: () => context
                                  .read<GenreMoviesCubit>()
                                  .loadNextPage(),
                              icon: const Icon(
                                Icons.refresh_rounded,
                                color: AppColors.primary,
                              ),
                              label: Text(
                                'Tap to retry loading more',
                                style: AppTypography.bodyMedium.copyWith(
                                  color: AppColors.primary,
                                ),
                              ),
                            ),
                          ),
                        ),
                      )
                    else
                      const SliverToBoxAdapter(child: SizedBox(height: 16)),
                  ],
                );
              },
            ),
          );
        },
      ),
    );
  }
}

class _GenreErrorView extends StatelessWidget {
  final String message;
  final VoidCallback onRetry;

  const _GenreErrorView({required this.message, required this.onRetry});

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
