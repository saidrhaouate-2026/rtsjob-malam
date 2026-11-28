import 'dart:async';

import '../../features/auth/data/auth_repository.dart';
import '../../features/profile/data/user_repository.dart';
import '../../features/profile/domain/app_user.dart';
import '../../features/trades/domain/trade.dart';

/// Fausse authentification, sans Firebase : le code est toujours [validCode].
/// Utilisée par les tests et par la version de démonstration (main_preview).
class FakeAuthRepository implements AuthRepository {
  FakeAuthRepository({this.validCode = '123456', String? signedInUid})
    : _uid = signedInUid {
    _controller.add(_uid);
  }

  final String validCode;
  final _controller = StreamController<String?>.broadcast();
  String? _uid;
  String? _phone;
  String? _pendingPhone;

  @override
  Stream<String?> authStateChanges() async* {
    yield _uid;
    yield* _controller.stream;
  }

  @override
  String? get currentUid => _uid;

  @override
  String? get currentPhone => _phone;

  @override
  Future<PhoneVerification> sendCode(
    String phoneE164, {
    int? resendToken,
  }) async {
    _pendingPhone = phoneE164;
    return const CodeSent(verificationId: 'fake-verification', resendToken: 1);
  }

  @override
  Future<void> confirmCode(String verificationId, String smsCode) async {
    if (smsCode != validCode) {
      throw const AuthException(AuthFailure.invalidCode);
    }
    _phone = _pendingPhone;
    _uid = 'uid-${_phone ?? 'demo'}';
    _controller.add(_uid);
  }

  @override
  Future<void> signOut() async {
    _uid = null;
    _phone = null;
    _controller.add(null);
  }
}

/// Profils gardés en mémoire (perdus à la fermeture).
class InMemoryUserRepository implements UserRepository {
  final _users = <String, AppUser>{};
  final artisanTrades = <String, List<Trade>>{};
  final _changes = StreamController<void>.broadcast();

  AppUser? userFor(String uid) => _users[uid];

  @override
  Stream<AppUser?> watchUser(String uid) async* {
    yield _users[uid];
    await for (final _ in _changes.stream) {
      yield _users[uid];
    }
  }

  @override
  Future<void> createProfile(
    AppUser user, {
    List<Trade> trades = const [],
  }) async {
    _users[user.uid] = user;
    if (user.role == UserRole.artisan) artisanTrades[user.uid] = trades;
    _changes.add(null);
  }

  @override
  Future<void> updateProfile(AppUser user) async {
    _users[user.uid] = user;
    _changes.add(null);
  }
}
