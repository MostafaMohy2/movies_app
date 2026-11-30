import 'package:flutter/material.dart';
import 'package:movies_app/core/routing/routes.dart';
import 'package:movies_app/features/auth/presentation/forgot_password/view/forgot_password_page.dart';
import 'package:movies_app/features/auth/presentation/login/view/login_page.dart';
import 'package:movies_app/features/auth/presentation/register/view/register_page.dart';
import 'package:movies_app/features/home/presentation/screens/genre_movies_screen.dart';
import 'package:movies_app/features/home/presentation/screens/home_screen.dart';
import 'package:movies_app/features/onboarding/presentation/pages/onboarding_page.dart';

class AppRouter {
  const AppRouter._();

  static Route<dynamic>? onGenerateRoute(RouteSettings settings) {
    switch (settings.name) {
      case Routes.initial:
      case Routes.splash:
      case Routes.onboarding:
        return MaterialPageRoute(
          builder: (_) => const OnboardingPage(),
          settings: settings,
        );
      case Routes.home:
        return MaterialPageRoute(
          builder: (_) => const HomeScreen(),
          settings: settings,
        );
      case Routes.genreMovies:
        final args = settings.arguments as GenreMoviesArgs;
        return MaterialPageRoute(
          builder: (_) => GenreMoviesScreen(
            genre: args.genre,
            initialMovies: args.initialMovies,
          ),
          settings: settings,
        );
      case Routes.login:
        return MaterialPageRoute(
          builder: (_) => const LoginPage(),
          settings: settings,
        );
      case Routes.register:
        return MaterialPageRoute(
          builder: (_) => const RegisterPage(),
          settings: settings,
        );
      case Routes.forgotPassword:
        return MaterialPageRoute(
          builder: (_) => const ForgotPasswordPage(),
          settings: settings,
        );
      default:
        return MaterialPageRoute(
          builder: (_) => Scaffold(
            body: Center(child: Text('No route defined for: ${settings.name}')),
          ),
          settings: settings,
        );
    }
  }
}
