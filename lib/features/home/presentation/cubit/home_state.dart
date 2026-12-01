import '../../../../core/entities/movie_entity.dart';
import '../../../../core/network/resources.dart';

class HomeState {
  final Resources<List<MovieEntity>> availableNowResource;
  final Map<String, Resources<List<MovieEntity>>> genreMoviesMap;
  final int selectedCarouselIndex;
  final int currentBottomNavIndex;

  const HomeState({
    this.availableNowResource = const Resources.initial(),
    this.genreMoviesMap = const {},
    this.selectedCarouselIndex = 0,
    this.currentBottomNavIndex = 0,
  });

  HomeState copyWith({
    Resources<List<MovieEntity>>? availableNowResource,
    Map<String, Resources<List<MovieEntity>>>? genreMoviesMap,
    int? selectedCarouselIndex,
    int? currentBottomNavIndex,
  }) {
    return HomeState(
      availableNowResource: availableNowResource ?? this.availableNowResource,
      genreMoviesMap: genreMoviesMap ?? this.genreMoviesMap,
      selectedCarouselIndex:
          selectedCarouselIndex ?? this.selectedCarouselIndex,
      currentBottomNavIndex:
          currentBottomNavIndex ?? this.currentBottomNavIndex,
    );
  }
}
