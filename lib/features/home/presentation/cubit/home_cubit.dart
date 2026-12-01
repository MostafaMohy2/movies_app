import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';
import '../../../../core/entities/movie_entity.dart';
import '../../../../core/network/api_result.dart';
import '../../../../core/network/resources.dart';
import '../../domain/use_cases/get_available_now_movies_use_case.dart';
import '../../domain/use_cases/get_movies_by_genre_use_case.dart';
import 'home_state.dart';

@injectable
class HomeCubit extends Cubit<HomeState> {
  final GetAvailableNowMoviesUseCase _getAvailableNowMoviesUseCase;
  final GetMoviesByGenreUseCase _getMoviesByGenreUseCase;

  static const List<String> homeGenres = [
    'Action',
    'Adventure',
    'Animation',
    'Comedy',
    'Crime',
    'Drama',
    'Horror',
    'Thriller',
  ];

  HomeCubit(this._getAvailableNowMoviesUseCase, this._getMoviesByGenreUseCase)
    : super(const HomeState());

  Future<void> initHome() async {
    await Future.wait([
      fetchAvailableNow(),
      ...homeGenres.map(fetchMoviesForGenre),
    ]);
  }

  Future<void> fetchAvailableNow() async {
    emit(state.copyWith(availableNowResource: const Resources.loading()));

    final result = await _getAvailableNowMoviesUseCase();
    switch (result) {
      case Success<List<MovieEntity>>(:final data):
        emit(
          state.copyWith(
            availableNowResource: Resources.success(data: data ?? const []),
          ),
        );
      case Failure<List<MovieEntity>>(:final exception, :final message):
        emit(
          state.copyWith(
            availableNowResource: Resources.failure(
              exception: exception,
              message: message,
            ),
          ),
        );
    }
  }

  Future<void> fetchMoviesForGenre(String genre) async {
    final updatedMap = Map<String, Resources<List<MovieEntity>>>.from(
      state.genreMoviesMap,
    );
    updatedMap[genre] = const Resources.loading();
    emit(state.copyWith(genreMoviesMap: updatedMap));

    final result = await _getMoviesByGenreUseCase(genre: genre);
    final newMap = Map<String, Resources<List<MovieEntity>>>.from(
      state.genreMoviesMap,
    );
    switch (result) {
      case Success<List<MovieEntity>>(:final data):
        newMap[genre] = Resources.success(data: data ?? const []);
      case Failure<List<MovieEntity>>(:final exception, :final message):
        newMap[genre] = Resources.failure(
          exception: exception,
          message: message,
        );
    }
    emit(state.copyWith(genreMoviesMap: newMap));
  }

  void onCarouselPageChanged(int index) {
    if (state.selectedCarouselIndex != index) {
      emit(state.copyWith(selectedCarouselIndex: index));
    }
  }

  void onBottomNavTapped(int index) {
    emit(state.copyWith(currentBottomNavIndex: index));
  }
}
