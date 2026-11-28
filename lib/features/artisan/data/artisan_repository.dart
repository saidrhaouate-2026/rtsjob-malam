import 'package:cloud_firestore/cloud_firestore.dart';

import '../../requests/domain/service_request.dart';
import '../../trades/domain/trade.dart';
import '../domain/artisan_profile.dart';

abstract class ArtisanRepository {
  Stream<ArtisanProfile?> watch(String uid);

  /// Disponible (avec la position actuelle) ou hors ligne.
  Future<void> setOnline(String uid, {required bool online, GeoLocation? at});

  /// Présentation et années d'expérience.
  Future<void> updateAbout(
    String uid, {
    required String bio,
    required int years,
  });

  /// Photos de réalisations (chemins Storage).
  Future<void> setPortfolio(String uid, List<String> paths);

  /// Métiers exercés (au moins un).
  Future<void> updateTrades(String uid, List<Trade> trades);
}

class FirestoreArtisanRepository implements ArtisanRepository {
  FirestoreArtisanRepository(this._db);

  final FirebaseFirestore _db;

  DocumentReference<Map<String, dynamic>> _doc(String uid) =>
      _db.collection('artisans').doc(uid);

  @override
  Stream<ArtisanProfile?> watch(String uid) =>
      _doc(uid)
          .snapshots()
          .map((s) => s.data() == null ? null : fromData(uid, s.data()!));

  /// Lit une fiche artisan telle qu'enregistrée dans Firestore.
  ArtisanProfile fromData(String uid, Map<String, dynamic> d) {
    return ArtisanProfile(
      uid: uid,
      trades: [
        for (final id in (d['trades'] as List? ?? const []))
          ?Trade.fromId(id as String?),
      ],
      status: ArtisanStatus.fromId(d['status']),
      online: d['online'] == true,
      location: GeoLocation.fromMap(d['location']),
      ratingSum: (d['ratingSum'] as num? ?? 0).toInt(),
      locationRaw: (d['location'] as Map?)?.cast<String, Object?>(),
      verifiedCin: (d['verified'] as Map?)?['cin'] == true,
      bio: d['bio'] as String? ?? '',
      yearsExperience: (d['yearsExperience'] as num? ?? 0).toInt(),
      portfolio: [
        for (final p in (d['portfolio'] as List? ?? const []))
          if (p is String) p,
      ],
      ratingCount: (d['ratingCount'] as num? ?? 0).toInt(),
      jobsCount: (d['jobsCount'] as num? ?? 0).toInt(),
    );
  }

  @override
  Future<void> updateAbout(
    String uid, {
    required String bio,
    required int years,
  }) => _doc(uid).update({'bio': bio.trim(), 'yearsExperience': years});

  @override
  Future<void> setPortfolio(String uid, List<String> paths) =>
      _doc(uid).update({'portfolio': paths});

  @override
  Future<void> updateTrades(String uid, List<Trade> trades) =>
      _doc(uid).update({
        'trades': [for (final t in trades) t.id],
      });

  @override
  Future<void> setOnline(String uid, {required bool online, GeoLocation? at}) =>
      _doc(uid).update({'online': online, 'location': ?at?.toMap()});
}
