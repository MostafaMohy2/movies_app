import 'package:cloud_firestore/cloud_firestore.dart';
import '../../domain/entities/profile_movie_entity.dart';

class ProfileMovieModel {
  final int movieId;
  final String title;
  final String posterUrl;
  final double rating;
  final DateTime timestamp;

  const ProfileMovieModel({
    required this.movieId,
    required this.title,
    required this.posterUrl,
    required this.rating,
    required this.timestamp,
  });

  factory ProfileMovieModel.fromMap(
    Map<String, dynamic> map, {
    required String timestampField,
  }) {
    final dynamic rawTs = map[timestampField];
    final DateTime parsedTime = rawTs is Timestamp
        ? rawTs.toDate()
        : DateTime.tryParse(rawTs?.toString() ?? '') ?? DateTime.now();

    return ProfileMovieModel(
      movieId: (map['movieId'] as num?)?.toInt() ?? 0,
      title: (map['title'] as String?) ?? '',
      posterUrl: (map['posterUrl'] as String?) ?? '',
      rating: (map['rating'] as num?)?.toDouble() ?? 0.0,
      timestamp: parsedTime,
    );
  }

  factory ProfileMovieModel.fromEntity(ProfileMovieEntity entity) =>
      ProfileMovieModel(
        movieId: entity.movieId,
        title: entity.title,
        posterUrl: entity.posterUrl,
        rating: entity.rating,
        timestamp: entity.timestamp,
      );

  Map<String, dynamic> toMap({required String timestampField}) => {
    'movieId': movieId,
    'title': title,
    'posterUrl': posterUrl,
    'rating': rating,
    timestampField: Timestamp.fromDate(timestamp),
  };

  ProfileMovieEntity toEntity() => ProfileMovieEntity(
    movieId: movieId,
    title: title,
    posterUrl: posterUrl,
    rating: rating,
    timestamp: timestamp,
  );
}
