import '../../requests/domain/geo_distance.dart';
import '../../requests/domain/geohash.dart';
import '../../requests/domain/service_request.dart';
import '../../trades/domain/trade.dart';

/// Artisan disponible affiché sur la carte du client (fiche publique :
/// prénom, métiers, note ; position arrondie à environ 500 m).
class NearbyArtisan {
  const NearbyArtisan({
    required this.uid,
    required this.firstName,
    required this.trades,
    required this.location,
    this.ratingSum = 0,
    this.ratingCount = 0,
    this.jobsCount = 0,
    this.verified = false,
  });

  final String uid;
  final String firstName;
  final List<Trade> trades;
  final GeoLocation location;
  final int ratingSum;
  final int ratingCount;
  final int jobsCount;
  final bool verified;

  double get rating => ratingCount == 0 ? 0 : ratingSum / ratingCount;

  static NearbyArtisan? fromData(String uid, Map<String, dynamic> d) {
    final loc = GeoLocation.fromMap(d['location']);
    if (loc == null) return null;
    return NearbyArtisan(
      uid: uid,
      firstName: d['firstName'] as String? ?? '',
      trades: [
        for (final t in (d['trades'] as List? ?? const []))
          ?Trade.fromId(t as String?),
      ],
      location: loc,
      ratingSum: (d['ratingSum'] as num? ?? 0).toInt(),
      ratingCount: (d['ratingCount'] as num? ?? 0).toInt(),
      jobsCount: (d['jobsCount'] as num? ?? 0).toInt(),
      verified: d['verified'] == true,
    );
  }
}

/// Recherche « autour de moi ».
abstract final class NearbySearch {
  /// Rayon affiché autour du client.
  static const radiusKm = 10.0;

  /// Zones (geohash à 4 caractères, ≈ 20 × 40 km) qui couvrent le rayon :
  /// la zone du client et ses voisines.
  static List<String> cellsAround(GeoLocation c) => {
    for (final dLat in const [-0.15, 0.0, 0.15])
      for (final dLng in const [-0.2, 0.0, 0.2])
        Geohash.encode(c.lat + dLat, c.lng + dLng, precision: 4),
  }.toList();

  /// Artisans à moins de [radiusKm], du plus proche au plus loin, avec un
  /// filtre facultatif sur le métier.
  static List<(NearbyArtisan, double)> around(
    GeoLocation center,
    Iterable<NearbyArtisan> all, {
    Trade? trade,
  }) {
    final out = <(NearbyArtisan, double)>[
      for (final a in all)
        if (trade == null || a.trades.contains(trade))
          (a, distanceKm(center, a.location)),
    ]..removeWhere((e) => e.$2 > radiusKm);
    out.sort((x, y) => x.$2.compareTo(y.$2));
    return out;
  }
}
