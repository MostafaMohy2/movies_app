import 'package:injectable/injectable.dart';
import '../../../../core/entities/movie_entity.dart';
import '../../../home/data/models/movie_dto.dart';
import '../../domain/entities/movie_details_entity.dart';
import '../models/movie_details_response_dto.dart';

extension CastDtoMapper on CastDto {
  CastEntity toEntity() {
    return CastEntity(
      name: name ?? '',
      characterName: characterName ?? '',
      imageUrl: urlSmallImage ?? '',
    );
  }
}

extension CastListDtoMapper on List<CastDto>? {
  List<CastEntity> toEntitiesList() {
    return this?.map((e) => e.toEntity()).toList() ?? const [];
  }
}

extension MovieDetailsDtoMapper on MovieDetailsDto {
  MovieDetailsEntity toEntity() {
    final rawScreenshots = [
      largeScreenshotImage1 ?? mediumScreenshotImage1,
      largeScreenshotImage2 ?? mediumScreenshotImage2,
      largeScreenshotImage3 ?? mediumScreenshotImage3,
    ];
    final screenshots = rawScreenshots
        .whereType<String>()
        .where((url) => url.isNotEmpty)
        .toList();

    final fullDesc = (descriptionFull ?? '').trim();
    final introDesc = (descriptionIntro ?? '').trim();

    return MovieDetailsEntity(
      id: id ?? 0,
      title: title ?? '',
      year: year ?? 0,
      rating: (rating ?? 0.0).toDouble(),
      runtime: runtime ?? 0,
      likeCount: likeCount ?? 0,
      description: fullDesc.isNotEmpty ? fullDesc : introDesc,
      posterUrl: largeCoverImage ?? mediumCoverImage ?? '',
      backgroundUrl:
          backgroundImageOriginal ??
          backgroundImage ??
          largeCoverImage ??
          mediumCoverImage ??
          '',
      trailerCode: ytTrailerCode ?? '',
      watchUrl: url ?? '',
      screenshots: screenshots,
      genres: genres ?? const [],
      cast: cast.toEntitiesList(),
    );
  }
}

extension SuggestedMovieDtoMapper on MovieDto {
  MovieEntity toSuggestedEntity() {
    return MovieEntity(
      id: id ?? 0,
      image: largeCoverImage ?? mediumCoverImage ?? '',
      rating: (rating ?? 0.0).toDouble(),
    );
  }
}

extension SuggestedMovieListMapper on List<MovieDto>? {
  List<MovieEntity> toSuggestedEntitiesList() {
    return this?.map((e) => e.toSuggestedEntity()).toList() ?? const [];
  }
}

@injectable
class MovieDetailsMapper {
  MovieDetailsEntity dtoToEntity(MovieDetailsDto dto) => dto.toEntity();

  List<MovieEntity> suggestionsToEntities(List<MovieDto>? dtos) =>
      dtos.toSuggestedEntitiesList();
}
