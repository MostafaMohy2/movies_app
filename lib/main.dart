import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'core/config/app_config_cubit.dart';
import 'core/config/app_config_states.dart';
import 'core/di/service_locator.dart';
import 'core/l10n/app_localizations.dart';
import 'core/routing/app_router.dart';
import 'core/routing/routes.dart';
import 'core/theme/app_theme.dart';
import 'firebase_options.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  await initServiceLocator();
  final prefs = await SharedPreferences.getInstance();
  final hasSeenOnboarding = prefs.getBool('hasSeenOnboarding') ?? false;
  runApp(
    MoviesApp(
      initialRoute: hasSeenOnboarding ? Routes.search : Routes.onboarding,
    ),
  );
}

class MoviesApp extends StatelessWidget {
  const MoviesApp({super.key, this.initialRoute = Routes.onboarding});

  final String initialRoute;

  @override
  Widget build(BuildContext context) {
    return BlocProvider.value(
      value: sl<AppConfigCubit>()..doAction(LoadAppConfigAction()),
      child: BlocBuilder<AppConfigCubit, AppConfigStates>(
        builder: (context, configState) {
          return ScreenUtilInit(
            designSize: const Size(375, 812),
            minTextAdapt: true,
            splitScreenMode: true,
            builder: (context, child) {
              return MaterialApp(
                title: 'Movies App',
                debugShowCheckedModeBanner: false,
                theme: AppTheme.darkTheme,
                themeMode: ThemeMode.dark,
                locale: configState.locale,
                localizationsDelegates: AppLocalizations.localizationsDelegates,
                supportedLocales: AppLocalizations.supportedLocales,
                initialRoute: initialRoute,
                onGenerateRoute: AppRouter.onGenerateRoute,
              );
            },
          );
        },
      ),
    );
  }
}

