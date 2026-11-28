import 'package:cloud_firestore/cloud_firestore.dart';

import '../../trades/domain/trade.dart';
import '../domain/app_user.dart';

/// Lecture / écriture des profils dans Firestore.
abstract class UserRepository {
  /// Profil de l'utilisateur, ou null s'il n'a pas encore terminé l'inscription.
  Stream<AppUser?> watchUser(String uid);

  /// Crée `users/{uid}` et, pour un artisan, `artisans/{uid}` (en attente de
  /// validation par l'admin).
  Future<void> createProfile(AppUser user, {List<Trade> trades = const []});

  Future<void> updateProfile(AppUser user);
}

class FirestoreUserRepository implements UserRepository {
  FirestoreUserRepository(this._db);

  final FirebaseFirestore _db;

  DocumentReference<Map<String, dynamic>> _user(String uid) =>
      _db.collection('users').doc(uid);

  @override
  Stream<AppUser?> watchUser(String uid) => _user(uid).snapshots().map((snap) {
    final data = snap.data();
    if (data == null) return null;
    final created = data['createdAt'];
    return AppUser.fromMap(
      uid,
      data,
      createdAt: created is Timestamp ? created.toDate() : null,
    );
  });

  @override
  Future<void> createProfile(AppUser user, {List<Trade> trades = const []}) {
    final batch = _db.batch();
    batch.set(_user(user.uid), {
      ...user.toMap(),
      'createdAt': FieldValue.serverTimestamp(),
    });
    if (user.role == UserRole.artisan) {
      batch.set(_db.collection('artisans').doc(user.uid), {
        'trades': [for (final t in trades) t.id],
        'bio': '',
        'yearsExperience': 0,
        // Seul l'admin pourra changer ces deux champs (règles de sécurité).
        'verified': {'cin': false, 'phone': true},
        'status': 'pending',
        'online': false,
        'rating': 0,
        'ratingCount': 0,
        'jobsCount': 0,
        'portfolio': <String>[],
      });
    }
    return batch.commit();
  }

  @override
  Future<void> updateProfile(AppUser user) =>
      _user(user.uid).update({'name': user.name, 'district': user.district});
}
