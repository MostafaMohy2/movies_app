import 'package:flutter_test/flutter_test.dart';
import 'package:movies_app/core/entities/movie_entity.dart';
import 'package:movies_app/core/network/api_result.dart';
import 'package:movies_app/features/search/domain/search_movies_use_case.dart';
import 'package:movies_app/features/search/domain/search_repository.dart';
import 'package:movies_app/features/search/presentation/cubit/search_cubit.dart';

class FakeRepository implements SearchRepository {
  final calls = <int>[];
  @override
  Future<ApiResult<List<MovieEntity>>> search(String query, int page) async {
    calls.add(page);
    return Success(
      List.generate(
        page == 1 ? 20 : 1,
        (i) => MovieEntity(id: page * 100 + i, image: ''),
      ),
    );
  }
}

void main() {
  test('search debounces and appends the next page', () async {
    final repository = FakeRepository();
    final cubit = SearchCubit(SearchMoviesUseCase(repository));
    await cubit.doAction(SearchQueryChanged('film'));
    expect(cubit.state.results.isLoading, isTrue);
    await cubit.stream.firstWhere((state) => state.results.isSuccess);
    await cubit.doAction(SearchLoadMore());
    expect(repository.calls, [1, 2]);
    expect(cubit.state.results.data!.length, 21);
    expect(cubit.state.hasMore, isFalse);
    await cubit.close();
  });
  test('movie selection emits its id', () async {
    final cubit = SearchCubit(SearchMoviesUseCase(FakeRepository()));
    final event = cubit.navigation.first;
    await cubit.doAction(SearchMovieSelected(42));
    expect((await event as OpenMovieDetails).id, 42);
    await cubit.close();
  });
}
