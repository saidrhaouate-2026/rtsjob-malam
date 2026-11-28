import 'package:cloud_firestore/cloud_firestore.dart';

import '../domain/review.dart';

abstract class ReviewRepository {
  /// L'avis déjà laissé par cette personne sur cette intervention (ou null).
  Stream<Review?> watchMine(String requestId, String fromUid);

  /// Avis reçus par cette personne, les plus récents d'abord.
  Stream<List<Review>> watchReceived(String toUid);

  /// Enregistre l'avis. Si [artisanRated] est vrai (le client note
  /// l'artisan), la note de l'artisan est mise à jour dans la même opération.
  Future<void> submit(Review review, {required bool artisanRated});
}

class FirestoreReviewRepository implements ReviewRepository {
  FirestoreReviewRepository(this._db);

  final FirebaseFirestore _db;

  DocumentReference<Map<String, dynamic>> _doc(String id) =>
      _db.collection('reviews').doc(id);

  @override
  Stream<Review?> watchMine(String requestId, String fromUid) =>
      _doc(Review.idFor(requestId, fromUid)).snapshots().map((s) {
        final d = s.data();
        if (d == null) return null;
        return Review(
          requestId: d['requestId'] as String? ?? requestId,
          fromUid: d['fromUid'] as String? ?? fromUid,
          toUid: d['toUid'] as String? ?? '',
          stars: (d['stars'] as num? ?? 0).toInt(),
          comment: d['comment'] as String? ?? '',
        );
      });

  static Review _from(Map<String, dynamic> d) {
    final created = d['createdAt'];
    return Review(
      requestId: d['requestId'] as String? ?? '',
      fromUid: d['fromUid'] as String? ?? '',
      toUid: d['toUid'] as String? ?? '',
      stars: (d['stars'] as num? ?? 0).toInt(),
      comment: d['comment'] as String? ?? '',
      createdAt: created is Timestamp ? created.toDate() : null,
    );
  }

  @override
  Stream<List<Review>> watchReceived(String toUid) => _db
      .collection('reviews')
      .where('toUid', isEqualTo: toUid)
      .snapshots()
      .map(
        (snap) => [for (final d in snap.docs) _from(d.data())]
          ..sort(
            (a, b) => (b.createdAt ?? DateTime(2000)).compareTo(
              a.createdAt ?? DateTime(2000),
            ),
          ),
      );

  @override
  Future<void> submit(Review review, {required bool artisanRated}) {
    final batch = _db.batch();
    batch.set(_doc(review.id), {
      'requestId': review.requestId,
      'fromUid': review.fromUid,
      'toUid': review.toUid,
      'stars': review.stars,
      'comment': review.comment.trim(),
      'createdAt': FieldValue.serverTimestamp(),
    });
    if (artisanRated) {
      // Pas besoin de lire la fiche : le serveur fait les additions,
      // les règles vérifient +1 avis et + le nombre d'étoiles.
      batch.update(_db.collection('artisans').doc(review.toUid), {
        'ratingSum': FieldValue.increment(review.stars),
        'ratingCount': FieldValue.increment(1),
        'lastReviewId': review.id,
      });
    }
    return batch.commit();
  }
}
