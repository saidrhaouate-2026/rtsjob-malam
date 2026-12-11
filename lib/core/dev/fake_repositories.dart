import 'dart:async';

import '../../features/admin/data/admin_repository.dart';
import '../../features/admin/domain/admin_stats.dart';
import '../../features/artisan/data/artisan_repository.dart';
import '../../features/artisan/domain/artisan_profile.dart';
import '../../features/auth/data/auth_repository.dart';
import '../../features/media/data/media_services.dart';
import '../../features/offers/data/offer_repository.dart';
import '../../features/offers/domain/offer.dart';
import '../../features/profile/data/user_repository.dart';
import '../../features/requests/data/location_service.dart';
import '../../features/requests/data/request_repository.dart';
import '../../features/requests/domain/service_request.dart';
import '../../features/reviews/data/review_repository.dart';
import '../../features/reviews/domain/review.dart';
import '../../features/profile/domain/app_user.dart';
import '../../features/trades/domain/trade.dart';
import '../../features/tracking/domain/tracked_position.dart';

/// Fausse authentification, sans Firebase : le code est toujours [validCode].
/// Utilisée par les tests et par la version de démonstration (main_preview).
class FakeAuthRepository implements AuthRepository {
  FakeAuthRepository({
    this.validCode = '123456',
    String? signedInUid,
    this.signedInHasPassword = true,
  }) : _uid = signedInUid {
    _controller.add(_uid);
  }

  final String validCode;

  /// Compte déjà connecté au démarrage (tests) : a-t-il un mot de passe ?
  final bool signedInHasPassword;
  final _controller = StreamController<String?>.broadcast();
  String? _uid;
  String? _phone;
  String? _pendingPhone;

