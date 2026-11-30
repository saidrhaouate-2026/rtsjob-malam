import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart';

/// Erreurs d'inscription, traduites en messages clairs à l'écran.
enum AuthFailure {
  invalidPhone,
  invalidCode,
  sessionExpired,
  tooManyRequests,
  network,
  wrongPassword,
  weakPassword,
  requiresRecentLogin,
  unknown,
}

/// Mot de passe lié au numéro de téléphone. Firebase range un mot de passe
/// avec une adresse e-mail : on utilise une adresse technique tirée du numéro
/// (jamais montrée, aucun e-mail n'est envoyé).
abstract final class PhonePassword {
  static const minLength = 8;
  static const maxLength = 64;

  static String emailFor(String phoneE164) =>
      '${phoneE164.replaceAll(RegExp(r'[^0-9]'), '')}@tel.malem.app';

  static bool isValid(String value) =>
      value.length >= minLength && value.length <= maxLength;
}

class AuthException implements Exception {
  const AuthException(this.failure, [this.debugMessage]);

  final AuthFailure failure;
  final String? debugMessage;

  @override
  String toString() => 'AuthException($failure, $debugMessage)';
}

/// Résultat de l'envoi du SMS.
sealed class PhoneVerification {
  const PhoneVerification();
}

/// Le SMS est parti : il faut saisir le code.
class CodeSent extends PhoneVerification {
  const CodeSent({required this.verificationId, this.resendToken});

  final String verificationId;
  final int? resendToken;
}

/// Android a lu le SMS tout seul : l'utilisateur est déjà connecté.
class AutoVerified extends PhoneVerification {
  const AutoVerified();
}

/// Tout ce dont l'application a besoin pour l'authentification.
/// Une version factice existe pour les tests (voir core/dev).
abstract class AuthRepository {
  /// uid de l'utilisateur connecté, ou null. Émet à chaque changement.
  Stream<String?> authStateChanges();

  String? get currentUid;
  String? get currentPhone;

  Future<PhoneVerification> sendCode(String phoneE164, {int? resendToken});
  Future<void> confirmCode(String verificationId, String smsCode);
  Future<void> signOut();

  /// true si le compte connecté a déjà un mot de passe.
  Stream<bool> hasPasswordChanges();

  /// Connexion avec le numéro et le mot de passe (sans SMS).
  Future<void> signInWithPassword(String phoneE164, String password);

  /// Crée ou change le mot de passe du compte connecté.
  Future<void> setPassword(String password);
}

class FirebaseAuthRepository implements AuthRepository {
  FirebaseAuthRepository(this._auth);

  final FirebaseAuth _auth;

  @override
  Stream<String?> authStateChanges() =>
      _auth.authStateChanges().map((user) => user?.uid);

  @override
  String? get currentUid => _auth.currentUser?.uid;

  @override
  String? get currentPhone => _auth.currentUser?.phoneNumber;

  @override
  Future<PhoneVerification> sendCode(String phoneE164, {int? resendToken}) {
    final completer = Completer<PhoneVerification>();
    _auth.verifyPhoneNumber(
      phoneNumber: phoneE164,
      forceResendingToken: resendToken,
      timeout: const Duration(seconds: 60),
      verificationCompleted: (credential) async {
        // Lecture automatique du SMS (Android uniquement).
        try {
          await _auth.signInWithCredential(credential);
          if (!completer.isCompleted) completer.complete(const AutoVerified());
        } on FirebaseAuthException catch (e) {
          if (!completer.isCompleted) completer.completeError(_map(e));
        }
      },
      verificationFailed: (e) {
        if (!completer.isCompleted) completer.completeError(_map(e));
      },
      codeSent: (verificationId, token) {
        if (!completer.isCompleted) {
          completer.complete(
            CodeSent(verificationId: verificationId, resendToken: token),
          );
        }
      },
      codeAutoRetrievalTimeout: (_) {},
    );
    return completer.future;
  }

  @override
  Future<void> confirmCode(String verificationId, String smsCode) async {
    try {
      await _auth.signInWithCredential(
        PhoneAuthProvider.credential(
          verificationId: verificationId,
          smsCode: smsCode,
        ),
      );
    } on FirebaseAuthException catch (e) {
      throw _map(e);
    }
  }

  @override
  Future<void> signOut() => _auth.signOut();

  static bool _hasPassword(User? u) =>
      u?.providerData.any((p) => p.providerId == 'password') ?? false;

  @override
  Stream<bool> hasPasswordChanges() => _auth.userChanges().map(_hasPassword);

  @override
  Future<void> signInWithPassword(String phoneE164, String password) async {
    try {
      await _auth.signInWithEmailAndPassword(
        email: PhonePassword.emailFor(phoneE164),
        password: password,
      );
    } on FirebaseAuthException catch (e) {
      throw _map(e);
    }
  }

  @override
  Future<void> setPassword(String password) async {
    final user = _auth.currentUser;
    final phone = user?.phoneNumber;
    if (user == null || phone == null) {
      throw const AuthException(AuthFailure.unknown, 'no-phone-user');
    }
    try {
      if (_hasPassword(user)) {
        await user.updatePassword(password);
      } else {
        await user.linkWithCredential(
          EmailAuthProvider.credential(
            email: PhonePassword.emailFor(phone),
            password: password,
          ),
        );
      }
      await user.reload();
    } on FirebaseAuthException catch (e) {
      throw _map(e);
    }
  }

  static AuthException _map(FirebaseAuthException e) {
    final failure = switch (e.code) {
      'invalid-phone-number' ||
      'missing-phone-number' => AuthFailure.invalidPhone,
      'invalid-verification-code' ||
      'missing-verification-code' => AuthFailure.invalidCode,
      'session-expired' || 'code-expired' => AuthFailure.sessionExpired,
      'too-many-requests' || 'quota-exceeded' => AuthFailure.tooManyRequests,
      'network-request-failed' => AuthFailure.network,
      'wrong-password' ||
      'invalid-credential' ||
      'invalid-login-credentials' ||
      'user-not-found' ||
      'invalid-email' => AuthFailure.wrongPassword,
      'weak-password' => AuthFailure.weakPassword,
      'requires-recent-login' => AuthFailure.requiresRecentLogin,
      _ => AuthFailure.unknown,
    };
    return AuthException(failure, '${e.code}: ${e.message}');
  }
}
