import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:malem/core/router/session_redirect.dart';
import 'package:malem/features/profile/domain/app_user.dart';

const _user = AppUser(uid: 'u', role: UserRole.client, name: 'Sara', phone: '');

void main() {
  group('sessionStatus', () {
    test('chargement', () {
      expect(
        sessionStatus(const AsyncLoading(), const AsyncLoading()),
        SessionStatus.loading,
      );
      expect(
        sessionStatus(const AsyncData('u'), const AsyncLoading()),
        SessionStatus.loading,
      );
    });
    test('déconnecté', () {
      expect(
        sessionStatus(const AsyncData(null), const AsyncData(null)),
        SessionStatus.signedOut,
      );
    });
    test('connecté sans profil', () {
      expect(
        sessionStatus(const AsyncData('u'), const AsyncData(null)),
        SessionStatus.needsProfile,
      );
    });
    test('compte sans mot de passe, ou mot de passe oublié', () {
      expect(
        sessionStatus(
          const AsyncData('u'),
          const AsyncData(_user),
          hasPassword: const AsyncData(false),
        ),
        SessionStatus.needsPassword,
      );
      expect(
        sessionStatus(
          const AsyncData('u'),
          const AsyncData(_user),
          resetPassword: true,
        ),
        SessionStatus.needsPassword,
      );
      expect(
        AppRoutes.redirect(
          status: SessionStatus.needsPassword,
          location: AppRoutes.clientHome,
          home: AppRoutes.clientHome,
        ),
        AppRoutes.setupPassword,
      );
    });
    test('prêt', () {
      expect(
        sessionStatus(const AsyncData('u'), const AsyncData(_user)),
        SessionStatus.ready,
      );
    });
  });

  group('AppRoutes.redirect', () {
    String? go(SessionStatus s, String loc) => AppRoutes.redirect(
      status: s,
      location: loc,
      home: AppRoutes.clientHome,
    );

    test('déconnecté → écran d’accueil', () {
      expect(
        go(SessionStatus.signedOut, AppRoutes.clientHome),
        AppRoutes.welcome,
      );
      expect(go(SessionStatus.signedOut, AppRoutes.welcome), isNull);
      expect(go(SessionStatus.signedOut, AppRoutes.login), isNull);
      expect(go(SessionStatus.signedOut, AppRoutes.loginCode), isNull);
    });
    test('sans profil → choix du rôle', () {
      expect(
        go(SessionStatus.needsProfile, AppRoutes.loginCode),
        AppRoutes.setupRole,
      );
      expect(go(SessionStatus.needsProfile, AppRoutes.setupProfile), isNull);
      // Rôle choisi sur l'accueil : directement le formulaire.
      expect(
        AppRoutes.redirect(
          status: SessionStatus.needsProfile,
          location: AppRoutes.loginCode,
          home: AppRoutes.clientHome,
          hasPendingRole: true,
        ),
        AppRoutes.setupProfile,
      );
    });
    test('prêt → accueil, sauf écrans normaux', () {
      expect(
        go(SessionStatus.ready, AppRoutes.setupProfile),
        AppRoutes.clientHome,
      );
      expect(go(SessionStatus.ready, AppRoutes.splash), AppRoutes.clientHome);
      expect(go(SessionStatus.ready, AppRoutes.welcome), AppRoutes.clientHome);
      expect(go(SessionStatus.ready, AppRoutes.profile), isNull);
      expect(go(SessionStatus.ready, AppRoutes.artisanRequests), isNull);
    });
    test('chargement → écran d’attente', () {
      expect(go(SessionStatus.loading, AppRoutes.login), AppRoutes.splash);
      expect(go(SessionStatus.loading, AppRoutes.splash), isNull);
    });
  });
}
