import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:movies_app/core/entities/movie_entity.dart';
import 'package:movies_app/core/network/api_result.dart';
import 'package:movies_app/core/network/errors.dart';
import 'package:movies_app/features/movie_details/data/mapper/movie_details_mapper.dart';
import 'package:movies_app/features/movie_details/data/models/movie_details_response_dto.dart';
import 'package:movies_app/features/movie_details/domain/entities/movie_details_entity.dart';
import 'package:movies_app/features/movie_details/domain/use_cases/get_movie_details_use_case.dart';
import 'package:movies_app/features/movie_details/domain/use_cases/get_movie_suggestions_use_case.dart';
import 'package:movies_app/features/movie_details/presentation/cubit/movie_details_cubit.dart';
import 'package:movies_app/features/movie_details/presentation/cubit/movie_details_state.dart';
import 'package:movies_app/features/profile/domain/entities/profile_movie_entity.dart';
import 'package:movies_app/features/profile/domain/use_cases/add_to_history_usecase.dart';
import 'package:movies_app/features/profile/domain/use_cases/get_watch_list_usecase.dart';
import 'package:movies_app/features/profile/domain/use_cases/toggle_watch_list_usecase.dart';

class _MockGetMovieDetailsUseCase extends Mock
    implements GetMovieDetailsUseCase {}

class _MockGetMovieSuggestionsUseCase extends Mock
    implements GetMovieSuggestionsUseCase {}

class _MockAddToHistoryUseCase extends Mock implements AddToHistoryUseCase {}

class _MockToggleWatchListUseCase extends Mock
    implements ToggleWatchListUseCase {}

class _MockGetWatchListUseCase extends Mock implements GetWatchListUseCase {}

