import 'package:geocoding/geocoding.dart' as geo;
import 'package:geolocator/geolocator.dart';

import '../../profile/domain/moroccan_city.dart';
import '../domain/service_request.dart';

enum LocationFailure { serviceDisabled, permissionDenied, unavailable }

class LocationException implements Exception {
  const LocationException(this.failure);
  final LocationFailure failure;
}

/// Position GPS et conversion position ↔ adresse.
abstract class LocationService {
  Future<GeoLocation> currentPosition();

  /// Adresse lisible pour une position (null si introuvable).
  Future<String?> addressFor(GeoLocation location);

  /// Position d'une adresse tapée à la main (null si introuvable).
  /// Position d'une adresse tapée à la main, cherchée dans la ville du
  /// client si l'adresse ne la précise pas.
  Future<GeoLocation?> locate(String address, {String city = 'Tanger'});

  /// Positions successives pendant un déplacement (tous les ~30 m).
  Stream<GeoLocation> positionStream();
}

class DeviceLocationService implements LocationService {
  final _geocoding = geo.Geocoding();

  @override
  Future<GeoLocation> currentPosition() async {
    if (!await Geolocator.isLocationServiceEnabled()) {
      throw const LocationException(LocationFailure.serviceDisabled);
    }
    var permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
    }
    if (permission == LocationPermission.denied ||
        permission == LocationPermission.deniedForever) {
      throw const LocationException(LocationFailure.permissionDenied);
    }
    try {
      final p = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high,
          timeLimit: Duration(seconds: 20),
        ),
      );
      return GeoLocation(lat: p.latitude, lng: p.longitude);
    } catch (_) {
      throw const LocationException(LocationFailure.unavailable);
    }
  }

  @override
  Stream<GeoLocation> positionStream() => Geolocator.getPositionStream(
    locationSettings: const LocationSettings(
      accuracy: LocationAccuracy.high,
      distanceFilter: 30,
    ),
  ).map((p) => GeoLocation(lat: p.latitude, lng: p.longitude));

  @override
  Future<String?> addressFor(GeoLocation location) async {
    try {
      final places = await _geocoding.placemarkFromCoordinates(
        location.lat,
        location.lng,
      );
      if (places.isEmpty) return null;
      final p = places.first;
      final street = [
        p.subThoroughfare,
        p.thoroughfare,
      ].whereType<String>().where((e) => e.isNotEmpty).join(' ');
      final parts = <String>{
        if (street.isNotEmpty) street,
        if (p.subLocality case final String s when s.isNotEmpty) s,
        if (p.locality case final String s when s.isNotEmpty) s,
      };
      return parts.isEmpty ? null : parts.join(', ');
    } catch (_) {
      return null;
    }
  }

  @override
  Future<GeoLocation?> locate(String address, {String city = 'Tanger'}) async {
    try {
      final query = addressQuery(address, city);
      final results = await _geocoding.locationFromAddress(query);
      if (results.isEmpty) return null;
      return GeoLocation(
        lat: results.first.latitude,
        lng: results.first.longitude,
      );
    } catch (_) {
      return null;
    }
  }
}

/// Texte envoyé au service de cartes : on ajoute toujours la ville du client
/// (sauf si l'adresse la contient déjà) — « Route de Rabat » à Tanger ne doit
/// pas être cherchée à Rabat.
String addressQuery(String address, String city) {
  String plain(String s) => s
      .toLowerCase()
      .replaceAll(RegExp('[éèêë]'), 'e')
      .replaceAll(RegExp('[âàä]'), 'a')
      .replaceAll(RegExp('[ïî]'), 'i')
      .replaceAll(RegExp('[ôö]'), 'o');
  final text = plain(address);
  final c = MoroccanCity.fromId(city);
  final names = [plain(city), ?c?.ar, if (city == 'Tanger') 'tangier'];
  return names.any(text.contains)
      ? '$address, Maroc'
      : '$address, $city, Maroc';
}
