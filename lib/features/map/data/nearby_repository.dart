import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';

import '../../requests/domain/service_request.dart';
import '../domain/nearby_artisan.dart';

/// Artisans disponibles autour d'une position (collection publicArtisans,
/// tenue à jour par une Cloud Function).
abstract class NearbyArtisanRepository {
  Stream<List<NearbyArtisan>> watchAround(GeoLocation center);
}

class FirestoreNearbyArtisanRepository implements NearbyArtisanRepository {
  FirestoreNearbyArtisanRepository(this._db);

  final FirebaseFirestore _db;

  @override
  Stream<List<NearbyArtisan>> watchAround(GeoLocation center) => _db
      .collection('publicArtisans')
      .where('cell', whereIn: NearbySearch.cellsAround(center))
      .snapshots()
      .map(
        (snap) => [
          for (final d in snap.docs) ?NearbyArtisan.fromData(d.id, d.data()),
        ],
      );
}

/// Version en mémoire (tests, démo).
class InMemoryNearbyArtisanRepository implements NearbyArtisanRepository {
  InMemoryNearbyArtisanRepository([List<NearbyArtisan>? artisans])
    : artisans = artisans ?? [];

  final List<NearbyArtisan> artisans;

  @override
  Stream<List<NearbyArtisan>> watchAround(GeoLocation center) =>
      Stream.value(List.of(artisans));
}
