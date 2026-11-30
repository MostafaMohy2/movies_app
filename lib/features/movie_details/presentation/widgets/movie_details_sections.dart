import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../../core/common_ui/movie_card/movie_card.dart';
import '../../../../core/entities/movie_entity.dart';
import '../../../../core/routing/routes.dart';
import '../../../../core/theme/app_colors.dart';
import '../../domain/entities/movie_details_entity.dart';

class MovieSectionTitle extends StatelessWidget {
  final String title;

  const MovieSectionTitle({super.key, required this.title});

  @override
  Widget build(BuildContext context) {
    return Text(
      title,
      style: Theme.of(context).textTheme.titleLarge?.copyWith(
        color: AppColors.white,
        fontWeight: FontWeight.bold,
        fontSize: 20.sp,
      ),
    );
  }
}

class MovieScreenshotsSection extends StatelessWidget {
  final List<String> screenshots;

  const MovieScreenshotsSection({super.key, required this.screenshots});

  @override
  Widget build(BuildContext context) {
    if (screenshots.isEmpty) return const SizedBox.shrink();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const MovieSectionTitle(title: 'Screen Shots'),
        SizedBox(height: 12.h),
        for (var i = 0; i < screenshots.length; i++) ...[
          ClipRRect(
            borderRadius: BorderRadius.circular(16.r),
            child: AspectRatio(
              aspectRatio: 16 / 9,
              child: CachedNetworkImage(
                imageUrl: screenshots[i],
                fit: BoxFit.cover,
                width: double.infinity,
                placeholder: (context, _) =>
                    Container(color: AppColors.surface),
                errorWidget: (context, _, _) => Container(
                  color: AppColors.surface,
                  child: const Icon(
                    Icons.broken_image_outlined,
                    color: AppColors.textSecondary,
                  ),
                ),
              ),
            ),
          ),
          if (i < screenshots.length - 1) SizedBox(height: 12.h),
        ],
      ],
    );
  }
}

class MovieSimilarSection extends StatelessWidget {
  final List<MovieEntity> movies;

  const MovieSimilarSection({super.key, required this.movies});

  @override
  Widget build(BuildContext context) {
    if (movies.isEmpty) return const SizedBox.shrink();

    final displayMovies = movies.take(4).toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const MovieSectionTitle(title: 'Similar'),
        SizedBox(height: 12.h),
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          padding: EdgeInsets.zero,
          itemCount: displayMovies.length,
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            mainAxisSpacing: 14.h,
            crossAxisSpacing: 14.w,
            childAspectRatio: 2 / 3,
          ),
          itemBuilder: (context, index) {
            final movie = displayMovies[index];
            return MovieCard(
              movie: movie,
              onTap: () {
                Navigator.pushNamed(
                  context,
                  Routes.movieDetails,
                  arguments: movie,
                );
              },
            );
          },
        ),
      ],
    );
  }
}

class MovieCastSection extends StatelessWidget {
  final List<CastEntity> cast;

  const MovieCastSection({super.key, required this.cast});

  @override
  Widget build(BuildContext context) {
    if (cast.isEmpty) return const SizedBox.shrink();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const MovieSectionTitle(title: 'Cast'),
        SizedBox(height: 12.h),
        for (var i = 0; i < cast.length; i++) ...[
          _CastCard(member: cast[i]),
          if (i < cast.length - 1) SizedBox(height: 10.h),
        ],
      ],
    );
  }
}

class _CastCard extends StatelessWidget {
  final CastEntity member;

  const _CastCard({required this.member});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(10.w),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16.r),
      ),
      child: Row(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(12.r),
            child: member.imageUrl.isNotEmpty
                ? CachedNetworkImage(
                    imageUrl: member.imageUrl,
                    width: 62.w,
                    height: 62.w,
                    fit: BoxFit.cover,
                    placeholder: (context, _) => Container(
                      width: 62.w,
                      height: 62.w,
                      color: AppColors.surfaceLight,
                    ),
                    errorWidget: (context, _, _) => _fallbackAvatar(),
                  )
                : _fallbackAvatar(),
          ),
          SizedBox(width: 12.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Name : ${member.name}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: AppColors.white,
                    fontWeight: FontWeight.w500,
                    fontSize: 15.sp,
                  ),
                ),
                if (member.characterName.isNotEmpty) ...[
                  SizedBox(height: 4.h),
                  Text(
                    'Character : ${member.characterName}',
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: AppColors.textSecondary,
                      fontSize: 14.sp,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _fallbackAvatar() {
    return Container(
      width: 62.w,
      height: 62.w,
      color: AppColors.surfaceLight,
      child: Icon(
        Icons.person_rounded,
        color: AppColors.textSecondary,
        size: 32.sp,
      ),
    );
  }
}

class MovieGenresSection extends StatelessWidget {
  final List<String> genres;

  const MovieGenresSection({super.key, required this.genres});

  @override
  Widget build(BuildContext context) {
    if (genres.isEmpty) return const SizedBox.shrink();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const MovieSectionTitle(title: 'Genres'),
        SizedBox(height: 12.h),
        Wrap(
          spacing: 10.w,
          runSpacing: 10.h,
          children: genres
              .map(
                (genre) => Container(
                  padding: EdgeInsets.symmetric(
                    horizontal: 22.w,
                    vertical: 10.h,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    borderRadius: BorderRadius.circular(12.r),
                  ),
                  child: Text(
                    genre,
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: AppColors.white,
                      fontSize: 14.sp,
                    ),
                  ),
                ),
              )
              .toList(),
        ),
      ],
    );
  }
}