void main() {
  late _MockGetMovieDetailsUseCase getMovieDetailsUseCase;
  late _MockGetMovieSuggestionsUseCase getMovieSuggestionsUseCase;
  late _MockAddToHistoryUseCase addToHistoryUseCase;
  late _MockToggleWatchListUseCase toggleWatchListUseCase;
  late _MockGetWatchListUseCase getWatchListUseCase;

  setUpAll(() {
    registerFallbackValue(
      ProfileMovieEntity(
        movieId: 0,
        title: '',
        posterUrl: '',
        rating: 0,
        timestamp: DateTime.utc(2026),
      ),
    );
  });

  const sampleDetails = MovieDetailsEntity(
    id: 42,
    title: 'Doctor Strange',
    year: 2022,
    rating: 7.6,
    runtime: 90,
    likeCount: 15,
    description: 'Multiverse adventure.',
    posterUrl: 'https://example.com/poster.jpg',
    backgroundUrl: 'https://example.com/bg.jpg',
    trailerCode: 'abc123',
    watchUrl: 'https://example.com/watch',
    screenshots: ['https://example.com/s1.jpg'],
    genres: ['Action', 'Sci-Fi'],
    cast: [
      CastEntity(
        name: 'Hayley Atwell',
        characterName: 'Captain Carter',
        imageUrl: 'https://example.com/cast1.jpg',
      ),
    ],
  );

  const sampleSuggestions = [
    MovieEntity(id: 101, image: 'https://example.com/m1.jpg', rating: 7.7),
  ];

  final sampleProfileMovie = ProfileMovieEntity(
    movieId: 42,
    title: 'Doctor Strange',
    posterUrl: 'https://example.com/poster.jpg',
    rating: 7.6,
    timestamp: DateTime.utc(2026),
  );

  MovieDetailsCubit buildCubit() => MovieDetailsCubit(
    getMovieDetailsUseCase,
    getMovieSuggestionsUseCase,
    addToHistoryUseCase,
    toggleWatchListUseCase,
    getWatchListUseCase,
  );

  setUp(() {
    getMovieDetailsUseCase = _MockGetMovieDetailsUseCase();
    getMovieSuggestionsUseCase = _MockGetMovieSuggestionsUseCase();
    addToHistoryUseCase = _MockAddToHistoryUseCase();
    toggleWatchListUseCase = _MockToggleWatchListUseCase();
    getWatchListUseCase = _MockGetWatchListUseCase();

    when(
      () => addToHistoryUseCase(any()),
    ).thenAnswer((_) async => const Success(null));
    when(
      () => getWatchListUseCase(),
    ).thenAnswer((_) async => const Success([]));
  });

  group('MovieDetailsCubit', () {
    blocTest<MovieDetailsCubit, MovieDetailsState>(
      'emits loading then success, logs history, and initializes isBookmarked',
      build: () {
        when(
          () => getMovieDetailsUseCase(42),
        ).thenAnswer((_) async => const Success(sampleDetails));
        when(
          () => getMovieSuggestionsUseCase(42),
        ).thenAnswer((_) async => const Success(sampleSuggestions));
        when(
          () => getWatchListUseCase(),
        ).thenAnswer((_) async => Success([sampleProfileMovie]));
        return buildCubit();
      },
      act: (cubit) => cubit.loadMovieDetails(42),
      expect: () => [
        isA<MovieDetailsState>()
            .having(
              (s) => s.detailsResource.isLoading,
              'details loading',
              isTrue,
            )
            .having(
              (s) => s.suggestionsResource.isLoading,
              'suggestions loading',
              isTrue,
            ),
        isA<MovieDetailsState>()
            .having(
              (s) => s.detailsResource.isSuccess,
              'details success',
              isTrue,
            )
            .having((s) => s.detailsResource.data?.id, 'details id', 42)
            .having(
              (s) => s.suggestionsResource.isSuccess,
              'suggestions success',
              isTrue,
            )
            .having(
              (s) => s.suggestionsResource.data?.length,
              'suggestions count',
              1,
            )
            .having((s) => s.isBookmarked, 'isBookmarked', isTrue),
      ],
      verify: (_) {
        verify(() => addToHistoryUseCase(any())).called(1);
        verify(() => getWatchListUseCase()).called(1);
      },
    );

    blocTest<MovieDetailsCubit, MovieDetailsState>(
      'still succeeds when addToHistory fails',
      build: () {
        when(
          () => getMovieDetailsUseCase(42),
        ).thenAnswer((_) async => const Success(sampleDetails));
        when(
          () => getMovieSuggestionsUseCase(42),
        ).thenAnswer((_) async => const Success(sampleSuggestions));
        when(() => addToHistoryUseCase(any())).thenAnswer(
          (_) async => const Failure(
            exception: NetworkError(message: 'Firestore offline'),
            message: 'Firestore offline',
          ),
        );
        return buildCubit();
      },
      act: (cubit) => cubit.loadMovieDetails(42),
      expect: () => [
        isA<MovieDetailsState>().having(
          (s) => s.detailsResource.isLoading,
          'details loading',
          isTrue,
        ),
        isA<MovieDetailsState>()
            .having(
              (s) => s.detailsResource.isSuccess,
              'details success',
              isTrue,
            )
            .having((s) => s.isBookmarked, 'isBookmarked', isFalse),
      ],
    );

    blocTest<MovieDetailsCubit, MovieDetailsState>(
      'emits failure when details request fails',
      build: () {
        when(() => getMovieDetailsUseCase(42)).thenAnswer(
          (_) async => const Failure(
            exception: NetworkError(message: 'No internet'),
            message: 'No internet',
          ),
        );
        when(
          () => getMovieSuggestionsUseCase(42),
        ).thenAnswer((_) async => const Success(sampleSuggestions));
        return buildCubit();
      },
      act: (cubit) => cubit.loadMovieDetails(42),
      expect: () => [
        isA<MovieDetailsState>().having(
          (s) => s.detailsResource.isLoading,
          'details loading',
          isTrue,
        ),
        isA<MovieDetailsState>()
            .having((s) => s.detailsResource.isError, 'details error', isTrue)
            .having(
              (s) => s.detailsResource.message,
              'error message',
              'No internet',
            ),
      ],
      verify: (_) {
        verifyNever(() => addToHistoryUseCase(any()));
        verifyNever(() => getWatchListUseCase());
      },
    );

    blocTest<MovieDetailsCubit, MovieDetailsState>(
      'toggleBookmark calls ToggleWatchListUseCase and updates isBookmarked',
      build: () {
        when(
          () => getMovieDetailsUseCase(42),
        ).thenAnswer((_) async => const Success(sampleDetails));
        when(
          () => getMovieSuggestionsUseCase(42),
        ).thenAnswer((_) async => const Success(sampleSuggestions));
        when(
          () => toggleWatchListUseCase(any()),
        ).thenAnswer((_) async => const Success(true));
        return buildCubit();
      },
      act: (cubit) async {
        await cubit.loadMovieDetails(42);
        await cubit.toggleBookmark();
      },
      skip: 2,
      expect: () => [
        isA<MovieDetailsState>().having(
          (s) => s.isBookmarked,
          'isBookmarked',
          isTrue,
        ),
      ],
      verify: (_) {
        verify(() => toggleWatchListUseCase(any())).called(1);
      },
    );

    blocTest<MovieDetailsCubit, MovieDetailsState>(
      'toggleBookmark reverts isBookmarked on Failure',
      build: () {
        when(
          () => getMovieDetailsUseCase(42),
        ).thenAnswer((_) async => const Success(sampleDetails));
        when(
          () => getMovieSuggestionsUseCase(42),
        ).thenAnswer((_) async => const Success(sampleSuggestions));
        when(() => toggleWatchListUseCase(any())).thenAnswer(
          (_) async => const Failure(
            exception: NetworkError(message: 'Failed'),
            message: 'Failed',
          ),
        );
        return buildCubit();
      },
      act: (cubit) async {
        await cubit.loadMovieDetails(42);
        await cubit.toggleBookmark();
      },
      skip: 2,
      expect: () => [
        isA<MovieDetailsState>().having(
          (s) => s.isBookmarked,
          'optimistic true',
          isTrue,
        ),
        isA<MovieDetailsState>().having(
          (s) => s.isBookmarked,
          'reverted false',
          isFalse,
        ),
      ],
    );
  });

  test('MovieDetailsMapper maps DTO fields and filters empty screenshots', () {
    final mapper = MovieDetailsMapper();
    const dto = MovieDetailsDto(
      id: 7,
      title: 'Sample',
      year: 2024,
      rating: 8,
      runtime: 120,
      likeCount: 99,
      descriptionIntro: 'Intro fallback',
      largeCoverImage: 'https://example.com/cover.jpg',
      largeScreenshotImage1: 'https://example.com/shot1.jpg',
      mediumScreenshotImage2: '',
      largeScreenshotImage3: 'https://example.com/shot3.jpg',
      genres: ['Action'],
      cast: [CastDto(name: 'Actor', characterName: 'Hero')],
    );

    final entity = mapper.dtoToEntity(dto);

    expect(entity.id, 7);
    expect(entity.rating, 8.0);
    expect(entity.description, 'Intro fallback');
    expect(entity.screenshots, [
      'https://example.com/shot1.jpg',
      'https://example.com/shot3.jpg',
    ]);
    expect(entity.cast.single.name, 'Actor');
    expect(entity.cast.single.characterName, 'Hero');
  });
}
