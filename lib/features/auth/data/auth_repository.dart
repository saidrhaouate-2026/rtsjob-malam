import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart';

/// Erreurs d'inscription, traduites en messages clairs à l'écran.
enum AuthFailure {
  invalidPhone,
  invalidCode,
  sessionExpired,
  tooManyRequests,
  network,
  unknown,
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

  static AuthException _map(FirebaseAuthException e) {
    final failure = switch (e.code) {
      'invalid-phone-number' ||
      'missing-phone-number' => AuthFailure.invalidPhone,
      'invalid-verification-code' ||
      'missing-verification-code' => AuthFailure.invalidCode,
      'session-expired' || 'code-expired' => AuthFailure.sessionExpired,
      'too-many-requests' || 'quota-exceeded' => AuthFailure.tooManyRequests,
      'network-request-failed' => AuthFailure.network,
      _ => AuthFailure.unknown,
    };
    return AuthException(failure, '${e.code}: ${e.message}');
  }
}
