class CastEntity {
  final String name;
  final String characterName;
  final String imageUrl;

  const CastEntity({
    required this.name,
    required this.characterName,
    required this.imageUrl,
  });
}

class MovieDetailsEntity {
  final int id;
  final String title;
  final int year;
  final double rating;
  final int runtime;
  final int likeCount;
  final String description;
  final String posterUrl;
  final String backgroundUrl;
  final String trailerCode;
  final String watchUrl;
  final List<String> screenshots;
  final List<String> genres;
  final List<CastEntity> cast;

  const MovieDetailsEntity({
    required this.id,
    required this.title,
    required this.year,
    required this.rating,
    required this.runtime,
    required this.likeCount,
    required this.description,
    required this.posterUrl,
    required this.backgroundUrl,
    required this.trailerCode,
    required this.watchUrl,
    this.screenshots = const [],
    this.genres = const [],
    this.cast = const [],
  });
}
