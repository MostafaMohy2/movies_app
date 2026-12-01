import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:movies_app/core/common_ui/movie_card/movie_card.dart';
import 'package:movies_app/core/di/service_locator.dart';
import 'package:movies_app/core/l10n/app_localizations.dart';
import 'package:movies_app/core/routing/routes.dart';
import 'package:movies_app/core/theme/app_colors.dart';
import '../cubit/search_cubit.dart';

class SearchPage extends StatefulWidget {
  const SearchPage({super.key});
  @override
  State<SearchPage> createState() => _SearchPageState();
}

class _SearchPageState extends State<SearchPage> {
  final cubit = sl<SearchCubit>();
  final scrollController = ScrollController();
  late final StreamSubscription<SearchNavigationAction> subscription;
  @override
  void initState() {
    super.initState();
    subscription = cubit.navigation.listen((action) {
      switch (action) {
        case OpenMovieDetails(:final id):
          Navigator.pushNamed(context, Routes.movieDetails, arguments: id);
      }
    });
    scrollController.addListener(_onScroll);
  }

  void _onScroll() {
    if (scrollController.position.extentAfter < 300 &&
        !cubit.state.loadMoreError) {
      cubit.doAction(SearchLoadMore());
    }
  }

  @override
  void dispose() {
    subscription.cancel();
    scrollController.dispose();
    cubit.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context)!;
    return BlocProvider.value(
      value: cubit,
      child: Scaffold(
        backgroundColor: AppColors.background,
        appBar: AppBar(title: Text(strings.searchHint)),
        body: SafeArea(
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 8,
                ),
                child: TextField(
                  onChanged: (value) =>
                      cubit.doAction(SearchQueryChanged(value)),
                  textInputAction: TextInputAction.search,
                  decoration: InputDecoration(
                    hintText: strings.searchHint,
                    prefixIcon: const Icon(
                      Icons.search,
                      color: AppColors.white,
                    ),
                    filled: true,
                    fillColor: AppColors.surface,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                      borderSide: BorderSide.none,
                    ),
                  ),
                ),
              ),
              Expanded(
                child: BlocBuilder<SearchCubit, SearchState>(
                  builder: (context, state) {
                    if (state.results.isLoading) return const _SearchShimmer();
                    if (state.results.isError)
                      return Center(
                        child: TextButton(
                          onPressed: () => cubit.doAction(SearchRetry()),
                          child: Text(strings.retry),
                        ),
                      );
                    final movies = state.results.data ?? [];
                    if (movies.isEmpty)
                      return Center(
                        child: Image.asset(
                          'assets/images/empty.png',
                          width: 120,
                          semanticLabel: state.query.isEmpty
                              ? strings.searchHint
                              : strings.noMoviesFound,
                        ),
                      );
                    return Column(
                      children: [
                        Expanded(
                          child: LayoutBuilder(
                            builder: (context, constraints) => GridView.builder(
                              controller: scrollController,
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 8,
                              ),
                              gridDelegate:
                                  SliverGridDelegateWithFixedCrossAxisCount(
                                    crossAxisCount: (constraints.maxWidth / 170)
                                        .floor()
                                        .clamp(2, 6),
                                    crossAxisSpacing: 14,
                                    mainAxisSpacing: 8,
                                    childAspectRatio: 2 / 3,
                                  ),
                              itemCount: movies.length,
                              itemBuilder: (_, index) => MovieCard(
                                key: ValueKey(movies[index].id),
                                movie: movies[index],
                                onTap: () => cubit.doAction(
                                  SearchMovieSelected(movies[index].id),
                                ),
                              ),
                            ),
                          ),
                        ),
                        if (state.loadingMore)
                          const Padding(
                            padding: EdgeInsets.all(12),
                            child: CircularProgressIndicator(),
                          ),
                        if (state.loadMoreError)
                          TextButton(
                            onPressed: () => cubit.doAction(SearchLoadMore()),
                            child: Text(strings.retry),
                          ),
                      ],
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SearchShimmer extends StatefulWidget {
  const _SearchShimmer();
  @override
  State<_SearchShimmer> createState() => _SearchShimmerState();
}

class _SearchShimmerState extends State<_SearchShimmer>
    with SingleTickerProviderStateMixin {
  late final controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1200),
  )..repeat(reverse: true);
  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: controller,
    builder: (context, _) => GridView.builder(
      physics: const NeverScrollableScrollPhysics(),
      padding: const EdgeInsets.all(10),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        crossAxisSpacing: 14,
        mainAxisSpacing: 8,
        childAspectRatio: 2 / 3,
      ),
      itemCount: 6,
      itemBuilder: (_, index) => DecoratedBox(
        decoration: BoxDecoration(
          color: AppColors.surface.withValues(
            alpha: 0.35 + controller.value * 0.5,
          ),
          borderRadius: BorderRadius.circular(16),
        ),
      ),
    ),
  );
}
