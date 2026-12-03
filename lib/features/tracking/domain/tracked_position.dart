import '../../requests/domain/service_request.dart';

/// Position de l'artisan pendant le trajet (« En route »), partagée avec le
/// client seulement.
class TrackedPosition {
  const TrackedPosition({required this.location, this.updatedAt});

  final GeoLocation location;
  final DateTime? updatedAt;

  /// Délai minimal entre deux envois (économise la batterie et la base).
  static const minInterval = Duration(seconds: 15);
}
