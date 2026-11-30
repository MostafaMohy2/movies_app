class MovieDetailsResponseDto {
  final String? status;
  final String? statusMessage;
  final MovieDetailsDataDto? data;

  const MovieDetailsResponseDto({this.status, this.statusMessage, this.data});

  factory MovieDetailsResponseDto.fromJson(Map<String, dynamic> json) {
    return MovieDetailsResponseDto(
      status: json['status'] as String?,
      statusMessage: json['status_message'] as String?,
      data: json['data'] != null
          ? MovieDetailsDataDto.fromJson(json['data'] as Map<String, dynamic>)
          : null,
    );
  }
}

class MovieDetailsDataDto {
  final MovieDetailsDto? movie;

  const MovieDetailsDataDto({this.movie});

  factory MovieDetailsDataDto.fromJson(Map<String, dynamic> json) {
    return MovieDetailsDataDto(
      movie: json['movie'] != null
          ? MovieDetailsDto.fromJson(json['movie'] as Map<String, dynamic>)
          : null,
    );
  }
}

class MovieDetailsDto {
  final int? id;
  final String? url;
  final String? title;
  final int? year;
  final num? rating;
  final int? runtime;
  final int? likeCount;
  final List<String>? genres;
  final String? descriptionIntro;
  final String? descriptionFull;
  final String? ytTrailerCode;
  final String? backgroundImage;
  final String? backgroundImageOriginal;
  final String? largeCoverImage;
  final String? mediumCoverImage;
  final String? mediumScreenshotImage1;
  final String? mediumScreenshotImage2;
  final String? mediumScreenshotImage3;
  final String? largeScreenshotImage1;
  final String? largeScreenshotImage2;
  final String? largeScreenshotImage3;
  final List<CastDto>? cast;

  const MovieDetailsDto({
    this.id,
    this.url,
    this.title,
    this.year,
    this.rating,
    this.runtime,
    this.likeCount,
    this.genres,
    this.descriptionIntro,
    this.descriptionFull,
    this.ytTrailerCode,
    this.backgroundImage,
    this.backgroundImageOriginal,
    this.largeCoverImage,
    this.mediumCoverImage,
    this.mediumScreenshotImage1,
    this.mediumScreenshotImage2,
    this.mediumScreenshotImage3,
    this.largeScreenshotImage1,
    this.largeScreenshotImage2,
    this.largeScreenshotImage3,
    this.cast,
  });

  factory MovieDetailsDto.fromJson(Map<String, dynamic> json) {
    return MovieDetailsDto(
      id: json['id'] as int?,
      url: json['url'] as String?,
      title: json['title'] as String?,
      year: json['year'] as int?,
      rating: json['rating'] as num?,
      runtime: json['runtime'] as int?,
      likeCount: json['like_count'] as int?,
      genres: (json['genres'] as List<dynamic>?)
          ?.map((e) => e.toString())
          .toList(),
      descriptionIntro: json['description_intro'] as String?,
      descriptionFull: json['description_full'] as String?,
      ytTrailerCode: json['yt_trailer_code'] as String?,
      backgroundImage: json['background_image'] as String?,
      backgroundImageOriginal: json['background_image_original'] as String?,
      largeCoverImage: json['large_cover_image'] as String?,
      mediumCoverImage: json['medium_cover_image'] as String?,
      mediumScreenshotImage1: json['medium_screenshot_image1'] as String?,
      mediumScreenshotImage2: json['medium_screenshot_image2'] as String?,
      mediumScreenshotImage3: json['medium_screenshot_image3'] as String?,
      largeScreenshotImage1: json['large_screenshot_image1'] as String?,
      largeScreenshotImage2: json['large_screenshot_image2'] as String?,
      largeScreenshotImage3: json['large_screenshot_image3'] as String?,
      cast: (json['cast'] as List<dynamic>?)
          ?.map((e) => CastDto.fromJson(e as Map<String, dynamic>))
          .toList(),
    );
  }
}

class CastDto {
  final String? name;
  final String? characterName;
  final String? urlSmallImage;
  final String? imdbCode;

  const CastDto({
    this.name,
    this.characterName,
    this.urlSmallImage,
    this.imdbCode,
  });

  factory CastDto.fromJson(Map<String, dynamic> json) {
    return CastDto(
      name: json['name'] as String?,
      characterName: json['character_name'] as String?,
      urlSmallImage: json['url_small_image'] as String?,
      imdbCode: json['imdb_code'] as String?,
    );
  }
}
