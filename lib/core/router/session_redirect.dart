import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../features/profile/domain/app_user.dart';

/// Où en est l'utilisateur dans l'inscription.
enum SessionStatus { loading, signedOut, needsProfile, ready }

SessionStatus sessionStatus(
  AsyncValue<String?> auth,
  AsyncValue<AppUser?> profile,
) {
  if (!auth.hasValue) {
    // En cas d'erreur de connexion, on renvoie vers l'écran du numéro.
    return auth.hasError ? SessionStatus.signedOut : SessionStatus.loading;
  }
  if (auth.value == null) return SessionStatus.signedOut;
  if (profile.isLoading || !profile.hasValue) {
    return profile.hasError
        ? SessionStatus.needsProfile
        : SessionStatus.loading;
  }
  return profile.value == null
      ? SessionStatus.needsProfile
      : SessionStatus.ready;
}

/// Adresses des écrans.
abstract final class AppRoutes {
  static const splash = '/splash';
  static const welcome = '/welcome';
  static const login = '/login';
  static const loginCode = '/login/code';
  static const setupRole = '/setup/role';
  static const setupProfile = '/setup/profile';
  static const clientHome = '/client';
  static const clientNewRequest = '/client/new';

  /// Nouvelle demande, avec un métier présélectionné ou en mode urgent.
  static String newRequest({String? trade, bool urgent = false}) => Uri(
    path: clientNewRequest,
    queryParameters: {'trade': ?trade, if (urgent) 'urgent': '1'},
  ).toString();

  static String clientRequest(String id) => '/client/request/$id';
  static const artisanRequests = '/artisan';

  static const artisanProfile = '/artisan/profile';

  static String artisanMission(String requestId) =>
      '/artisan/mission/$requestId';

  /// Proposer son prix sur une demande (prix de départ facultatif).
  static String artisanOffer(String requestId, {int? price}) => Uri(
    path: '/artisan/offer/$requestId',
    queryParameters: {if (price != null) 'price': '$price'},
  ).toString();
  static const profile = '/profile';
  static const admin = '/admin';

  static const _authScreens = {welcome, login, loginCode};
  static const _setupScreens = {setupRole, setupProfile};

  /// Règle de navigation : renvoie l'écran où aller, ou null pour rester.
  static String? redirect({
    required SessionStatus status,
    required String location,
    required String home,
    bool hasPendingRole = false,
  }) {
    switch (status) {
      case SessionStatus.loading:
        return location == splash ? null : splash;
      case SessionStatus.signedOut:
        return _authScreens.contains(location) ? null : welcome;
      case SessionStatus.needsProfile:
        // Rôle déjà choisi sur l'écran d'accueil : directement au formulaire.
        if (_setupScreens.contains(location)) return null;
        return hasPendingRole ? setupProfile : setupRole;
      case SessionStatus.ready:
        final outside =
            location == splash ||
            _authScreens.contains(location) ||
            _setupScreens.contains(location);
        return outside ? home : null;
    }
  }
}
