import 'package:cloud_firestore/cloud_firestore.dart';

import '../../requests/domain/service_request.dart';
import '../../trades/domain/trade.dart';
import '../domain/artisan_profile.dart';

abstract class ArtisanRepository {
  Stream<ArtisanProfile?> watch(String uid);

  /// Disponible (avec la position actuelle) ou hors ligne.
  Future<void> setOnline(String uid, {required bool online, GeoLocation? at});
}

class FirestoreArtisanRepository implements ArtisanRepository {
  FirestoreArtisanRepository(this._db);

  final FirebaseFirestore _db;

  DocumentReference<Map<String, dynamic>> _doc(String uid) =>
      _db.collection('artisans').doc(uid);

  @override
  Stream<ArtisanProfile?> watch(String uid) => _doc(uid).snapshots().map((s) {
    final d = s.data();
    if (d == null) return null;
    return ArtisanProfile(
      uid: uid,
      trades: [
        for (final id in (d['trades'] as List? ?? const []))
          ?Trade.fromId(id as String?),
      ],
      status: ArtisanStatus.fromId(d['status']),
      online: d['online'] == true,
      location: GeoLocation.fromMap(d['location']),
      rating: (d['rating'] as num? ?? 0).toDouble(),
      ratingRaw: d['rating'] as num? ?? 0,
      locationRaw: (d['location'] as Map?)?.cast<String, Object?>(),
      verifiedCin: (d['verified'] as Map?)?['cin'] == true,
      ratingCount: (d['ratingCount'] as num? ?? 0).toInt(),
      jobsCount: (d['jobsCount'] as num? ?? 0).toInt(),
    );
  });

  @override
  Future<void> setOnline(String uid, {required bool online, GeoLocation? at}) =>
      _doc(uid).update({'online': online, 'location': ?at?.toMap()});
}
