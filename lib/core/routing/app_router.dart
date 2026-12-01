import 'package:flutter/material.dart';

import '../../features/browse/presentation/pages/browse_page.dart';
import '../../features/movie_details/presentation/pages/movie_details_page.dart';
import '../../features/onboarding/presentation/pages/onboarding_page.dart';
import '../entities/movie_entity.dart';
import 'routes.dart';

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
      case Routes.browse:
        return MaterialPageRoute(
          builder: (_) => const BrowsePage(),
          settings: settings,
        );
      case Routes.movieDetails:
        final movie = settings.arguments;
        if (movie is MovieEntity) {
          return MaterialPageRoute(
            builder: (_) => MovieDetailsPage(movie: movie),
            settings: settings,
          );
        }
        return MaterialPageRoute(
          builder: (_) => const Scaffold(
            body: Center(child: Text('Movie details unavailable')),
          ),
          settings: settings,
        );
      default:
        return MaterialPageRoute(
          builder: (_) => Scaffold(
            body: Center(child: Text('No route defined for ${settings.name}')),
          ),
          settings: settings,
        );
    }
  }
}
