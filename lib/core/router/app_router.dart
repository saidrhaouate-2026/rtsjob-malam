import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../features/chat/presentation/chat_screen.dart';
import '../../features/feedback/presentation/feedback_screen.dart';
import '../../features/admin/presentation/admin_screen.dart';
import '../../features/artisan/profile/artisan_profile_screen.dart';
import '../../features/artisan/requests/presentation/artisan_requests_screen.dart';
import '../../features/auth/presentation/auth_providers.dart';
import '../../features/auth/presentation/otp_screen.dart';
import '../../features/offers/presentation/offer_screen.dart';
import '../../features/tracking/presentation/mission_screen.dart';
import '../../features/auth/presentation/phone_screen.dart';
import '../../features/auth/presentation/splash_screen.dart';
import '../../features/auth/presentation/welcome_screen.dart';
import '../../features/auth/presentation/password_screens.dart';
import '../../features/client/home/presentation/client_home_screen.dart';
import '../../features/map/presentation/artisans_map_screen.dart';
import '../../features/history/presentation/history_screens.dart';
import '../../features/moderation/presentation/moderation_widgets.dart';
import '../../features/profile/presentation/profile_form_screen.dart';
import '../../features/profile/presentation/profile_providers.dart';
import '../../features/profile/presentation/role_screen.dart';
import '../../features/profile/presentation/terms_widgets.dart';
import '../../features/requests/presentation/new_request_screen.dart';
import '../../features/requests/presentation/request_status_screen.dart';
import '../../features/trades/domain/trade.dart';
import '../settings/app_settings.dart';
import 'session_redirect.dart';

export 'session_redirect.dart' show AppRoutes;

/// État de la session ; ne notifie que lorsqu'il change réellement.
final sessionStatusProvider = Provider<SessionStatus>(
  (ref) => sessionStatus(
    ref.watch(authStateProvider),
    ref.watch(currentUserProvider),
    hasPassword: ref.watch(hasPasswordProvider),
    resetPassword: ref.watch(passwordResetProvider),
  ),
);

final routerProvider = Provider<GoRouter>((ref) {
  // Recalcule la navigation uniquement quand l'état de la session change
  // (connexion, déconnexion, profil créé) — pas à chaque modification du profil.
  final refresh = ValueNotifier(0);
  ref.listen(sessionStatusProvider, (_, _) => refresh.value++);
  ref.onDispose(refresh.dispose);

  return GoRouter(
    initialLocation: AppRoutes.splash,
    refreshListenable: refresh,
    redirect: (context, state) => AppRoutes.redirect(
      status: ref.read(sessionStatusProvider),
      location: state.matchedLocation,
      home: ref.read(appModeProvider) == AppMode.artisan
          ? AppRoutes.artisanRequests
          : AppRoutes.clientHome,
      hasPendingRole: ref.read(pendingRoleProvider) != null,
    ),
    routes: [
      GoRoute(path: AppRoutes.splash, builder: (_, _) => const SplashScreen()),
      GoRoute(
        path: AppRoutes.welcome,
        builder: (_, _) => const WelcomeScreen(),
      ),
      GoRoute(
        path: AppRoutes.login,
        builder: (_, _) => const PhoneScreen(),
        routes: [
          GoRoute(path: 'code', builder: (_, _) => const OtpScreen()),
          GoRoute(
            path: 'password',
            builder: (_, _) => const PasswordLoginScreen(),
          ),
        ],
      ),
      GoRoute(path: AppRoutes.setupRole, builder: (_, _) => const RoleScreen()),
      GoRoute(
        path: AppRoutes.setupTerms,
        builder: (_, _) => const TermsScreen(),
      ),
      GoRoute(
        path: AppRoutes.setupPassword,
        builder: (_, _) => const SetPasswordScreen(),
      ),
      GoRoute(
        path: AppRoutes.setupProfile,
        builder: (_, _) => const ProfileFormScreen.create(),
      ),
      GoRoute(
        path: AppRoutes.clientHome,
        builder: (_, _) => const ClientHomeScreen(),
        routes: [
          GoRoute(
            path: 'new',
            builder: (_, state) => NewRequestScreen(
              initialTrade: Trade.fromId(state.uri.queryParameters['trade']),
              urgent: state.uri.queryParameters['urgent'] == '1',
              initialDescription: state.uri.queryParameters['q'],
              fromRequestId: state.uri.queryParameters['from'],
            ),
          ),
          GoRoute(path: 'map', builder: (_, _) => const ArtisansMapScreen()),
          GoRoute(path: 'history', builder: (_, _) => const MyRequestsScreen()),
          GoRoute(
            path: 'chat/:requestId/:artisanId',
            builder: (_, state) => ChatScreen(
              requestId: state.pathParameters['requestId']!,
              artisanId: state.pathParameters['artisanId'],
            ),
          ),
          GoRoute(
            path: 'request/:id',
            builder: (_, state) =>
                RequestStatusScreen(requestId: state.pathParameters['id']!),
          ),
        ],
      ),
      GoRoute(
        path: AppRoutes.artisanRequests,
        builder: (_, _) => const ArtisanRequestsScreen(),
        routes: [
          GoRoute(
            path: 'profile',
            builder: (_, _) => const ArtisanProfileScreen(),
          ),
          GoRoute(path: 'history', builder: (_, _) => const MyJobsScreen()),
          GoRoute(
            path: 'chat/:id',
            builder: (_, state) =>
                ChatScreen(requestId: state.pathParameters['id']!),
          ),
          GoRoute(
            path: 'mission/:id',
            builder: (_, state) =>
                MissionScreen(requestId: state.pathParameters['id']!),
          ),
          GoRoute(
            path: 'offer/:id',
            builder: (_, state) => OfferScreen(
              requestId: state.pathParameters['id']!,
              initialPrice: int.tryParse(
                state.uri.queryParameters['price'] ?? '',
              ),
            ),
          ),
        ],
      ),
      GoRoute(path: AppRoutes.admin, builder: (_, _) => const AdminScreen()),
      GoRoute(
        path: AppRoutes.profile,
        builder: (_, _) => const ProfileFormScreen.edit(),
        routes: [
          GoRoute(
            path: 'password',
            builder: (_, _) => const SetPasswordScreen(change: true),
          ),
          GoRoute(
            path: 'blocked',
            builder: (_, _) => const BlockedUsersScreen(),
          ),
          GoRoute(path: 'feedback', builder: (_, _) => const FeedbackScreen()),
        ],
      ),
    ],
  );
});
