import 'package:cloud_firestore/cloud_firestore.dart';

import '../../artisan/data/artisan_repository.dart';
import '../../artisan/domain/artisan_profile.dart';
import '../../profile/domain/app_user.dart';
import '../../requests/data/request_repository.dart';
import '../../requests/domain/service_request.dart';
import '../domain/admin_stats.dart';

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

  /// Chiffres clés (inscrits, demandes, artisans, retours) à l'instant [now].
  Future<AdminStats> stats(DateTime now);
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

  @override
  Future<AdminStats> stats(DateTime now) async {
    final p = statsPeriods(now);
    Future<int> count(Query<Map<String, dynamic>> q) async =>
        (await q.count().get()).count ?? 0;
    final users = _db.collection('users');
    final requests = _db.collection('requests');
    final artisans = _db.collection('artisans');
    final n = await Future.wait([
      count(users),
      count(users.where('createdAt', isGreaterThanOrEqualTo: p.today)),
      count(users.where('createdAt', isGreaterThanOrEqualTo: p.week)),
      count(requests.where('createdAt', isGreaterThanOrEqualTo: p.today)),
      count(requests.where('createdAt', isGreaterThanOrEqualTo: p.week)),
      count(requests.where('status', whereIn: matchedStatuses)),
      count(requests.where('status', isEqualTo: 'done')),
      count(artisans.where('status', isEqualTo: 'approved')),
      count(artisans.where('status', isEqualTo: 'pending')),
      count(
        artisans
            .where('status', isEqualTo: 'approved')
            .where('online', isEqualTo: true),
      ),
      count(_db.collection('feedback').where('status', isEqualTo: 'open')),
      count(_db.collection('reports').where('status', isEqualTo: 'open')),
    ]);
    return AdminStats(
      usersTotal: n[0],
      usersToday: n[1],
      usersWeek: n[2],
      requestsToday: n[3],
      requestsWeek: n[4],
      matchedTotal: n[5],
      doneTotal: n[6],
      artisansApproved: n[7],
      artisansPending: n[8],
      artisansOnline: n[9],
      feedbackOpen: n[10],
      reportsOpen: n[11],
    );
  }
}
