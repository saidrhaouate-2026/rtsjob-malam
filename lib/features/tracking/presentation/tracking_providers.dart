import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:material_ui/material_ui.dart';

import '../../requests/domain/service_request.dart';
import '../../requests/presentation/request_providers.dart';
import '../domain/tracked_position.dart';

/// Position de l'artisan en route (côté client), en temps réel.
final artisanPositionProvider = StreamProvider.family<TrackedPosition?, String>(
  (ref, requestId) =>
      ref.watch(requestRepositoryProvider).watchArtisanPosition(requestId),
);

/// Carte du suivi : le client (maison) et l'artisan (camionnette).
/// Remplacée dans les tests et la démo web.
typedef TrackingMapBuilder = Widget Function(
  GeoLocation? client,
  GeoLocation artisan,
);

final trackingMapBuilderProvider = Provider<TrackingMapBuilder>(
  (ref) =>
      (client, artisan) => GoogleMap(
        initialCameraPosition: CameraPosition(
          target: LatLng(artisan.lat, artisan.lng),
          zoom: 14,
        ),
        mapToolbarEnabled: false,
        zoomControlsEnabled: false,
        markers: {
          Marker(
            markerId: const MarkerId('artisan'),
            position: LatLng(artisan.lat, artisan.lng),
            icon: BitmapDescriptor.defaultMarkerWithHue(
              BitmapDescriptor.hueOrange,
            ),
          ),
          if (client != null)
            Marker(
              markerId: const MarkerId('client'),
              position: LatLng(client.lat, client.lng),
              icon: BitmapDescriptor.defaultMarkerWithHue(
                BitmapDescriptor.hueAzure,
              ),
            ),
        },
      ),
);

/// Carte simplifiée (tests, démo web).
Widget placeholderTrackingMap(GeoLocation? client, GeoLocation artisan) =>
    Container(
      key: const Key('tracking-map-placeholder'),
      color: const Color(0x142563EB),
      alignment: Alignment.center,
      child: const Icon(Icons.local_shipping_outlined, size: 40),
    );
