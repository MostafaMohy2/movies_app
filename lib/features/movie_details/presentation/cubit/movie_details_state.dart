import '../../../../core/entities/movie_entity.dart';
import '../../../../core/network/resources.dart';
import '../../domain/entities/movie_details_entity.dart';

class MovieDetailsState {
  final Resources<MovieDetailsEntity> detailsResource;
  final Resources<List<MovieEntity>> suggestionsResource;
  final bool isBookmarked;

  const MovieDetailsState({
    this.detailsResource = const Resources.initial(),
    this.suggestionsResource = const Resources.initial(),
    this.isBookmarked = false,
  });

  MovieDetailsState copyWith({
    Resources<MovieDetailsEntity>? detailsResource,
    Resources<List<MovieEntity>>? suggestionsResource,
    bool? isBookmarked,
  }) {
    return MovieDetailsState(
      detailsResource: detailsResource ?? this.detailsResource,
      suggestionsResource: suggestionsResource ?? this.suggestionsResource,
      isBookmarked: isBookmarked ?? this.isBookmarked,
    );
  }
}
