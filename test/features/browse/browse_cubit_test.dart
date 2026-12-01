import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:movies_app/core/entities/movie_entity.dart';
import 'package:movies_app/core/network/api_result.dart';
import 'package:movies_app/features/browse/domain/discover_movies_use_case.dart';
import 'package:movies_app/features/browse/presentation/cubit/browse_cubit.dart';

class MockDiscover extends Mock implements DiscoverMoviesUseCase {}

void main() {
  late MockDiscover discover;
  const movie = MovieEntity(id: 1, image: '', rating: 1);
  setUp(() => discover = MockDiscover());
  blocTest<BrowseCubit, BrowseState>(
    'loads a genre and retains retryable pagination after a failure',
    setUp: () {
      when(
        () => discover('Action', 1),
      ).thenAnswer((_) async => const Success([movie]));
      var attempts = 0;
      when(() => discover('Action', 2)).thenAnswer(
        (_) async => ++attempts == 1
            ? const Failure(message: 'error')
            : const Success([]),
      );
    },
    build: () => BrowseCubit(discover),
    act: (cubit) async {
      await cubit.doAction(SelectGenre('Action'));
      await cubit.doAction(LoadMore());
      await cubit.doAction(LoadMore());
    },
    expect: () => [
      isA<BrowseState>().having((s) => s.movies.isLoading, 'loading', true),
      isA<BrowseState>().having((s) => s.page, 'page', 1),
      isA<BrowseState>().having((s) => s.loadingMore, 'loading more', true),
      isA<BrowseState>().having(
        (s) => s.moreFailed && s.hasMore,
        'retryable',
        true,
      ),
      isA<BrowseState>().having((s) => s.loadingMore, 'retrying', true),
      isA<BrowseState>().having((s) => s.hasMore, 'end', false),
    ],
    verify: (_) => verify(() => discover('Action', 2)).called(2),
  );
}
