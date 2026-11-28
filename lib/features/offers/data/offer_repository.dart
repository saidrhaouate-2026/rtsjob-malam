import 'package:cloud_firestore/cloud_firestore.dart';

import '../domain/offer.dart';

abstract class OfferRepository {
  /// L'offre de cet artisan sur cette demande (ou null).
  Stream<Offer?> watchMine(String requestId, String artisanId);

  /// Crée ou modifie l'offre (tant qu'elle est en attente).
  Future<void> submit(
    String requestId,
    OfferDraft draft, {
    required String artisanId,
    required String artisanName,
  });

  Future<void> withdraw(String requestId, String artisanId);
}

class FirestoreOfferRepository implements OfferRepository {
  FirestoreOfferRepository(this._db);

  final FirebaseFirestore _db;

  DocumentReference<Map<String, dynamic>> _doc(String requestId, String uid) =>
      _db.collection('requests').doc(requestId).collection('offers').doc(uid);

  @override
  Stream<Offer?> watchMine(String requestId, String artisanId) =>
      _doc(requestId, artisanId).snapshots().map((s) {
        final d = s.data();
        if (d == null) return null;
        final created = d['createdAt'];
        return Offer(
          requestId: requestId,
          artisanId: artisanId,
          artisanName: d['artisanName'] as String? ?? '',
          price: (d['price'] as num? ?? 0).toInt(),
          etaMinutes: (d['etaMinutes'] as num? ?? 30).toInt(),
          message: d['message'] as String? ?? '',
          status: OfferStatus.fromId(d['status']),
          createdAt: created is Timestamp ? created.toDate() : null,
        );
      });

  @override
  Future<void> submit(
    String requestId,
    OfferDraft draft, {
    required String artisanId,
    required String artisanName,
  }) async {
    final ref = _doc(requestId, artisanId);
    final fields = {
      'artisanId': artisanId,
      'artisanName': artisanName,
      'price': draft.price,
      'etaMinutes': draft.etaMinutes,
      'message': draft.message.trim(),
      'status': OfferStatus.pending.name,
    };
    // Lecture d'abord : création (avec createdAt) ou modification.
    final existing = await ref.get();
    if (existing.exists) {
      await ref.update(fields);
    } else {
      await ref.set({...fields, 'createdAt': FieldValue.serverTimestamp()});
    }
  }

  @override
  Future<void> withdraw(String requestId, String artisanId) =>
      _doc(requestId, artisanId).update({'status': OfferStatus.withdrawn.name});
}
