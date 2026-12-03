import '../../trades/domain/trade.dart';
import 'geohash.dart';

/// Position d'une demande (CLAUDE.md §4 : `location: { geohash, lat, lng }`).
class GeoLocation {
  const GeoLocation({required this.lat, required this.lng});

  final double lat;
  final double lng;

  String get geohash => Geohash.encode(lat, lng);

  Map<String, Object> toMap() => {'geohash': geohash, 'lat': lat, 'lng': lng};

  static GeoLocation? fromMap(Object? value) {
    if (value is! Map) return null;
    final lat = value['lat'], lng = value['lng'];
    if (lat is! num || lng is! num) return null;
    return GeoLocation(lat: lat.toDouble(), lng: lng.toDouble());
  }
}

/// Quand l'intervention doit avoir lieu.
sealed class RequestWhen {
  const RequestWhen();

  /// Valeur Firestore : "now", "today" ou { scheduledAt }.
  Object toFirestore();

  static RequestWhen fromFirestore(Object? value, {DateTime? scheduledAt}) {
    if (value == 'today') return const WhenToday();
    if (scheduledAt != null) return WhenScheduled(scheduledAt);
    return const WhenNow();
  }
}

class WhenNow extends RequestWhen {
  const WhenNow();
  @override
  Object toFirestore() => 'now';
}

class WhenToday extends RequestWhen {
  const WhenToday();
  @override
  Object toFirestore() => 'today';
}

class WhenScheduled extends RequestWhen {
  const WhenScheduled(this.scheduledAt);
  final DateTime scheduledAt;

  /// La date est convertie en Timestamp par la couche Firestore.
  @override
  Object toFirestore() => {'scheduledAt': scheduledAt};
}

enum RequestStatus {
  open,
  assigned,
  onTheWay('on_the_way'),
  onSite('on_site'),
  done,
  cancelled;

  const RequestStatus([this._id]);
  final String? _id;

  String get id => _id ?? name;

  static RequestStatus fromId(Object? value) => RequestStatus.values.firstWhere(
    (s) => s.id == value,
    orElse: () => RequestStatus.open,
  );
}

/// Une demande d'intervention (`requests/{requestId}`).
class ServiceRequest {
  const ServiceRequest({
    required this.id,
    required this.clientId,
    required this.trade,
    required this.description,
    required this.address,
    required this.location,
    required this.when,
    required this.clientPrice,
    required this.status,
    required this.expiresAt,
    this.createdAt,
    this.assignedArtisanId,
    this.acceptedOfferId,
    this.agreedPrice,
    this.doneAt,
    this.photos = const [],
    this.voicePath,
    this.relaunchCount = 0,
  });

  /// Durée pendant laquelle les artisans peuvent faire une offre.
  static const openDuration = Duration(minutes: 30);

  /// Nombre de relances possibles quand le délai est passé.
  static const maxRelaunches = 3;

  final String id;
  final String clientId;
  final Trade trade;
  final String description;
  final String address;
  final GeoLocation? location;
  final RequestWhen when;

  /// Prix proposé par le client, en dirhams (null = laisser les artisans proposer).
  final int? clientPrice;
  final RequestStatus status;
  final DateTime expiresAt;
  final DateTime? createdAt;

  /// Artisan choisi par le client (null tant qu'aucune offre n'est acceptée).
  final String? assignedArtisanId;
  final String? acceptedOfferId;

  /// Prix de l'offre acceptée (main-d'œuvre, en DH).
  final int? agreedPrice;

  /// Heure de fin de l'intervention (heure du serveur).
  final DateTime? doneAt;

  /// Photos (chemins dans Firebase Storage, au plus 3).
  final List<String> photos;

  /// Message vocal (chemin dans Firebase Storage, champ Firestore voiceUrl).
  final String? voicePath;

  /// Nombre de fois où le client a relancé sa demande.
  final int relaunchCount;

