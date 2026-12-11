import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../features/profile/domain/app_user.dart';

/// Où en est l'utilisateur dans l'inscription.
enum SessionStatus {
  loading,
  signedOut,
  needsProfile,
  needsTerms,
  needsPassword,
  ready,
}

SessionStatus sessionStatus(
  AsyncValue<String?> auth,
  AsyncValue<AppUser?> profile, {
  AsyncValue<bool> hasPassword = const AsyncData(true),
  bool resetPassword = false,
}) {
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
  if (profile.value == null) return SessionStatus.needsProfile;
  // Conditions d'utilisation pas encore acceptées (ou nouvelle version).
  if (profile.value!.needsTerms) return SessionStatus.needsTerms;
  // Compte sans mot de passe (créé avant cette fonction) ou « mot de passe
  // oublié » : on choisit un mot de passe avant d'aller plus loin.
  if (resetPassword) return SessionStatus.needsPassword;
  if (!hasPassword.hasValue) return SessionStatus.loading;
  return hasPassword.value! ? SessionStatus.ready : SessionStatus.needsPassword;
}

/// Adresses des écrans.
abstract final class AppRoutes {
  static const splash = '/splash';
  static const welcome = '/welcome';
  static const login = '/login';
  static const loginCode = '/login/code';
  static const loginPassword = '/login/password';
  static const setupPassword = '/setup/password';
  static const setupTerms = '/setup/terms';
  static const changePassword = '/profile/password';
  static const blockedUsers = '/profile/blocked';
  static const feedback = '/profile/feedback';
  static const setupRole = '/setup/role';
  static const setupProfile = '/setup/profile';
  static const clientHome = '/client';
  static const clientNewRequest = '/client/new';

  /// Nouvelle demande, avec un métier présélectionné ou en mode urgent.
  static String newRequest({
    String? trade,
    bool urgent = false,
    String? description,
    String? from,
  }) => Uri(
    path: clientNewRequest,
    queryParameters: {
      'trade': ?trade,
      if (urgent) 'urgent': '1',
      'q': ?description,
      'from': ?from,
    },
  ).toString();

  static String clientRequest(String id) => '/client/request/$id';

  /// Discussion du client avec un artisan sur une demande.
  static String clientChat(String requestId, String artisanId) =>
      '/client/chat/$requestId/$artisanId';

  /// Discussion de l'artisan connecté avec le client d'une demande.
  static String artisanChat(String requestId) => '/artisan/chat/$requestId';
  static const clientMap = '/client/map';
  static const clientHistory = '/client/history';
  static const artisanHistory = '/artisan/history';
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

  static const _authScreens = {welcome, login, loginCode, loginPassword};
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
      case SessionStatus.needsTerms:
        return location == setupTerms ? null : setupTerms;
      case SessionStatus.needsPassword:
        return location == setupPassword ? null : setupPassword;
      case SessionStatus.ready:
        final outside =
            location == splash ||
            _authScreens.contains(location) ||
            _setupScreens.contains(location) ||
            location == setupPassword ||
            location == setupTerms;
        return outside ? home : null;
    }
  }
}
