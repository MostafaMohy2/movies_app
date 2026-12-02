import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/common_ui/movie_card/movie_card.dart';
import '../../../../core/di/service_locator.dart';
import '../../../../core/l10n/app_localizations.dart';
import '../../../../core/routing/routes.dart';
import '../../../../core/theme/app_colors.dart';
import '../cubit/browse_cubit.dart';

class BrowsePage extends StatefulWidget {
  const BrowsePage({super.key});
  @override
  State<BrowsePage> createState() => _BrowsePageState();
}

class _BrowsePageState extends State<BrowsePage>
    with SingleTickerProviderStateMixin {
  final cubit = sl<BrowseCubit>();
  late final StreamSubscription<BrowseNavigationAction> subscription;
  late final AnimationController shimmer;
  static const genres = [
    'Action',
    'Adventure',
    'Animation',
    'Comedy',
    'Crime',
    'Drama',
    'Horror',
    'Sci-Fi',
    'Thriller',
  ];
  @override
  void initState() {
    super.initState();
    shimmer = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1400),
    )..repeat(reverse: true);
    subscription = cubit.navigation.listen((action) {
      if (!mounted) return;
      switch (action) {
        case OpenMovieDetails(:final movie):
          Navigator.pushNamed(context, Routes.movieDetails, arguments: movie);
      }
    });
    cubit.doAction(SelectGenre('Action'));
  }

  @override
  void dispose() {
    subscription.cancel();
    cubit.close();
    shimmer.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    final labels = [
      l.genreAction,
      l.genreAdventure,
      l.genreAnimation,
      l.genreComedy,
      l.genreCrime,
      l.genreDrama,
      l.genreHorror,
      l.genreSciFi,
      l.genreThriller,
    ];
    return BlocProvider.value(
      value: cubit,
      child: Scaffold(
        backgroundColor: AppColors.background,
        appBar: AppBar(
          title: Text(l.browse),
          leading: IconButton(
            tooltip: l.back,
            icon: const BackButtonIcon(),
            onPressed: () => Navigator.pop(context),
          ),
        ),
        body: SafeArea(
          child: BlocBuilder<BrowseCubit, BrowseState>(
            builder: (context, state) => Column(
              children: [
                SizedBox(
                  height: 56,
                  child: ListView.separated(
                    padding: const EdgeInsetsDirectional.symmetric(
                      horizontal: 10,
                      vertical: 8,
                    ),
                    scrollDirection: Axis.horizontal,
                    itemCount: genres.length,
                    separatorBuilder: (_, _) => const SizedBox(width: 8),
                    itemBuilder: (context, index) {
                      final selected = genres[index] == state.genre;
                      return OutlinedButton(
                        onPressed: () =>
                            cubit.doAction(SelectGenre(genres[index])),
                        style: OutlinedButton.styleFrom(
                          backgroundColor: selected
                              ? AppColors.primary
                              : AppColors.background,
                          foregroundColor: selected
                              ? AppColors.black
                              : AppColors.primary,
                          side: const BorderSide(
                            color: AppColors.primary,
                            width: 2,
                          ),
                        ),
                        child: Text(labels[index]),
                      );
                    },
                  ),
                ),
                Expanded(child: content(context, state)),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget content(BuildContext context, BrowseState state) {
    final l = AppLocalizations.of(context)!;
    if (state.movies.isLoading || state.movies.isInitial) return skeleton();
    if (state.movies.isError) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(l.errorLoadingMovies),
            TextButton(
              onPressed: () => cubit.doAction(SelectGenre(state.genre)),
              child: Text(l.retry),
            ),
          ],
        ),
      );
    }
    final movies = state.movies.data ?? [];
    if (movies.isEmpty) return Center(child: Text(l.noMoviesFound));
    return NotificationListener<ScrollNotification>(
      onNotification: (n) {
        if (n.metrics.extentAfter < 300 && !state.moreFailed) {
          cubit.doAction(LoadMore());
        }
        return false;
      },
      child: LayoutBuilder(
        builder: (context, constraints) {
          final columns = (constraints.maxWidth / 170).floor().clamp(2, 6);
          return CustomScrollView(
            slivers: [
              SliverPadding(
                padding: const EdgeInsetsDirectional.symmetric(
                  horizontal: 10,
                  vertical: 8,
                ),
                sliver: SliverGrid.builder(
                  gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: columns,
                    crossAxisSpacing: 14,
                    mainAxisSpacing: 8,
                    childAspectRatio: 2 / 3,
                  ),
                  itemCount: movies.length,
                  itemBuilder: (context, index) {
                    final movie = movies[index];
                    return MovieCard(
                      key: ValueKey(movie.id),
                      movie: movie,
                      onTap: () => cubit.doAction(OpenMovie(movie)),
                    );
                  },
                ),
              ),
              if (state.loadingMore)
                SliverToBoxAdapter(
                  child: SizedBox(height: 80, child: skeleton()),
                ),
              if (state.moreFailed)
                SliverToBoxAdapter(
                  child: Center(
                    child: TextButton(
                      onPressed: () => cubit.doAction(LoadMore()),
                      child: Text(l.retry),
                    ),
                  ),
                ),
            ],
          );
        },
      ),
    );
  }

  Widget skeleton() => AnimatedBuilder(
    animation: shimmer,
    builder: (context, _) => GridView.builder(
      physics: const NeverScrollableScrollPhysics(),
      padding: const EdgeInsetsDirectional.symmetric(
        horizontal: 10,
        vertical: 8,
      ),
      gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
        maxCrossAxisExtent: 170,
        crossAxisSpacing: 14,
        mainAxisSpacing: 8,
        childAspectRatio: 2 / 3,
      ),
      itemCount: 8,
      itemBuilder: (_, _) => DecoratedBox(
        decoration: BoxDecoration(
          color: AppColors.surface.withValues(
            alpha: 0.35 + shimmer.value * 0.4,
          ),
          borderRadius: BorderRadius.circular(16),
        ),
      ),
    ),
  );
}
