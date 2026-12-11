import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:material_ui/material_ui.dart';

import '../../requests/domain/service_request.dart';
import '../data/nearby_repository.dart';
import '../domain/nearby_artisan.dart';

final nearbyArtisanRepositoryProvider = Provider<NearbyArtisanRepository>(
  (ref) => FirestoreNearbyArtisanRepository(FirebaseFirestore.instance),
);

final nearbyArtisansProvider =
    StreamProvider.family<List<NearbyArtisan>, GeoLocation>(
      (ref, center) =>
          ref.watch(nearbyArtisanRepositoryProvider).watchAround(center),
    );

/// Statut en direct d'un artisan (vert = disponible, rouge = hors ligne).
final artisanOnlineProvider = StreamProvider.family<bool, String>(
  (ref, uid) => ref.watch(nearbyArtisanRepositoryProvider).watchOnline(uid),
);

/// Dessine la carte. Remplacée dans les tests et la démo web (la vraie carte
/// Google a besoin du téléphone et d'une clé).
typedef ArtisanMapBuilder = Widget Function(
  GeoLocation center,
  List<NearbyArtisan> artisans,
  ValueChanged<NearbyArtisan> onSelect,
);

final artisanMapBuilderProvider = Provider<ArtisanMapBuilder>(
  (ref) =>
      (center, artisans, onSelect) => GoogleMap(
        initialCameraPosition: CameraPosition(
          target: LatLng(center.lat, center.lng),
          zoom: 13,
        ),
        myLocationEnabled: true,
        myLocationButtonEnabled: true,
        mapToolbarEnabled: false,
        markers: {
          for (final a in artisans)
            Marker(
              markerId: MarkerId(a.uid),
              position: LatLng(a.location.lat, a.location.lng),
              icon: BitmapDescriptor.defaultMarkerWithHue(
                BitmapDescriptor.hueGreen,
              ),
              infoWindow: InfoWindow(title: a.firstName),
              onTap: () => onSelect(a),
            ),
        },
      ),
);
