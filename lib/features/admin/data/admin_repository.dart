import 'package:cloud_firestore/cloud_firestore.dart';

import '../../artisan/data/artisan_repository.dart';
import '../../artisan/domain/artisan_profile.dart';
import '../../profile/domain/app_user.dart';
import '../../requests/data/request_repository.dart';
import '../../requests/domain/service_request.dart';

/// Outils de l'administrateur (validation des artisans, suivi des demandes).
abstract class AdminRepository {
  /// Vrai si ce compte figure dans la liste `admins` (créée à la main).
  Stream<bool> watchIsAdmin(String uid);

  Stream<List<ArtisanProfile>> watchArtisans(ArtisanStatus status);

  /// Profil (nom, téléphone, quartier) d'un utilisateur.
  Stream<AppUser?> watchUser(String uid);

  Future<void> setStatus(String artisanId, ArtisanStatus status);

  Future<void> setCinVerified(String artisanId, bool verified);

  /// Demandes créées depuis [since], les plus récentes d'abord.
  Stream<List<ServiceRequest>> watchRequestsSince(DateTime since);
}

class FirestoreAdminRepository implements AdminRepository {
  FirestoreAdminRepository(this._db, this._artisans, this._requests);

  final FirebaseFirestore _db;
  final FirestoreArtisanRepository _artisans;
  final FirestoreRequestRepository _requests;

  @override
  Stream<bool> watchIsAdmin(String uid) => _db
      .collection('admins')
      .doc(uid)
      .snapshots()
      .map((s) => s.exists)
      .handleError((_) => false);

  @override
  Stream<List<ArtisanProfile>> watchArtisans(ArtisanStatus status) => _db
      .collection('artisans')
      .where('status', isEqualTo: status.name)
      .snapshots()
      .map(
        (snap) => [
          for (final d in snap.docs) _artisans.fromData(d.id, d.data()),
        ],
      );

  @override
  Stream<AppUser?> watchUser(String uid) =>
      _db.collection('users').doc(uid).snapshots().map((s) {
        final d = s.data();
        if (d == null) return null;
        final created = d['createdAt'];
        return AppUser.fromMap(
          uid,
          d,
          createdAt: created is Timestamp ? created.toDate() : null,
        );
      });

  @override
  Future<void> setStatus(String artisanId, ArtisanStatus status) =>
      _db.collection('artisans').doc(artisanId).update({'status': status.name});

  @override
  Future<void> setCinVerified(String artisanId, bool verified) => _db
      .collection('artisans')
      .doc(artisanId)
      .update({'verified.cin': verified});

  @override
  Stream<List<ServiceRequest>> watchRequestsSince(DateTime since) => _db
      .collection('requests')
      .where('createdAt', isGreaterThanOrEqualTo: Timestamp.fromDate(since))
      .orderBy('createdAt', descending: true)
      .snapshots()
      .map(
        (snap) => [
          for (final d in snap.docs) ?_requests.fromData(d.id, d.data()),
        ],
      );
}
