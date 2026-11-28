import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../features/artisan/requests/presentation/artisan_requests_screen.dart';
import '../../features/client/home/presentation/client_home_screen.dart';
import '../../features/onboarding/presentation/welcome_screen.dart';

/// Adresses des écrans, utilisées partout au lieu de chaînes en dur.
abstract final class AppRoutes {
  static const welcome = '/';
  static const clientHome = '/client';
  static const artisanRequests = '/artisan';
}

final routerProvider = Provider<GoRouter>((ref) {
  return GoRouter(
    initialLocation: AppRoutes.welcome,
    routes: [
      GoRoute(
        path: AppRoutes.welcome,
        builder: (context, state) => const WelcomeScreen(),
      ),
      GoRoute(
        path: AppRoutes.clientHome,
        builder: (context, state) => const ClientHomeScreen(),
      ),
      GoRoute(
        path: AppRoutes.artisanRequests,
        builder: (context, state) => const ArtisanRequestsScreen(),
      ),
    ],
  );
});
