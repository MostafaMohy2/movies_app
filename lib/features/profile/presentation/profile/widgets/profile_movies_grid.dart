import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:movies_app/core/common_ui/movie_card/movie_card.dart';
import 'package:movies_app/core/network/resources.dart';
import 'package:movies_app/core/routing/routes.dart';
import 'package:movies_app/core/theme/app_colors.dart';
import '../../../domain/entities/profile_movie_entity.dart';

class ProfileMoviesGrid extends StatelessWidget {
  final Resources<List<ProfileMovieEntity>> resource;
  final VoidCallback? onMovieReturned;

  const ProfileMoviesGrid({
    super.key,
    required this.resource,
    this.onMovieReturned,
  });

  @override
  Widget build(BuildContext context) {
    if (resource.isLoading && (resource.data?.isEmpty ?? true)) {
      return const Center(
        child: CircularProgressIndicator(color: AppColors.primary),
      );
    }

    final movies = resource.data ?? const <ProfileMovieEntity>[];
    if (movies.isEmpty) {
      return Center(
        child: Image.asset(
          'assets/images/Empty 1.png',
          width: 124.w,
          height: 124.h,
          fit: BoxFit.contain,
        ),
      );
    }

    return GridView.builder(
      padding: EdgeInsetsDirectional.all(16.r),
      itemCount: movies.length,
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 3,
        childAspectRatio: 2 / 3,
        crossAxisSpacing: 12.w,
        mainAxisSpacing: 12.h,
      ),
      itemBuilder: (context, index) {
        final movie = movies[index];
        return MovieCard(
          movie: movie.toMovieEntity(),
          onTap: () async {
            await Navigator.pushNamed(
              context,
              Routes.movieDetails,
              arguments: movie.movieId,
            );
            onMovieReturned?.call();
          },
        );
      },
    );
  }
}
