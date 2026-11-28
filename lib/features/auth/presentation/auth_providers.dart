import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/auth_repository.dart';

final authRepositoryProvider = Provider<AuthRepository>(
  (ref) => FirebaseAuthRepository(FirebaseAuth.instance),
);

/// uid de l'utilisateur connecté (null = déconnecté).
final authStateProvider = StreamProvider<String?>(
  (ref) => ref.watch(authRepositoryProvider).authStateChanges(),
);

/// État de l'inscription par téléphone (numéro saisi, SMS envoyé…).
class PhoneAuthState {
  const PhoneAuthState({
    this.phone,
    this.verificationId,
    this.resendToken,
    this.busy = false,
    this.error,
  });

  final String? phone;
  final String? verificationId;
  final int? resendToken;
  final bool busy;
  final AuthFailure? error;

  PhoneAuthState copyWith({
    String? phone,
    String? verificationId,
    int? resendToken,
    bool? busy,
    AuthFailure? error,
    bool clearError = false,
  }) => PhoneAuthState(
    phone: phone ?? this.phone,
    verificationId: verificationId ?? this.verificationId,
    resendToken: resendToken ?? this.resendToken,
    busy: busy ?? this.busy,
    error: clearError ? null : (error ?? this.error),
  );
}

class PhoneAuthController extends Notifier<PhoneAuthState> {
  @override
  PhoneAuthState build() => const PhoneAuthState();

  AuthRepository get _repo => ref.read(authRepositoryProvider);

  /// Envoie le SMS. Renvoie true s'il faut afficher l'écran du code.
  Future<bool> sendCode(String phoneE164, {bool resend = false}) async {
    state = state.copyWith(phone: phoneE164, busy: true, clearError: true);
    try {
      final result = await _repo.sendCode(
        phoneE164,
        resendToken: resend ? state.resendToken : null,
      );
      switch (result) {
        case CodeSent(:final verificationId, :final resendToken):
          state = state.copyWith(
            verificationId: verificationId,
            resendToken: resendToken,
            busy: false,
          );
          return true;
        case AutoVerified():
          state = state.copyWith(busy: false);
          return false;
      }
    } on AuthException catch (e) {
      state = state.copyWith(busy: false, error: e.failure);
      return false;
    } catch (_) {
      state = state.copyWith(busy: false, error: AuthFailure.unknown);
      return false;
    }
  }

  /// Vérifie le code. En cas de succès, la navigation suit automatiquement.
  Future<void> confirmCode(String code) async {
    final id = state.verificationId;
    if (id == null) {
      state = state.copyWith(error: AuthFailure.sessionExpired);
      return;
    }
    state = state.copyWith(busy: true, clearError: true);
    try {
      await _repo.confirmCode(id, code);
      state = state.copyWith(busy: false);
    } on AuthException catch (e) {
      state = state.copyWith(busy: false, error: e.failure);
    } catch (_) {
      state = state.copyWith(busy: false, error: AuthFailure.unknown);
    }
  }

  void reset() => state = const PhoneAuthState();
}

final phoneAuthControllerProvider =
    NotifierProvider<PhoneAuthController, PhoneAuthState>(
      PhoneAuthController.new,
    );
