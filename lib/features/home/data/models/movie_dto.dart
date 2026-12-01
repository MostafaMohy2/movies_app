class MoviesResponseDto {
  final String? status;
  final String? statusMessage;
  final MoviesDataDto? data;

  const MoviesResponseDto({this.status, this.statusMessage, this.data});

  factory MoviesResponseDto.fromJson(Map<String, dynamic> json) {
    return MoviesResponseDto(
      status: json['status'] as String?,
      statusMessage: json['status_message'] as String?,
      data: json['data'] != null
          ? MoviesDataDto.fromJson(json['data'] as Map<String, dynamic>)
          : null,
    );
  }
}

class MoviesDataDto {
  final int? movieCount;
  final int? limit;
  final int? pageNumber;
  final List<MovieDto> movies;

  const MoviesDataDto({
    this.movieCount,
    this.limit,
    this.pageNumber,
    this.movies = const [],
  });

  factory MoviesDataDto.fromJson(Map<String, dynamic> json) {
    return MoviesDataDto(
      movieCount: json['movie_count'] as int?,
      limit: json['limit'] as int?,
      pageNumber: json['page_number'] as int?,
      movies:
          (json['movies'] as List<dynamic>?)
              ?.map((e) => MovieDto.fromJson(e as Map<String, dynamic>))
              .toList() ??
          const [],
    );
  }
}

class MovieDto {
  final int? id;
  final String? url;
  final String? imdbCode;
  final String? title;
  final String? titleEnglish;
  final int? year;
  final num? rating;
  final int? runtime;
  final List<String>? genres;
  final String? summary;
  final String? descriptionFull;
  final String? synopsis;
  final String? ytTrailerCode;
  final String? language;
  final String? backgroundImage;
  final String? backgroundImageOriginal;
  final String? smallCoverImage;
  final String? mediumCoverImage;
  final String? largeCoverImage;

  const MovieDto({
    this.id,
    this.url,
    this.imdbCode,
    this.title,
    this.titleEnglish,
    this.year,
    this.rating,
    this.runtime,
    this.genres,
    this.summary,
    this.descriptionFull,
    this.synopsis,
    this.ytTrailerCode,
    this.language,
    this.backgroundImage,
    this.backgroundImageOriginal,
    this.smallCoverImage,
    this.mediumCoverImage,
    this.largeCoverImage,
  });

  factory MovieDto.fromJson(Map<String, dynamic> json) {
    return MovieDto(
      id: json['id'] as int?,
      url: json['url'] as String?,
      imdbCode: json['imdb_code'] as String?,
      title: json['title'] as String?,
      titleEnglish: json['title_english'] as String?,
      year: json['year'] as int?,
      rating: json['rating'] as num?,
      runtime: json['runtime'] as int?,
      genres: (json['genres'] as List<dynamic>?)
          ?.map((e) => e.toString())
          .toList(),
      summary: json['summary'] as String?,
      descriptionFull: json['description_full'] as String?,
      synopsis: json['synopsis'] as String?,
      ytTrailerCode: json['yt_trailer_code'] as String?,
      language: json['language'] as String?,
      backgroundImage: json['background_image'] as String?,
      backgroundImageOriginal: json['background_image_original'] as String?,
      smallCoverImage: json['small_cover_image'] as String?,
      mediumCoverImage: json['medium_cover_image'] as String?,
      largeCoverImage: json['large_cover_image'] as String?,
    );
  }
}
