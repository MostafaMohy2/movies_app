import 'package:injectable/injectable.dart';
import '../../../../core/entities/movie_entity.dart';
import '../../../../core/network/api_result.dart';
import '../repo/movie_details_repo.dart';

@injectable
class GetMovieSuggestionsUseCase {
  final MovieDetailsRepo repository;

  const GetMovieSuggestionsUseCase(this.repository);

  Future<ApiResult<List<MovieEntity>>> call(int movieId) {
    return repository.getMovieSuggestions(movieId);
  }
}
