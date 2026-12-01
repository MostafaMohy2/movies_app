// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format width=80

// **************************************************************************
// InjectableConfigGenerator
// **************************************************************************

// ignore_for_file: type=lint
// coverage:ignore-file

// ignore_for_file: no_leading_underscores_for_library_prefixes

import 'package:cloud_firestore/cloud_firestore.dart' as _i974;
import 'package:dio/dio.dart' as _i361;
import 'package:firebase_auth/firebase_auth.dart' as _i59;
import 'package:get_it/get_it.dart' as _i174;
import 'package:google_sign_in/google_sign_in.dart' as _i116;
import 'package:injectable/injectable.dart' as _i526;
import 'package:movies_app/core/config/app_config_cubit.dart' as _i112;
import 'package:movies_app/core/di/di_module.dart' as _i384;
import 'package:movies_app/features/auth/data/datasource/remote/auth_remote_data_source.dart'
    as _i1012;
import 'package:movies_app/features/auth/data/di/auth_di_module.dart' as _i1068;
import 'package:movies_app/features/auth/data/repository/auth_repository_impl.dart'
    as _i539;
import 'package:movies_app/features/auth/domain/repository/auth_repository.dart'
    as _i110;
import 'package:movies_app/features/auth/domain/use_cases/login_with_email_usecase.dart'
    as _i679;
import 'package:movies_app/features/auth/domain/use_cases/login_with_google_usecase.dart'
    as _i602;
import 'package:movies_app/features/auth/domain/use_cases/register_user_usecase.dart'
    as _i970;
import 'package:movies_app/features/auth/domain/use_cases/send_password_reset_usecase.dart'
    as _i452;
import 'package:movies_app/features/auth/presentation/forgot_password/view/forgot_password_cubit.dart'
    as _i633;
import 'package:movies_app/features/auth/presentation/login/view/login_cubit.dart'
    as _i1043;
import 'package:movies_app/features/auth/presentation/register/view/register_cubit.dart'
    as _i763;
import 'package:movies_app/features/browse/data/browse_data_source.dart'
    as _i423;
import 'package:movies_app/features/browse/data/browse_repository.dart'
    as _i642;
import 'package:movies_app/features/browse/domain/browse_repository.dart'
    as _i1027;
import 'package:movies_app/features/browse/domain/discover_movies_use_case.dart'
    as _i405;
import 'package:movies_app/features/browse/presentation/cubit/browse_cubit.dart'
    as _i610;
import 'package:movies_app/features/home/data/data_source/home_api_client.dart'
    as _i122;
import 'package:movies_app/features/home/data/mapper/home_mapper.dart' as _i635;
import 'package:movies_app/features/home/data/repo/home_repo_impl.dart'
    as _i651;
import 'package:movies_app/features/home/domain/repo/home_repo.dart' as _i216;
import 'package:movies_app/features/home/domain/use_cases/get_available_now_movies_use_case.dart'
    as _i927;
import 'package:movies_app/features/home/domain/use_cases/get_movies_by_genre_use_case.dart'
    as _i825;
import 'package:movies_app/features/home/presentation/cubit/genre_movies_cubit.dart'
    as _i1060;
import 'package:movies_app/features/home/presentation/cubit/home_cubit.dart'
    as _i514;
import 'package:movies_app/features/movie_details/data/data_source/movie_details_api_client.dart'
    as _i219;
import 'package:movies_app/features/movie_details/data/mapper/movie_details_mapper.dart'
    as _i339;
import 'package:movies_app/features/movie_details/data/repo/movie_details_repo_impl.dart'
    as _i944;
import 'package:movies_app/features/movie_details/domain/repo/movie_details_repo.dart'
    as _i718;
import 'package:movies_app/features/movie_details/domain/use_cases/get_movie_details_use_case.dart'
    as _i226;
import 'package:movies_app/features/movie_details/domain/use_cases/get_movie_suggestions_use_case.dart'
    as _i404;
import 'package:movies_app/features/movie_details/presentation/cubit/movie_details_cubit.dart'
    as _i860;
import 'package:movies_app/features/profile/data/data_sources/profile_remote_data_source.dart'
    as _i1047;
import 'package:movies_app/features/profile/data/di/profile_di_module.dart'
    as _i537;
import 'package:movies_app/features/profile/data/repositories/profile_repository_impl.dart'
    as _i263;
import 'package:movies_app/features/profile/domain/repositories/profile_repository.dart'
    as _i625;
import 'package:movies_app/features/profile/domain/use_cases/add_to_history_usecase.dart'
    as _i620;
import 'package:movies_app/features/profile/domain/use_cases/delete_account_usecase.dart'
    as _i266;
import 'package:movies_app/features/profile/domain/use_cases/get_history_usecase.dart'
    as _i401;
import 'package:movies_app/features/profile/domain/use_cases/get_user_profile_usecase.dart'
    as _i636;
import 'package:movies_app/features/profile/domain/use_cases/get_watch_list_usecase.dart'
    as _i141;
import 'package:movies_app/features/profile/domain/use_cases/send_reset_password_usecase.dart'
    as _i45;
