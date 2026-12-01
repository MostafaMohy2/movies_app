# Network Layer Reference (`movies_app`)

## 1. Architecture & Components

| Component | File | Responsibility |
| :--- | :--- | :--- |
| `ApiConstants` | `lib/core/network/api_constants.dart` | Base URL (`https://api.themoviedb.org/3/`) and 20s connect/receive/send timeouts |
| `DioClient` | `lib/core/network/dio_client.dart` | Singleton `Dio` instance (`DioClient.client`) bound in `DiModule` with JSON headers and `LogInterceptor` |
| Feature `*RemoteDataSource` | `lib/features/<feature>/data/datasource/remote/` | Feature-scoped remote clients (Retrofit `@RestApi()` or SDK-backed data sources such as Firebase Auth) |
| `safeCall` | `lib/core/network/safe_call.dart` | Executes async network/SDK calls and maps exceptions via `ErrorParser.parse` |
| `ErrorParser` | `lib/core/network/error_parser.dart` | Maps `DioException`, `FirebaseAuthException`, `GoogleSignInException`, `SocketException`, `TimeoutException`, `FormatException`, and `Object` to `Failure<T>` |
| `Errors` | `lib/core/network/errors.dart` | Sealed error hierarchy (`NetworkError`, `TimeoutError`, `ParseError`, `ServerError`, `LoginRequired`, `JustMessage`, `Unknown`) |
| `ApiResult<T>` | `lib/core/network/api_result.dart` | Sealed data-layer envelope (`Success<T>`, `Failure<T>`) |
| `Resources<T>` | `lib/core/network/resources.dart` | UI state envelope (`Status { initial, loading, success, error }`) |

## 2. Rules

- Repository methods return `Future<ApiResult<T>>` wrapped with `safeCall(...)`.
- Never use a shared monolithic `ApiService`; each feature defines its own `<Feature>RemoteDataSource` and feature DI `@module`.
- Never call `Dio` or Firebase SDKs directly from Cubits, UseCases, or Views.
- Never hardcode API keys/tokens in `ApiConstants` or `DioClient` (`--dart-define` / `.env` config required).
- Update §3 below whenever an endpoint or remote provider is added, modified, or removed.

## 3. Endpoint & Provider Inventory

| Feature | Provider / Method & Path | DataSource | Request / Response Model | Notes |
| :--- | :--- | :--- | :--- | :--- |
| `auth` | Firebase Auth (`signInWithEmailAndPassword`, `createUserWithEmailAndPassword`, `sendPasswordResetEmail`, `signOut`, Google Sign-In) | `AuthFirebaseDataSourceImpl` (`AuthRemoteDataSource`) | `User` -> `AuthUserEntity` via `AuthMapper` | Uses Firebase Auth + `google_sign_in` wrapped in `safeCall` |
| `browse` | `GET list_movies.json` | `BrowseDataSource` | `genre`, `page` -> `BrowseResponse` -> `MovieEntity` | Uses shared Dio and `safeCall`; pagination retries the failed page. |
| `search` | `GET list_movies.json` | `SearchRepositoryImpl` | Movie list -> `MovieEntity` | Uses the shared `Dio` from the service locator and `safeCall`; supports query and page parameters |

Search now accesses the existing list endpoint via SearchRepositoryImpl and SearchMoviesUseCase; query_term and page select the results.
