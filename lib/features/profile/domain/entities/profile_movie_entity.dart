import 'package:movies_app/core/entities/movie_entity.dart';

class ProfileMovieEntity {
  final int movieId;
  final String title;
  final String posterUrl;
  final double rating;
  final DateTime timestamp;

  const ProfileMovieEntity({
    required this.movieId,
    required this.title,
    required this.posterUrl,
    required this.rating,
    required this.timestamp,
  });

  MovieEntity toMovieEntity() =>
      MovieEntity(id: movieId, image: posterUrl, rating: rating);
}
