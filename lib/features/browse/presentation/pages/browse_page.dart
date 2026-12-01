import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/common_ui/movie_card/movie_card.dart';
import '../../../../core/di/service_locator.dart';
import '../../../../core/routing/routes.dart';
import '../../../../core/theme/app_colors.dart';
import '../cubit/browse_cubit.dart';

class BrowsePage extends StatelessWidget {
  const BrowsePage({super.key});
  static const _genres = <String>[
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
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => sl<BrowseCubit>()..selectGenre('Action'),
      child: Scaffold(
        backgroundColor: AppColors.background,
        body: SafeArea(
          child: BlocBuilder<BrowseCubit, BrowseState>(
            builder: (context, state) => Column(
              children: [
                SizedBox(
                  height: 56,
                  child: ListView.separated(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 8,
                    ),
                    scrollDirection: Axis.horizontal,
                    itemCount: _genres.length,
                    separatorBuilder: (_, _) => const SizedBox(width: 8),
                    itemBuilder: (context, index) {
                      final name = _genres[index];
                      final selected = name == state.genreId;
                      return OutlinedButton(
                        onPressed: () =>
                            context.read<BrowseCubit>().selectGenre(name),
                        style: OutlinedButton.styleFrom(
                          backgroundColor: selected
                              ? AppColors.primary
                              : AppColors.background,
                          foregroundColor: selected
                              ? Colors.black
                              : AppColors.primary,
                          side: const BorderSide(
                            color: AppColors.primary,
                            width: 2,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16),
                          ),
                          padding: const EdgeInsets.symmetric(horizontal: 16),
                        ),
                        child: Text(
                          name,
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                      );
                    },
                  ),
                ),
                Expanded(child: _content(context, state)),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _content(BuildContext context, BrowseState state) {
    if (state.loading) return const Center(child: CircularProgressIndicator());
    if (state.error != null) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Padding(
              padding: const EdgeInsets.all(16),
              child: Text(state.error!, textAlign: TextAlign.center),
            ),
            TextButton(
              onPressed: () =>
                  context.read<BrowseCubit>().selectGenre(state.genreId),
              child: const Text('Retry'),
            ),
          ],
        ),
      );
    }
    if (state.movies.isEmpty) {
      return const Center(child: Text('No movies found'));
    }
    return NotificationListener<ScrollNotification>(
      onNotification: (notification) {
        if (notification.metrics.extentAfter < 300) {
          context.read<BrowseCubit>().loadMore();
        }
        return false;
      },
      child: LayoutBuilder(
        builder: (context, constraints) {
          final columns = (constraints.maxWidth / 170).floor().clamp(2, 6);
          return GridView.builder(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: columns,
              crossAxisSpacing: 14,
              mainAxisSpacing: 8,
              childAspectRatio: 2 / 3,
            ),
            itemCount: state.movies.length + (state.loadingMore ? 1 : 0),
            itemBuilder: (context, index) {
              if (index == state.movies.length) {
                return const Center(child: CircularProgressIndicator());
              }
              final movie = state.movies[index];
              return MovieCard(
                movie: movie,
                onTap: () => Navigator.of(context).pushNamed(
                  Routes.movieDetails,
                  arguments: movie,
                ),
              );
            },
          );
        },
      ),
    );
  }
}