import 'package:movies_app/features/profile/domain/use_cases/sign_out_usecase.dart'
    as _i402;
import 'package:movies_app/features/profile/domain/use_cases/toggle_watch_list_usecase.dart'
    as _i586;
import 'package:movies_app/features/profile/domain/use_cases/update_user_profile_usecase.dart'
    as _i727;
import 'package:movies_app/features/profile/presentation/profile/view/profile_cubit.dart'
    as _i147;
import 'package:movies_app/features/profile/presentation/update_profile/view/update_profile_cubit.dart'
    as _i11;
import 'package:movies_app/features/search/data/search_repository_impl.dart'
    as _i901;
import 'package:movies_app/features/search/domain/search_movies_use_case.dart'
    as _i180;
import 'package:movies_app/features/search/domain/search_repository.dart'
    as _i163;
import 'package:movies_app/features/search/presentation/cubit/search_cubit.dart'
    as _i505;
import 'package:shared_preferences/shared_preferences.dart' as _i460;

extension GetItInjectableX on _i174.GetIt {
  // initializes the registration of main-scope dependencies inside of GetIt
  Future<_i174.GetIt> init({
    String? environment,
    _i526.EnvironmentFilter? environmentFilter,
  }) async {
    final gh = _i526.GetItHelper(this, environment, environmentFilter);
    final diModule = _$DiModule();
    final authDiModule = _$AuthDiModule();
    final profileDiModule = _$ProfileDiModule();
    await gh.factoryAsync<_i460.SharedPreferences>(
      () => diModule.sharedPreferences,
      preResolve: true,
    );
    gh.factory<_i635.HomeMapper>(() => _i635.HomeMapper());
    gh.factory<_i339.MovieDetailsMapper>(() => _i339.MovieDetailsMapper());
    gh.lazySingleton<_i361.Dio>(() => diModule.provideDio());
    gh.lazySingleton<_i59.FirebaseAuth>(() => authDiModule.firebaseAuth);
    gh.lazySingleton<_i116.GoogleSignIn>(() => authDiModule.googleSignIn);
    gh.lazySingleton<_i974.FirebaseFirestore>(() => profileDiModule.firestore);
    gh.lazySingleton<_i163.SearchRepository>(
      () => _i901.SearchRepositoryImpl(gh<_i361.Dio>()),
    );
    gh.lazySingleton<_i423.BrowseDataSource>(
      () => _i423.BrowseDataSource(gh<_i361.Dio>()),
    );
    gh.factory<_i122.HomeApiClient>(() => _i122.HomeApiClient(gh<_i361.Dio>()));
    gh.factory<_i219.MovieDetailsApiClient>(
      () => _i219.MovieDetailsApiClient(gh<_i361.Dio>()),
    );
    gh.factory<_i216.HomeRepo>(
      () =>
          _i651.HomeRepoImpl(gh<_i122.HomeApiClient>(), gh<_i635.HomeMapper>()),
    );
    gh.lazySingleton<_i112.AppConfigCubit>(
      () => _i112.AppConfigCubit(gh<_i460.SharedPreferences>()),
    );
    gh.lazySingleton<_i1027.BrowseRepository>(
      () => _i642.BrowseRepositoryImpl(gh<_i423.BrowseDataSource>()),
    );
    gh.factory<_i180.SearchMoviesUseCase>(
      () => _i180.SearchMoviesUseCase(gh<_i163.SearchRepository>()),
    );
    gh.factory<_i718.MovieDetailsRepo>(
      () => _i944.MovieDetailsRepoImpl(
        gh<_i219.MovieDetailsApiClient>(),
        gh<_i339.MovieDetailsMapper>(),
      ),
    );
    gh.factory<_i927.GetAvailableNowMoviesUseCase>(
      () => _i927.GetAvailableNowMoviesUseCase(gh<_i216.HomeRepo>()),
    );
    gh.factory<_i825.GetMoviesByGenreUseCase>(
      () => _i825.GetMoviesByGenreUseCase(gh<_i216.HomeRepo>()),
    );
    gh.factory<_i405.DiscoverMoviesUseCase>(
      () => _i405.DiscoverMoviesUseCase(gh<_i1027.BrowseRepository>()),
    );
    gh.factory<_i610.BrowseCubit>(
      () => _i610.BrowseCubit(gh<_i405.DiscoverMoviesUseCase>()),
    );
    gh.lazySingleton<_i1047.ProfileRemoteDataSource>(
      () => _i1047.ProfileFirebaseDataSourceImpl(
        gh<_i974.FirebaseFirestore>(),
        gh<_i59.FirebaseAuth>(),
        gh<_i116.GoogleSignIn>(),
      ),
    );
    gh.lazySingleton<_i1012.AuthRemoteDataSource>(
      () => _i1012.AuthFirebaseDataSourceImpl(
        gh<_i59.FirebaseAuth>(),
        gh<_i116.GoogleSignIn>(),
      ),
    );
    gh.lazySingleton<_i625.ProfileRepository>(
      () => _i263.ProfileRepositoryImpl(gh<_i1047.ProfileRemoteDataSource>()),
    );
    gh.factory<_i505.SearchCubit>(
      () => _i505.SearchCubit(gh<_i180.SearchMoviesUseCase>()),
    );
    gh.factory<_i514.HomeCubit>(
      () => _i514.HomeCubit(
        gh<_i927.GetAvailableNowMoviesUseCase>(),
        gh<_i825.GetMoviesByGenreUseCase>(),
      ),
    );
    gh.factory<_i226.GetMovieDetailsUseCase>(
      () => _i226.GetMovieDetailsUseCase(gh<_i718.MovieDetailsRepo>()),
    );
    gh.factory<_i404.GetMovieSuggestionsUseCase>(
      () => _i404.GetMovieSuggestionsUseCase(gh<_i718.MovieDetailsRepo>()),
    );
    gh.factory<_i1060.GenreMoviesCubit>(
      () => _i1060.GenreMoviesCubit(gh<_i825.GetMoviesByGenreUseCase>()),
    );
    gh.lazySingleton<_i110.AuthRepository>(
      () => _i539.AuthRepositoryImpl(gh<_i1012.AuthRemoteDataSource>()),
    );
    gh.factory<_i620.AddToHistoryUseCase>(
      () => _i620.AddToHistoryUseCase(gh<_i625.ProfileRepository>()),
    );
    gh.factory<_i266.DeleteAccountUseCase>(
      () => _i266.DeleteAccountUseCase(gh<_i625.ProfileRepository>()),
    );
    gh.factory<_i401.GetHistoryUseCase>(
      () => _i401.GetHistoryUseCase(gh<_i625.ProfileRepository>()),
    );
    gh.factory<_i636.GetUserProfileUseCase>(
      () => _i636.GetUserProfileUseCase(gh<_i625.ProfileRepository>()),
    );
    gh.factory<_i141.GetWatchListUseCase>(
      () => _i141.GetWatchListUseCase(gh<_i625.ProfileRepository>()),
    );
    gh.factory<_i45.SendResetPasswordUseCase>(
      () => _i45.SendResetPasswordUseCase(gh<_i625.ProfileRepository>()),
    );
    gh.factory<_i402.SignOutUseCase>(
      () => _i402.SignOutUseCase(gh<_i625.ProfileRepository>()),
    );
    gh.factory<_i586.ToggleWatchListUseCase>(
      () => _i586.ToggleWatchListUseCase(gh<_i625.ProfileRepository>()),
    );
    gh.factory<_i727.UpdateUserProfileUseCase>(
      () => _i727.UpdateUserProfileUseCase(gh<_i625.ProfileRepository>()),
    );
    gh.factory<_i860.MovieDetailsCubit>(
      () => _i860.MovieDetailsCubit(
        gh<_i226.GetMovieDetailsUseCase>(),
        gh<_i404.GetMovieSuggestionsUseCase>(),
        gh<_i620.AddToHistoryUseCase>(),
        gh<_i586.ToggleWatchListUseCase>(),
        gh<_i141.GetWatchListUseCase>(),
      ),
    );
    gh.factory<_i679.LoginWithEmailUseCase>(
      () => _i679.LoginWithEmailUseCase(gh<_i110.AuthRepository>()),
    );
    gh.factory<_i602.LoginWithGoogleUseCase>(
      () => _i602.LoginWithGoogleUseCase(gh<_i110.AuthRepository>()),
    );
    gh.factory<_i970.RegisterUserUseCase>(
      () => _i970.RegisterUserUseCase(gh<_i110.AuthRepository>()),
    );
    gh.factory<_i452.SendPasswordResetUseCase>(
      () => _i452.SendPasswordResetUseCase(gh<_i110.AuthRepository>()),
    );
    gh.factory<_i147.ProfileCubit>(
      () => _i147.ProfileCubit(
        gh<_i636.GetUserProfileUseCase>(),
        gh<_i141.GetWatchListUseCase>(),
        gh<_i401.GetHistoryUseCase>(),
        gh<_i402.SignOutUseCase>(),
      ),
    );
    gh.factory<_i763.RegisterCubit>(
      () => _i763.RegisterCubit(gh<_i970.RegisterUserUseCase>()),
    );
    gh.factory<_i11.UpdateProfileCubit>(
      () => _i11.UpdateProfileCubit(
        gh<_i636.GetUserProfileUseCase>(),
        gh<_i727.UpdateUserProfileUseCase>(),
        gh<_i266.DeleteAccountUseCase>(),
        gh<_i45.SendResetPasswordUseCase>(),
      ),
    );
    gh.factory<_i1043.LoginCubit>(
      () => _i1043.LoginCubit(
        gh<_i679.LoginWithEmailUseCase>(),
        gh<_i602.LoginWithGoogleUseCase>(),
      ),
    );
    gh.factory<_i633.ForgotPasswordCubit>(
      () => _i633.ForgotPasswordCubit(gh<_i452.SendPasswordResetUseCase>()),
    );
    return this;
  }
}

class _$DiModule extends _i384.DiModule {}

class _$AuthDiModule extends _i1068.AuthDiModule {}

class _$ProfileDiModule extends _i537.ProfileDiModule {}
