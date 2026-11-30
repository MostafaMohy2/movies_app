# Clean Architecture Feature Template (movies_app)

This document defines the strict architectural and coding contract for generating new features in `movies_app`. Every new feature (e.g. Movie Details, Browse, Search, Watchlist, Profile) must strictly adhere to this structure.

---

## 1. Directory Structure Template

```
lib/features/<feature_name>/
├── data/
│   ├── data_source/
│   │   ├── <feature>_api_client.dart (Retrofit @RestApi)
│   │   └── <feature>_api_client.g.dart (Generated)
│   ├── mapper/
│   │   └── <feature>_mapper.dart
│   ├── models/
│   │   ├── request/
│   │   └── response/
│   │       └── <feature>_response_dto.dart
│   └── repo/
│       └── <feature>_repo_impl.dart
├── domain/
│   ├── entities/
│   │   └── <feature>_entity.dart
│   ├── repo/
│   │   └── <feature>_repo.dart
│   └── use_cases/
│       └── get_<feature>_use_case.dart
└── presentation/
    ├── cubit/
    │   ├── <feature>_cubit.dart
    │   ├── <feature>_states.dart
    │   └── <feature>_actions.dart (or sealed actions)
    ├── screens/
    │   └── <feature>_screen.dart
    └── widgets/
        ├── <feature>_card.dart
        └── <feature>_shimmer.dart
```

---

## 2. Layer Contracts & Code Patterns

### 2.1 Domain Layer (Pure Dart)

- **Entities**: Plain Dart classes holding immutable data needed by the UI. Zero framework or serialization annotations.
- **Repository Interface**:
  ```dart
  abstract interface class MoviesRepo {
    Future<ApiResult<List<MovieEntity>>> getMovies({int page = 1, String? genre});
    Future<ApiResult<MovieDetailEntity>> getMovieDetails(int movieId);
  }
  ```
- **UseCase**: Single responsibility with one public `call()` method.
  ```dart
  @injectable
  class GetMoviesUseCase {
    final MoviesRepo repository;
    const GetMoviesUseCase(this.repository);

    Future<ApiResult<List<MovieEntity>>> call({int page = 1, String? genre}) {
      return repository.getMovies(page: page, genre: genre);
    }
  }
  ```

---

### 2.2 Data Layer

- **Retrofit API Client (`data_source/`)**: Declared using `@RestApi()` with endpoints inlined in annotations (`@GET(...)`, `@POST(...)`).
  ```dart
  part '<feature>_api_client.g.dart';

  @injectable
  @RestApi()
  abstract class MoviesApiClient {
    @factoryMethod
    factory MoviesApiClient(Dio dio) = _MoviesApiClient;

    @GET('list_movies.json')
    Future<MoviesResponseDto> getMovies({
      @Query('page') int page = 1,
      @Query('genre') String? genre,
    });
  }
  ```
- **DTO / Models**: Response models with `fromJson` / `toJson` handling API JSON structure.
- **Mapper (`mapper/`)**:
  Dedicated mapper class converting DTOs into domain entities:
  ```dart
  @injectable
  class MoviesMapper {
    MovieEntity dtoToEntity(MovieDto dto) {
      return MovieEntity(
        id: dto.id ?? 0,
        title: dto.title ?? '',
        rating: (dto.rating ?? 0.0).toDouble(),
        posterUrl: dto.mediumCoverImage ?? '',
      );
    }

    List<MovieEntity> dtoListToEntities(List<MovieDto>? dtos) {
      return dtos?.map(dtoToEntity).toList() ?? const [];
    }
  }
  ```
- **Repository Implementation (`repo/`)**:
  Coordinates API client and mapper, wraps calls in `safeCall`, and returns `ApiResult<T>`.
  ```dart
  @Injectable(as: MoviesRepo)
  class MoviesRepoImpl implements MoviesRepo {
    final MoviesApiClient apiClient;
    final MoviesMapper moviesMapper;

    const MoviesRepoImpl(this.apiClient, this.moviesMapper);

    @override
    Future<ApiResult<List<MovieEntity>>> getMovies({int page = 1, String? genre}) async {
      return safeCall<List<MovieEntity>>(() async {
        final response = await apiClient.getMovies(page: page, genre: genre);
        return moviesMapper.dtoListToEntities(response.data?.movies);
      });
    }
  }
  ```

---

### 2.3 Presentation Layer (Cubit + State + UI)

- **State**: Immutable with `Resources<T>` envelope:
  ```dart
  class MoviesState {
    final Resources<List<MovieEntity>> moviesResource;

    const MoviesState({
      this.moviesResource = const Resources.initial(),
    });

    MoviesState copyWith({Resources<List<MovieEntity>>? moviesResource}) {
      return MoviesState(
        moviesResource: moviesResource ?? this.moviesResource,
      );
    }
  }
  ```

- **Cubit**:
  ```dart
  @injectable
  class MoviesCubit extends Cubit<MoviesState> {
    final GetMoviesUseCase getMoviesUseCase;

    MoviesCubit(this.getMoviesUseCase) : super(const MoviesState());

    Future<void> fetchMovies({int page = 1, String? genre}) async {
      emit(state.copyWith(moviesResource: const Resources.loading()));
      final result = await getMoviesUseCase(page: page, genre: genre);
      switch (result) {
        case Success<List<MovieEntity>>():
          emit(state.copyWith(moviesResource: Resources.success(data: result.data)));
        case Failure<List<MovieEntity>>():
          emit(state.copyWith(
            moviesResource: Resources.failure(
              exception: result.exception,
              message: result.message,
            ),
          ));
      }
    }
  }
  ```

- **Screen**:
  Handles state via `BlocBuilder` / `BlocConsumer`:
  - `Loading`: Displays dedicated shimmer skeleton (`MovieShimmer()`).
  - `Success`: Renders movie grids/lists with `const` widgets and cached images.
  - `Failure`: Displays error message and retry button.

---

## 3. Mandatory Rules
1. Never let widgets import or call `Dio`, `Retrofit`, or Remote Data Sources directly.
2. Repositories and UseCases must always return `Future<ApiResult<T>>`.
3. Use Cases only expose a single public `call()` method.
4. Always implement both extensions in mappers: object mapping and list mapping.
5. Code files must be complete without placeholder comments like `// TODO`.
