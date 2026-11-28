import 'dart:async';

import '../../features/artisan/data/artisan_repository.dart';
import '../../features/artisan/domain/artisan_profile.dart';
import '../../features/auth/data/auth_repository.dart';
import '../../features/offers/data/offer_repository.dart';
import '../../features/offers/domain/offer.dart';
import '../../features/profile/data/user_repository.dart';
import '../../features/requests/data/location_service.dart';
import '../../features/requests/data/request_repository.dart';
import '../../features/requests/domain/service_request.dart';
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
/// Avec [artisans], l'inscription d'un artisan crée aussi sa fiche, comme
/// dans Firestore ; [autoApprove] la valide directement (démo).
class InMemoryUserRepository implements UserRepository {
  InMemoryUserRepository({this.artisans, this.autoApprove = false});

  final InMemoryArtisanRepository? artisans;
  final bool autoApprove;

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
    if (user.role == UserRole.artisan) {
      artisanTrades[user.uid] = trades;
      artisans?.put(
        ArtisanProfile(
          uid: user.uid,
          trades: trades,
          status: autoApprove ? ArtisanStatus.approved : ArtisanStatus.pending,
          online: false,
        ),
      );
    }
    _changes.add(null);
  }

  @override
  Future<String> diagnoseWriteFailure(
    String uid, {
    required String phoneSent,
  }) async => '';

  @override
  Future<void> updateProfile(AppUser user) async {
    _users[user.uid] = user;
    _changes.add(null);
  }
}

/// Demandes gardées en mémoire.
class InMemoryRequestRepository implements RequestRepository {
  InMemoryRequestRepository({DateTime Function()? clock})
    : _clock = clock ?? DateTime.now;

  final DateTime Function() _clock;
  final requests = <String, ServiceRequest>{};
  final _changes = StreamController<void>.broadcast();
  int _next = 1;

  @override
  Future<String> create(RequestDraft draft, {required String clientId}) async {
    final id = 'req-${_next++}';
    final now = _clock();
    requests[id] = ServiceRequest(
      id: id,
      clientId: clientId,
      trade: draft.trade,
      description: draft.description.trim(),
      address: draft.address.trim(),
      location: draft.location,
      when: draft.when,
      clientPrice: draft.clientPrice,
      status: RequestStatus.open,
      expiresAt: now.add(ServiceRequest.openDuration),
      createdAt: now,
    );
    _changes.add(null);
    return id;
  }

  @override
  Stream<ServiceRequest?> watch(String requestId) async* {
    yield requests[requestId];
    await for (final _ in _changes.stream) {
      yield requests[requestId];
    }
  }

  ServiceRequest? _latest(String clientId) {
    final mine = requests.values.where((r) => r.clientId == clientId).toList()
      ..sort((a, b) => b.createdAt!.compareTo(a.createdAt!));
    return mine.isEmpty ? null : mine.first;
  }

  @override
  Stream<ServiceRequest?> watchLatestForClient(String clientId) async* {
    yield _latest(clientId);
    await for (final _ in _changes.stream) {
      yield _latest(clientId);
    }
  }

  @override
  Future<String> diagnoseCreateFailure(String clientId) async => '';

  /// Ajoute une demande d'un autre client (tests, démo).
  void addRequest(ServiceRequest r) {
    requests[r.id] = r;
    _changes.add(null);
  }

  List<ServiceRequest> _open(List<Trade> trades) => [
    for (final r in requests.values)
      if (r.status == RequestStatus.open && trades.contains(r.trade)) r,
  ];

  @override
  Stream<List<ServiceRequest>> watchOpen(List<Trade> trades) async* {
    yield _open(trades);
    await for (final _ in _changes.stream) {
      yield _open(trades);
    }
  }

  @override
  Future<void> cancel(String requestId) async {
    final r = requests[requestId];
    if (r == null) return;
    requests[requestId] = ServiceRequest(
      id: r.id,
      clientId: r.clientId,
      trade: r.trade,
      description: r.description,
      address: r.address,
      location: r.location,
      when: r.when,
      clientPrice: r.clientPrice,
      status: RequestStatus.cancelled,
      expiresAt: r.expiresAt,
      createdAt: r.createdAt,
    );
    _changes.add(null);
  }
}

/// Fausse localisation : toujours Tanger (Malabata).
class FakeLocationService implements LocationService {
  FakeLocationService({this.failure, this.knownAddresses = true});

  /// Si non null, « Utiliser ma position » échoue avec cette erreur.
  LocationFailure? failure;

  /// Si false, aucune adresse tapée à la main n'est trouvée.
  bool knownAddresses;

  static const malabata = GeoLocation(lat: 35.7780, lng: -5.7870);

  @override
  Future<GeoLocation> currentPosition() async {
    if (failure != null) throw LocationException(failure!);
    return malabata;
  }

  @override
  Future<String?> addressFor(GeoLocation location) async =>
      'Avenue Mohammed VI, Malabata, Tanger';

  @override
  Future<GeoLocation?> locate(String address) async =>
      knownAddresses ? malabata : null;
}

/// Fiches artisans en mémoire.
class InMemoryArtisanRepository implements ArtisanRepository {
  final artisans = <String, ArtisanProfile>{};
  final _changes = StreamController<void>.broadcast();

  void put(ArtisanProfile a) {
    artisans[a.uid] = a;
    _changes.add(null);
  }

  @override
  Stream<ArtisanProfile?> watch(String uid) async* {
    yield artisans[uid];
    await for (final _ in _changes.stream) {
      yield artisans[uid];
    }
  }

  @override
  Future<void> setOnline(
    String uid, {
    required bool online,
    GeoLocation? at,
  }) async {
    final a = artisans[uid];
    if (a == null) return;
    put(
      ArtisanProfile(
        uid: a.uid,
        trades: a.trades,
        status: a.status,
        online: online,
        location: at ?? a.location,
        rating: a.rating,
        ratingCount: a.ratingCount,
        jobsCount: a.jobsCount,
      ),
    );
  }
}

/// Offres en mémoire, clé « demande/artisan ».
class InMemoryOfferRepository implements OfferRepository {
  final offers = <String, Offer>{};
  final _changes = StreamController<void>.broadcast();

  static String key(String requestId, String artisanId) =>
      '$requestId/$artisanId';

  @override
  Stream<Offer?> watchMine(String requestId, String artisanId) async* {
    yield offers[key(requestId, artisanId)];
    await for (final _ in _changes.stream) {
      yield offers[key(requestId, artisanId)];
    }
  }

  @override
  Future<void> submit(
    String requestId,
    OfferDraft draft, {
    required String artisanId,
    required String artisanName,
  }) async {
    offers[key(requestId, artisanId)] = Offer(
      requestId: requestId,
      artisanId: artisanId,
      artisanName: artisanName,
      price: draft.price,
      etaMinutes: draft.etaMinutes,
      message: draft.message.trim(),
      status: OfferStatus.pending,
      createdAt: DateTime.now(),
    );
    _changes.add(null);
  }

  @override
  Future<void> withdraw(String requestId, String artisanId) async {
    final o = offers[key(requestId, artisanId)];
    if (o == null) return;
    offers[key(requestId, artisanId)] = Offer(
      requestId: o.requestId,
      artisanId: o.artisanId,
      artisanName: o.artisanName,
      price: o.price,
      etaMinutes: o.etaMinutes,
      message: o.message,
      status: OfferStatus.withdrawn,
      createdAt: o.createdAt,
    );
    _changes.add(null);
  }
}
