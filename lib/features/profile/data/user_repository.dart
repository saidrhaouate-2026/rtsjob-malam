import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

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

  /// Photo de profil (chemin Storage) ; null pour la supprimer.
  Future<void> setPhoto(String uid, String? path);

  /// Accepte la version actuelle des conditions (anciens comptes).
  Future<void> acceptTerms(String uid);

  /// Demande la suppression définitive du compte (traitée par le serveur).
  Future<void> requestDeletion(String uid);

  /// Jeton de notification de l'appareil (null à la déconnexion) et langue.
  Future<void> saveDevice(String uid, {String? token, required String locale});

  /// Après un refus d'écriture : petit test pour savoir pourquoi
  /// (règles publiées ? profil déjà existant ? téléphone reconnu ?).
  Future<String> diagnoseWriteFailure(String uid, {required String phoneSent});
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
      // Conditions acceptées à l'inscription (case cochée).
      'termsVersion': Terms.version,
      'termsAcceptedAt': FieldValue.serverTimestamp(),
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
  Future<void> saveDevice(
    String uid, {
    String? token,
    required String locale,
  }) => _user(uid).update({'fcmToken': token, 'locale': locale});

  @override
  Future<void> updateProfile(AppUser user) => _user(user.uid).update({
    'name': user.name,
    'firstName': user.firstName,
    'lastName': user.lastName,
    'city': user.city,
    'district': user.district,
  });

  @override
  Future<void> setPhoto(String uid, String? path) =>
      _user(uid).update({'photoUrl': path});

  @override
  Future<void> acceptTerms(String uid) => _user(uid).update({
    'termsVersion': Terms.version,
    'termsAcceptedAt': FieldValue.serverTimestamp(),
  });

  @override
  Future<void> requestDeletion(String uid) => _db
      .collection('deletionRequests')
      .doc(uid)
      .set({'requestedAt': FieldValue.serverTimestamp()});

  @override
  Future<String> diagnoseWriteFailure(
    String uid, {
    required String phoneSent,
  }) async {
    String rules;
    try {
      final snap = await _user(uid)
          .get(const GetOptions(source: Source.server));
      rules = snap.exists ? 'oui (profil déjà existant)' : 'oui';
    } on FirebaseException catch (e) {
      rules = e.code == 'permission-denied' ? 'NON' : e.code;
    }
    Object? tokenPhone;
    try {
      final token = await FirebaseAuth.instance.currentUser?.getIdTokenResult(
        true,
      );
      tokenPhone = token?.claims?['phone_number'];
    } catch (_) {
      tokenPhone = '?';
    }
    return 'Règles publiées : $rules · tél. reconnu : $tokenPhone · '
        'tél. envoyé : $phoneSent';
  }
}