  /// Mots de passe par numéro (comme les comptes Firebase).
  final passwords = <String, String>{};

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
    _google = false;
    _controller.add(null);
  }

  bool get _hasPassword => _google
      ? true
      : _phone == null
      ? _uid != null && signedInHasPassword
      : passwords.containsKey(_phone);

  @override
  Stream<bool> hasPasswordChanges() async* {
    yield _hasPassword;
    await for (final _ in _controller.stream) {
      yield _hasPassword;
    }
  }

  @override
  Future<void> signInWithPassword(String phoneE164, String password) async {
    if (passwords[phoneE164] != password) {
      throw const AuthException(AuthFailure.wrongPassword);
    }
    _phone = phoneE164;
    _uid = 'uid-$phoneE164';
    _controller.add(_uid);
  }

  /// Compte Google connecté (pas de numéro vérifié, pas de mot de passe).
  bool _google = false;

  /// Les tests peuvent simuler une fenêtre Google fermée.
  bool googleCancels = false;

  @override
  bool get usesGoogle => _google;

  @override
  Future<void> signInWithGoogle() async {
    if (googleCancels) throw const AuthException(AuthFailure.cancelled);
    _google = true;
    _phone = null;
    _uid = 'uid-google';
    _controller.add(_uid);
  }

  @override
  Future<void> setPassword(String password) async {
    final phone = _phone;
    if (phone == null) throw const AuthException(AuthFailure.unknown);
    passwords[phone] = password;
    _controller.add(_uid);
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

  /// Jetons de notification et langues enregistrés (uid → (jeton, langue)).
  final devices = <String, (String?, String)>{};

  @override
  Future<void> saveDevice(
    String uid, {
    String? token,
    required String locale,
  }) async => devices[uid] = (token, locale);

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

  final deletionRequests = <String>{};

  @override
  Future<void> acceptTerms(String uid) async {
    final u = _users[uid];
    if (u == null) return;
    _users[uid] = AppUser(
      uid: u.uid,
      role: u.role,
      name: u.name,
      phone: u.phone,
      firstName: u.firstName,
      lastName: u.lastName,
      city: u.city,
      district: u.district,
      photoUrl: u.photoUrl,
      createdAt: u.createdAt,
    );
    _changes.add(null);
  }

  @override
  Future<void> requestDeletion(String uid) async {
    deletionRequests.add(uid);
  }

  @override
  Future<void> setPhoto(String uid, String? path) async {
    final u = _users[uid];
    if (u == null) return;
    _users[uid] = u.copyWith(photoUrl: () => path);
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

  List<ServiceRequest> _forClient(String clientId) =>
      [
        for (final r in requests.values)
          if (r.clientId == clientId) r,
      ]..sort(
        (a, b) =>
            (b.createdAt ?? b.expiresAt).compareTo(a.createdAt ?? a.expiresAt),
      );

  @override
  Stream<List<ServiceRequest>> watchForClient(String clientId) async* {
    yield _forClient(clientId);
    await for (final _ in _changes.stream) {
      yield _forClient(clientId);
    }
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

  /// Offres liées (pour l'acceptation) et codes de début privés.
  InMemoryOfferRepository? offers;
  final startCodes = <String, String>{};

  final clientPhones = <String, String>{};

  /// Fiches artisans liées (compteur d'interventions).
  InMemoryArtisanRepository? artisans;

  @override
  Future<String> acceptOffer(
    ServiceRequest request,
    Offer offer, {
    required String clientPhone,
  }) async {
    final current = requests[request.id];
    if (current == null || current.status != RequestStatus.open) {
      throw StateError('request-not-open');
    }
    final code = StartCode.generate();
    requests[request.id] = current.copyWith(
      status: RequestStatus.assigned,
      assignedArtisanId: offer.artisanId,
      acceptedOfferId: offer.artisanId,
      agreedPrice: offer.price,
    );
    startCodes[request.id] = code;
    clientPhones[request.id] = clientPhone;
    for (final o in offers?.forRequest(request.id) ?? const <Offer>[]) {
      if (o.artisanId == offer.artisanId) {
        offers!.put(o.withStatus(OfferStatus.accepted));
      } else if (o.status == OfferStatus.pending) {
        offers!.put(o.withStatus(OfferStatus.declined));
      }
    }
    _changes.add(null);
    return code;
  }

  @override
  Stream<String?> watchStartCode(String requestId) async* {
    yield startCodes[requestId];
    await for (final _ in _changes.stream) {
      yield startCodes[requestId];
    }
  }

  @override
  Future<void> attachMedia(
    String requestId, {
    required List<String> photos,
    String? voicePath,
  }) async {
    final r = requests[requestId];
    if (r == null) return;
    requests[requestId] = r.copyWith(photos: photos, voicePath: voicePath);
    _changes.add(null);
  }

  @override
  Stream<String?> watchClientPhone(String requestId) async* {
    yield clientPhones[requestId];
    await for (final _ in _changes.stream) {
      yield clientPhones[requestId];
    }
  }

  void _setStatus(String id, RequestStatus s, {DateTime? doneAt}) {
    final r = requests[id];
    if (r == null) return;
    requests[id] = r.copyWith(status: s, doneAt: doneAt);
    _changes.add(null);
  }

  @override
  Future<void> markOnTheWay(String requestId) async =>
      _setStatus(requestId, RequestStatus.onTheWay);

  @override
  Future<void> arriveWithCode(String requestId, String code) async {
    if (startCodes[requestId] != code) {
      throw StateError('permission-denied');
    }
    _setStatus(requestId, RequestStatus.onSite);
  }

  @override
  Future<void> markDone(String requestId, {required String artisanId}) async {
    _setStatus(requestId, RequestStatus.done, doneAt: _clock());
    final a = artisans?.artisans[artisanId];
    if (a != null) {
      artisans!.put(
        ArtisanProfile(
          uid: a.uid,
          trades: a.trades,
          status: a.status,
          online: a.online,
          location: a.location,
          locationRaw: a.locationRaw,
          ratingSum: a.ratingSum,
          ratingCount: a.ratingCount,
          jobsCount: a.jobsCount + 1,
          verifiedCin: a.verifiedCin,
        ),
      );
    }
  }

  List<ServiceRequest> _assigned(String artisanId) => [
    for (final r in requests.values)
      if (r.assignedArtisanId == artisanId) r,
  ];

  @override
  Stream<List<ServiceRequest>> watchAssignedTo(String artisanId) async* {
    yield _assigned(artisanId);
    await for (final _ in _changes.stream) {
      yield _assigned(artisanId);
    }
  }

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
    requests[requestId] = r.copyWith(status: RequestStatus.cancelled);
    _changes.add(null);
  }

  final positions = <String, TrackedPosition>{};

  @override
  Future<void> shareArtisanPosition(String requestId, GeoLocation at) async {
    positions[requestId] = TrackedPosition(location: at, updatedAt: _clock());
    _changes.add(null);
  }

  @override
  Stream<TrackedPosition?> watchArtisanPosition(String requestId) async* {
    yield positions[requestId];
    await for (final _ in _changes.stream) {
      yield positions[requestId];
    }
  }

  @override
  Future<void> relaunch(ServiceRequest request) async {
    final r = requests[request.id];
    if (r == null) return;
    requests[request.id] = r.copyWith(
      createdAt: _clock(),
      relaunchCount: r.relaunchCount + 1,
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

  /// Déplacements simulés (tests) : chaque valeur ajoutée est émise.
  final moves = StreamController<GeoLocation>.broadcast();

  @override
  Stream<GeoLocation> positionStream() async* {
    yield malabata;
    yield* moves.stream;
  }

  @override
  Future<GeoLocation> currentPosition() async {
    if (failure != null) throw LocationException(failure!);
    return malabata;
  }

  @override
  Future<String?> addressFor(GeoLocation location) async =>
      'Avenue Mohammed VI, Malabata, Tanger';

  @override
  Future<GeoLocation?> locate(String address, {String city = 'Tanger'}) async =>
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

  ArtisanProfile _copy(
    ArtisanProfile a, {
    String? bio,
    int? years,
    List<String>? portfolio,
    List<Trade>? trades,
  }) => ArtisanProfile(
    uid: a.uid,
    trades: trades ?? a.trades,
    status: a.status,
    online: a.online,
    location: a.location,
    locationRaw: a.locationRaw,
    ratingSum: a.ratingSum,
    ratingCount: a.ratingCount,
    jobsCount: a.jobsCount,
    verifiedCin: a.verifiedCin,
    bio: bio ?? a.bio,
    yearsExperience: years ?? a.yearsExperience,
    portfolio: portfolio ?? a.portfolio,
  );

  @override
  Future<void> updateAbout(
    String uid, {
    required String bio,
    required int years,
  }) async {
    final a = artisans[uid];
    if (a != null) put(_copy(a, bio: bio.trim(), years: years));
  }

  @override
  Future<void> setPortfolio(String uid, List<String> paths) async {
    final a = artisans[uid];
    if (a != null) put(_copy(a, portfolio: paths));
  }

  @override
  Future<void> updateTrades(String uid, List<Trade> trades) async {
    final a = artisans[uid];
    if (a != null) put(_copy(a, trades: trades));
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
        locationRaw: (at ?? a.location)?.toMap(),
        ratingSum: a.ratingSum,
        ratingCount: a.ratingCount,
        jobsCount: a.jobsCount,
        verifiedCin: a.verifiedCin,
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

  void put(Offer o) {
    offers[key(o.requestId, o.artisanId)] = o;
    _changes.add(null);
  }

  List<Offer> forRequest(String requestId) => [
    for (final o in offers.values)
      if (o.requestId == requestId) o,
  ];

  @override
  Stream<Offer?> watchMine(String requestId, String artisanId) async* {
    yield offers[key(requestId, artisanId)];
    await for (final _ in _changes.stream) {
      yield offers[key(requestId, artisanId)];
    }
  }

  @override
  Stream<List<Offer>> watchForRequest(String requestId) async* {
    yield forRequest(requestId);
    await for (final _ in _changes.stream) {
      yield forRequest(requestId);
    }
  }

  @override
  Future<void> submit(
    String requestId,
    OfferDraft draft, {
    required ArtisanProfile artisan,
    required String artisanName,
    required String artisanPhone,
    String? artisanPhoto,
  }) async {
    final existing = offers[key(requestId, artisan.uid)];
    put(
      Offer(
        requestId: requestId,
        artisanId: artisan.uid,
        artisanName: artisanName,
        price: draft.price,
        etaMinutes: draft.etaMinutes,
        message: draft.message.trim(),
        status: OfferStatus.pending,
        createdAt: DateTime.now(),
        artisanRatingSum: artisan.ratingSum,
        artisanPhone: artisanPhone,
        artisanPhoto: artisanPhoto,
        artisanRatingCount: artisan.ratingCount,
        artisanJobs: artisan.jobsCount,
        artisanVerified: artisan.verifiedCin,
        artisanLocation: artisan.location,
        counterPrice: existing?.counterPrice,
        counterCount: existing?.counterCount ?? 0,
        counterStatus: existing?.counterStatus == CounterStatus.pending
            ? CounterStatus.declined
            : existing?.counterStatus ?? CounterStatus.none,
      ),
    );
  }

  void _setStatus(String requestId, String artisanId, OfferStatus st) {
    final o = offers[key(requestId, artisanId)];
    if (o != null) put(o.withStatus(st));
  }

  @override
  Future<void> withdraw(String requestId, String artisanId) async =>
      _setStatus(requestId, artisanId, OfferStatus.withdrawn);

  @override
  Future<void> decline(String requestId, String artisanId) async =>
      _setStatus(requestId, artisanId, OfferStatus.declined);

  @override
  Future<void> reconsider(String requestId, String artisanId) async {
    final o = offers[key(requestId, artisanId)];
    if (o?.status != OfferStatus.declined) throw StateError('Pas refusée');
    _setStatus(requestId, artisanId, OfferStatus.pending);
  }

  @override
  Future<void> proposeCounter(Offer offer, int price) async {
    final o = offers[key(offer.requestId, offer.artisanId)];
    if (o == null ||
        !o.canCounter ||
        !OfferRules.isValidCounter(price, o.price)) {
      throw StateError('Proposition refusée');
    }
    put(
      o.withCounter(
        counterPrice: price,
        counterStatus: CounterStatus.pending,
        counterCount: o.counterCount + 1,
      ),
    );
  }

  @override
  Future<void> answerCounter(
    Offer offer, {
    required bool accept,
    required ArtisanProfile artisan,
    required String artisanName,
    required String artisanPhone,
    String? artisanPhoto,
  }) async {
    final o = offers[key(offer.requestId, offer.artisanId)];
    if (o == null || !o.hasPendingCounter) {
      throw StateError('Aucune proposition en attente');
    }
    put(
      o.withCounter(
        price: accept ? o.counterPrice : o.price,
        counterStatus: accept ? CounterStatus.accepted : CounterStatus.declined,
      ),
    );
  }
}

/// Avis en mémoire.
class InMemoryReviewRepository implements ReviewRepository {
  InMemoryReviewRepository({this.artisans});

  final InMemoryArtisanRepository? artisans;
  final reviews = <String, Review>{};
  final _changes = StreamController<void>.broadcast();

  List<Review> _received(String uid) => [
    for (final r in reviews.values)
      if (r.toUid == uid) r,
  ];

  @override
  Stream<List<Review>> watchReceived(String toUid) async* {
    yield _received(toUid);
    await for (final _ in _changes.stream) {
      yield _received(toUid);
    }
  }

  @override
  Stream<Review?> watchMine(String requestId, String fromUid) async* {
    yield reviews[Review.idFor(requestId, fromUid)];
    await for (final _ in _changes.stream) {
      yield reviews[Review.idFor(requestId, fromUid)];
    }
  }

  @override
  Future<void> submit(Review review, {required bool artisanRated}) async {
    if (reviews.containsKey(review.id)) throw StateError('already-reviewed');
    reviews[review.id] = review;
    final a = artisans?.artisans[review.toUid];
    if (artisanRated && a != null) {
      artisans!.put(
        ArtisanProfile(
          uid: a.uid,
          trades: a.trades,
          status: a.status,
          online: a.online,
          location: a.location,
          locationRaw: a.locationRaw,
          ratingSum: a.ratingSum + review.stars,
          ratingCount: a.ratingCount + 1,
          jobsCount: a.jobsCount,
          verifiedCin: a.verifiedCin,
          bio: a.bio,
          yearsExperience: a.yearsExperience,
          portfolio: a.portfolio,
        ),
      );
    }
    _changes.add(null);
  }
}

/// Administration en mémoire (s'appuie sur les autres faux dépôts).
class InMemoryAdminRepository implements AdminRepository {
  InMemoryAdminRepository({
    required this.users,
    required this.artisans,
    required this.requests,
    Set<String>? admins,
  }) : admins = admins ?? {};

  final InMemoryUserRepository users;
  final InMemoryArtisanRepository artisans;
  final InMemoryRequestRepository requests;
  final Set<String> admins;

  @override
  Stream<bool> watchIsAdmin(String uid) => Stream.value(admins.contains(uid));

  List<ArtisanProfile> _byStatus(ArtisanStatus s) => [
    for (final a in artisans.artisans.values)
      if (a.status == s) a,
  ];

  @override
  Stream<List<ArtisanProfile>> watchArtisans(ArtisanStatus status) async* {
    yield _byStatus(status);
    await for (final _ in artisans._changes.stream) {
      yield _byStatus(status);
    }
  }

  @override
  Stream<AppUser?> watchUser(String uid) => users.watchUser(uid);

  void _update(String id, {ArtisanStatus? status, bool? cin}) {
    final a = artisans.artisans[id];
    if (a == null) return;
    artisans.put(
      ArtisanProfile(
        uid: a.uid,
        trades: a.trades,
        status: status ?? a.status,
        online: a.online,
        location: a.location,
        locationRaw: a.locationRaw,
        ratingSum: a.ratingSum,
        ratingCount: a.ratingCount,
        jobsCount: a.jobsCount,
        verifiedCin: cin ?? a.verifiedCin,
      ),
    );
  }

  @override
  Future<void> setStatus(String artisanId, ArtisanStatus status) async =>
      _update(artisanId, status: status);

  @override
  Future<void> setCinVerified(String artisanId, bool verified) async =>
      _update(artisanId, cin: verified);

  List<ServiceRequest> _since(DateTime since) => [
    for (final r in requests.requests.values)
      if (!(r.createdAt ?? since).isBefore(since)) r,
  ]..sort((a, b) => b.createdAt!.compareTo(a.createdAt!));

  @override
  Stream<List<ServiceRequest>> watchRequestsSince(DateTime since) async* {
    yield _since(since);
    await for (final _ in requests._changes.stream) {
      yield _since(since);
    }
  }

  @override
  Future<AdminStats> stats(DateTime now) async {
    final p = statsPeriods(now);
    bool since(DateTime? d, DateTime from) => d != null && !d.isBefore(from);
    final allUsers = users._users.values;
    final reqs = requests.requests.values;
    final arts = artisans.artisans.values;
    return AdminStats(
      usersTotal: allUsers.length,
      usersToday: allUsers.where((u) => since(u.createdAt, p.today)).length,
      usersWeek: allUsers.where((u) => since(u.createdAt, p.week)).length,
      requestsToday: reqs.where((r) => since(r.createdAt, p.today)).length,
      requestsWeek: reqs.where((r) => since(r.createdAt, p.week)).length,
      matchedTotal: reqs
          .where((r) => matchedStatuses.contains(r.status.id))
          .length,
      doneTotal: reqs.where((r) => r.status == RequestStatus.done).length,
      artisansApproved: arts
          .where((a) => a.status == ArtisanStatus.approved)
          .length,
      artisansPending: arts
          .where((a) => a.status == ArtisanStatus.pending)
          .length,
      artisansOnline: arts
          .where((a) => a.status == ArtisanStatus.approved && a.online)
          .length,
      feedbackOpen: 0,
      reportsOpen: 0,
    );
  }
}

/// Fausse capture : renvoie des chemins fictifs (tests, démo web).
class FakeMediaCapture implements MediaCapture {
  int _n = 0;
  bool recording = false;

  @override
  Future<String?> pickPhoto({required bool camera}) async =>
      '/tmp/photo_${_n++}.jpg';

  @override
  Future<bool> startRecording() async => recording = true;

  @override
  Future<String?> stopRecording() async {
    recording = false;
    return '/tmp/vocal.m4a';
  }

  @override
  Future<void> cancelRecording() async => recording = false;
}

/// Faux stockage : garde la liste des fichiers « envoyés ».
class InMemoryMediaStorage implements MediaStorage {
  final uploaded = <String, String>{}; // chemin Storage → fichier local

  @override
  Future<String> upload(
    String requestId,
    String name,
    String localPath,
    String contentType,
  ) async {
    final path = 'requests/$requestId/$name';
    uploaded[path] = localPath;
    return path;
  }

  @override
  Future<String> uploadPortfolio(
    String artisanId,
    String name,
    String localPath,
  ) async {
    final path = 'artisans/$artisanId/$name';
    uploaded[path] = localPath;
    return path;
  }

  @override
  Future<String> uploadAvatar(String uid, String name, String localPath) async {
    final path = 'users/$uid/$name';
    uploaded[path] = localPath;
    return path;
  }

  @override
  Future<String> uploadFeedback(
    String uid,
    String name,
    String localPath,
  ) async {
    final path = 'feedback/$uid/$name';
    uploaded[path] = localPath;
    return path;
  }

  @override
  Future<String> uploadChat(
    String requestId,
    String artisanId,
    String name,
    String localPath,
    String contentType,
  ) async {
    final path = 'chats/$requestId/$artisanId/$name';
    uploaded[path] = localPath;
    return path;
  }

  @override
  Future<String> downloadUrl(String path) async => '';
}
