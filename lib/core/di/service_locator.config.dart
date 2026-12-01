// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format width=80

// **************************************************************************
// InjectableConfigGenerator
// **************************************************************************

// ignore_for_file: type=lint
// coverage:ignore-file

// ignore_for_file: no_leading_underscores_for_library_prefixes

import 'package:dio/dio.dart' as _i361;
import 'package:get_it/get_it.dart' as _i174;
import 'package:injectable/injectable.dart' as _i526;
import 'package:movies_app/core/di/di_module.dart' as _i384;
import 'package:movies_app/core/network/api_service.dart' as _i995;
import 'package:movies_app/features/browse/data/browse_repository.dart' as _i701;
import 'package:movies_app/features/browse/presentation/cubit/browse_cubit.dart' as _i702;
import 'package:shared_preferences/shared_preferences.dart' as _i460;

extension GetItInjectableX on _i174.GetIt {
  // initializes the registration of main-scope dependencies inside of GetIt
  Future<_i174.GetIt> init({
    String? environment,
    _i526.EnvironmentFilter? environmentFilter,
  }) async {
    final gh = _i526.GetItHelper(this, environment, environmentFilter);
    final diModule = _$DiModule();
    await gh.factoryAsync<_i460.SharedPreferences>(
      () => diModule.sharedPreferences,
      preResolve: true,
    );
    gh.lazySingleton<_i361.Dio>(() => diModule.dio);
    gh.lazySingleton<_i995.ApiService>(() => diModule.apiService);
    gh.lazySingleton<_i701.BrowseRepository>(() => _i701.BrowseRepository());
    gh.factory<_i702.BrowseCubit>(
      () => _i702.BrowseCubit(gh<_i701.BrowseRepository>()),
    );
    return this;
  }
}

class _$DiModule extends _i384.DiModule {}
