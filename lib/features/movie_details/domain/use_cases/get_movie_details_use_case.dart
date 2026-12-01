import 'package:injectable/injectable.dart';
import '../../../../core/network/api_result.dart';
import '../entities/movie_details_entity.dart';
import '../repo/movie_details_repo.dart';

@injectable
class GetMovieDetailsUseCase {
  final MovieDetailsRepo repository;

  const GetMovieDetailsUseCase(this.repository);

  Future<ApiResult<MovieDetailsEntity>> call(int movieId) {
    return repository.getMovieDetails(movieId);
  }
}
