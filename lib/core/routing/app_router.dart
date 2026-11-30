import 'package:flutter/material.dart';
import '../../features/home/presentation/screens/genre_movies_screen.dart';
import '../../features/home/presentation/screens/home_screen.dart';
import '../../features/movie_details/presentation/screens/movie_details_screen.dart';
import '../entities/movie_entity.dart';
import 'routes.dart';

class AppRouter {
  const AppRouter._();

  static Route<dynamic>? onGenerateRoute(RouteSettings settings) {
    switch (settings.name) {
      case Routes.initial:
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
      case Routes.movieDetails:
        final args = settings.arguments;
        final movieId = args is MovieEntity ? args.id : args as int;
        return MaterialPageRoute(
          builder: (_) => MovieDetailsScreen(movieId: movieId),
          settings: settings,
        );
      case Routes.splash:
        return MaterialPageRoute(
          builder: (_) => const Scaffold(
            body: Center(child: Text('Movies App Foundation Ready')),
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
