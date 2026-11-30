import 'package:flutter/material.dart';

import '../../features/browse/presentation/pages/browse_page.dart';
import '../../features/onboarding/presentation/pages/onboarding_page.dart';
import '../../features/search/presentation/pages/search_page.dart';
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
      case Routes.search:
        return MaterialPageRoute(builder: (_) => const SearchPage(), settings: settings);
      case Routes.browse:
        return MaterialPageRoute(
          builder: (_) => const BrowsePage(),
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

