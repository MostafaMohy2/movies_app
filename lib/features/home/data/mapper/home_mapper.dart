import 'package:injectable/injectable.dart';
import '../../../../core/entities/movie_entity.dart';
import '../models/movie_dto.dart';

@injectable
class HomeMapper {
  MovieEntity dtoToEntity(MovieDto dto) {
    return MovieEntity(
      id: dto.id ?? 0,
      image: dto.mediumCoverImage ?? dto.largeCoverImage ?? '',
      rating: (dto.rating ?? 0.0).toDouble(),
    );
  }

  List<MovieEntity> dtoListToEntities(List<MovieDto>? dtos) {
    return dtos?.map(dtoToEntity).toList() ?? const [];
  }
}
