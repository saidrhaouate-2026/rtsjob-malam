import '../../requests/domain/geo_distance.dart';
import '../../requests/domain/service_request.dart';
import '../../trades/domain/trade.dart';

enum ArtisanStatus {
  pending,
  approved,
  suspended;

  static ArtisanStatus fromId(Object? v) => ArtisanStatus.values.firstWhere(
    (s) => s.name == v,
    orElse: () => ArtisanStatus.pending,
  );
}

/// Fiche artisan (`artisans/{uid}`).
class ArtisanProfile {
  const ArtisanProfile({
    required this.uid,
    required this.trades,
    required this.status,
    required this.online,
    this.location,
    this.ratingSum = 0,
    this.ratingCount = 0,
    this.jobsCount = 0,
    this.verifiedCin = false,
    this.bio = '',
    this.yearsExperience = 0,
    this.portfolio = const [],
    Map<String, Object?>? locationRaw,
  }) : locationRaw = locationRaw ?? const {};

  final String uid;
  final List<Trade> trades;
  final ArtisanStatus status;
  final bool online;
  final GeoLocation? location;

  /// Somme des étoiles reçues ; la moyenne = ratingSum / ratingCount.
  final int ratingSum;
  final int ratingCount;

  double get rating => ratingCount == 0 ? 0 : ratingSum / ratingCount;
  final int jobsCount;

  /// CIN vérifiée par l'admin (badge « Vérifié »).
  final bool verifiedCin;

  /// Présentation libre et années d'expérience (modifiables par l'artisan).
  final String bio;
  final int yearsExperience;

  /// Photos de réalisations (chemins dans Firebase Storage, 6 max).
  final List<String> portfolio;

  /// Position telle qu'enregistrée, recopiée à l'identique dans les offres.
  final Map<String, Object?> locationRaw;

  bool get isApproved => status == ArtisanStatus.approved;
}

/// Qui voit quelle demande (CLAUDE.md §6) : rayon de 5 km, élargi à 10 km
/// si la demande attend depuis 5 minutes sans réponse.
abstract final class Matching {
  static const radiusKm = 5.0;
  static const extendedRadiusKm = 10.0;
  static const extendAfter = Duration(minutes: 5);

  static bool isVisible({
    required ServiceRequest request,
    required GeoLocation artisanLocation,
    required List<Trade> trades,
    required DateTime now,
  }) {
    if (!request.acceptsOffers(now)) return false;
    if (!trades.contains(request.trade)) return false;
    final where = request.location;
    if (where == null) return false;
    final km = distanceKm(artisanLocation, where);
    if (km <= radiusKm) return true;
    final age = now.difference(request.createdAt ?? now);
    return km <= extendedRadiusKm && age >= extendAfter;
  }
}