  /// Délai passé sans choix d'offre : le client peut relancer ?
  bool canRelaunch(DateTime now) =>
      status == RequestStatus.open &&
      isExpired(now) &&
      relaunchCount < maxRelaunches;

  bool isExpired(DateTime now) => !now.isBefore(expiresAt);

  ServiceRequest copyWith({
    RequestStatus? status,
    String? assignedArtisanId,
    String? acceptedOfferId,
    int? agreedPrice,
    DateTime? doneAt,
    List<String>? photos,
    String? voicePath,
    DateTime? createdAt,
    int? relaunchCount,
  }) => ServiceRequest(
    id: id,
    clientId: clientId,
    trade: trade,
    description: description,
    address: address,
    location: location,
    when: when,
    clientPrice: clientPrice,
    status: status ?? this.status,
    expiresAt: createdAt == null
        ? expiresAt
        : createdAt.add(ServiceRequest.openDuration),
    createdAt: createdAt ?? this.createdAt,
    assignedArtisanId: assignedArtisanId ?? this.assignedArtisanId,
    acceptedOfferId: acceptedOfferId ?? this.acceptedOfferId,
    agreedPrice: agreedPrice ?? this.agreedPrice,
    doneAt: doneAt ?? this.doneAt,
    photos: photos ?? this.photos,
    voicePath: voicePath ?? this.voicePath,
    relaunchCount: relaunchCount ?? this.relaunchCount,
  );

  /// Encore ouverte aux offres ?
  bool acceptsOffers(DateTime now) =>
      status == RequestStatus.open && !isExpired(now);
}

/// Ce que le client remplit dans le formulaire.
class RequestDraft {
  const RequestDraft({
    required this.trade,
    required this.description,
    required this.address,
    required this.location,
    required this.when,
    this.clientPrice,
  });

  final Trade trade;
  final String description;
  final String address;
  final GeoLocation location;
  final RequestWhen when;
  final int? clientPrice;

  /// Champs Firestore de la nouvelle demande. `createdAt` est ajouté par le
  /// serveur ; la fin des offres = createdAt + 30 min (jamais l'heure du
  /// téléphone, qui peut être fausse). Les dates restent des DateTime.
  Map<String, Object?> toFirestore({required String clientId}) => {
    'clientId': clientId,
    'trade': trade.id,
    'description': description.trim(),
    'photos': <String>[],
    'voiceUrl': null,
    'address': address.trim(),
    'location': location.toMap(),
    'when': when.toFirestore(),
    'clientPrice': clientPrice,
    'status': RequestStatus.open.id,
    'assignedArtisanId': null,
    'acceptedOfferId': null,
    'startCode': null,
  };
}

/// Règles de saisie de la demande (formulaire, tests et règles Firestore).
abstract final class RequestValidation {
  static const descriptionMin = 10;
  static const descriptionMax = 500;
  static const addressMin = 5;
  static const addressMax = 200;
  static const priceMin = 10;
  static const priceMax = 100000;

  static bool isValidDescription(String v) {
    final t = v.trim();
    return t.length >= descriptionMin && t.length <= descriptionMax;
  }

  static bool isValidAddress(String v) {
    final t = v.trim();
    return t.length >= addressMin && t.length <= addressMax;
  }

  /// Champ vide = pas de prix (autorisé). Sinon nombre entier entre 10 et 100 000 DH.
  static bool isValidPriceInput(String v) {
    final t = v.trim();
    if (t.isEmpty) return true;
    final n = int.tryParse(t);
    return n != null && n >= priceMin && n <= priceMax;
  }

  static int? parsePrice(String v) {
    final t = v.trim();
    return t.isEmpty ? null : int.tryParse(t);
  }

  /// Une intervention planifiée doit être dans le futur (au moins 30 min)
  /// et dans les 30 prochains jours.
  static bool isValidSchedule(DateTime at, DateTime now) =>
      !at.isBefore(now.add(const Duration(minutes: 30))) &&
      at.isBefore(now.add(const Duration(days: 30)));
}
