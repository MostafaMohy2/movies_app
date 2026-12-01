import 'package:flutter/material.dart';
import 'package:movies_app/core/entities/movie_entity.dart';
import 'package:movies_app/core/routing/routes.dart';
import 'package:movies_app/features/auth/presentation/forgot_password/view/forgot_password_page.dart';
import 'package:movies_app/features/auth/presentation/login/view/login_page.dart';
import 'package:movies_app/features/auth/presentation/register/view/register_page.dart';
import 'package:movies_app/features/browse/presentation/pages/browse_page.dart';
import 'package:movies_app/features/home/presentation/screens/genre_movies_screen.dart';
import 'package:movies_app/features/home/presentation/screens/home_screen.dart';
import 'package:movies_app/features/movie_details/presentation/screens/movie_details_screen.dart';
import 'package:movies_app/features/onboarding/presentation/pages/onboarding_page.dart';
import 'package:movies_app/features/profile/domain/entities/user_profile_entity.dart';
import 'package:movies_app/features/profile/presentation/profile/view/profile_page.dart';
import 'package:movies_app/features/profile/presentation/update_profile/view/update_profile_page.dart';
import 'package:movies_app/features/search/presentation/pages/search_page.dart';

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
      case Routes.search:
        return MaterialPageRoute(
          builder: (_) => const SearchPage(),
          settings: settings,
        );
      case Routes.home:
        return MaterialPageRoute(
          builder: (_) => const HomeScreen(),
          settings: settings,
        );
      case Routes.browse:
        return MaterialPageRoute(
          builder: (_) => const BrowsePage(),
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
      case Routes.movieDetails:
        final args = settings.arguments;
        final movieId = args is MovieEntity ? args.id : args as int;
        return MaterialPageRoute(
          builder: (_) => MovieDetailsScreen(movieId: movieId),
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
      case Routes.profile:
        return MaterialPageRoute(
          builder: (_) => const ProfilePage(),
          settings: settings,
        );
      case Routes.updateProfile:
        final args = settings.arguments;
        return MaterialPageRoute(
          builder: (_) => UpdateProfilePage(
            initialProfile: args is UserProfileEntity ? args : null,
          ),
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
