import 'package:cloud_firestore/cloud_firestore.dart';

import '../../artisan/domain/artisan_profile.dart';
import '../../requests/domain/service_request.dart';
import '../domain/offer.dart';

abstract class OfferRepository {
  /// L'offre de cet artisan sur cette demande (ou null).
  Stream<Offer?> watchMine(String requestId, String artisanId);

  /// Toutes les offres d'une demande (pour le client), en temps réel.
  Stream<List<Offer>> watchForRequest(String requestId);

  /// Crée ou modifie l'offre (tant qu'elle est en attente).
  Future<void> submit(
    String requestId,
    OfferDraft draft, {
    required ArtisanProfile artisan,
    required String artisanName,
    required String artisanPhone,
    String? artisanPhoto,
  });

  Future<void> withdraw(String requestId, String artisanId);

  /// Le client refuse une offre.
  Future<void> decline(String requestId, String artisanId);

  /// Le client reconsidère une offre qu'il avait refusée.
  Future<void> reconsider(String requestId, String artisanId);

  /// Le client propose un autre prix (plus bas) à l'artisan.
  Future<void> proposeCounter(Offer offer, int price);

  /// L'artisan répond au prix du client : accepter (son offre passe à ce
  /// prix) ou garder son prix.
  Future<void> answerCounter(
    Offer offer, {
    required bool accept,
    required ArtisanProfile artisan,
    required String artisanName,
    required String artisanPhone,
    String? artisanPhoto,
  });
}

class FirestoreOfferRepository implements OfferRepository {
  FirestoreOfferRepository(this._db);

  final FirebaseFirestore _db;

  CollectionReference<Map<String, dynamic>> _offers(String requestId) =>
      _db.collection('requests').doc(requestId).collection('offers');

  static Offer fromDoc(String requestId, String id, Map<String, dynamic> d) {
    final created = d['createdAt'];
    return Offer(
      requestId: requestId,
      artisanId: id,
      artisanName: d['artisanName'] as String? ?? '',
      price: (d['price'] as num? ?? 0).toInt(),
      etaMinutes: (d['etaMinutes'] as num? ?? 30).toInt(),
      message: d['message'] as String? ?? '',
      status: OfferStatus.fromId(d['status']),
      createdAt: created is Timestamp ? created.toDate() : null,
      artisanRatingSum: (d['artisanRatingSum'] as num? ?? 0).toInt(),
      artisanPhone: d['artisanPhone'] as String? ?? '',
      artisanPhoto: d['artisanPhoto'] as String?,
      artisanRatingCount: (d['artisanRatingCount'] as num? ?? 0).toInt(),
      artisanJobs: (d['artisanJobs'] as num? ?? 0).toInt(),
      artisanVerified: d['artisanVerified'] == true,
      artisanLocation: GeoLocation.fromMap(d['artisanLocation']),
      counterPrice: (d['counterPrice'] as num?)?.toInt(),
      counterStatus: CounterStatus.fromId(d['counterStatus']),
      counterCount: (d['counterCount'] as num? ?? 0).toInt(),
    );
  }

  @override
  Stream<Offer?> watchMine(String requestId, String artisanId) =>
      _offers(requestId)
          .doc(artisanId)
          .snapshots()
          .map(
            (s) =>
                s.data() == null ? null : fromDoc(requestId, s.id, s.data()!),
          );

  @override
  Stream<List<Offer>> watchForRequest(String requestId) =>
      _offers(requestId).snapshots().map(
        (snap) =>
            [for (final d in snap.docs) fromDoc(requestId, d.id, d.data())]
              ..sort(
                (a, b) => (a.createdAt ?? DateTime(3000)).compareTo(
                  b.createdAt ?? DateTime(3000),
                ),
              ),
      );

  /// Champs écrits par l'artisan (recopiés de sa fiche à chaque écriture).
  static Map<String, dynamic> _fields(
    OfferDraft draft, {
    required ArtisanProfile artisan,
    required String artisanName,
    required String artisanPhone,
    String? artisanPhoto,
  }) => {
    'artisanId': artisan.uid,
    'artisanName': artisanName,
    'price': draft.price,
    'etaMinutes': draft.etaMinutes,
    'message': draft.message.trim(),
    'status': OfferStatus.pending.name,
    // Recopiés de la fiche artisan ; les règles vérifient qu'ils sont exacts.
    'artisanRatingSum': artisan.ratingSum,
    'artisanPhone': artisanPhone,
    'artisanPhoto': artisanPhoto,
    'artisanRatingCount': artisan.ratingCount,
    'artisanJobs': artisan.jobsCount,
    'artisanVerified': artisan.verifiedCin,
    'artisanLocation': artisan.locationRaw,
  };

  @override
  Future<void> submit(
    String requestId,
    OfferDraft draft, {
    required ArtisanProfile artisan,
    required String artisanName,
    required String artisanPhone,
    String? artisanPhoto,
  }) async {
    final ref = _offers(requestId).doc(artisan.uid);
    final fields = _fields(
      draft,
      artisan: artisan,
      artisanName: artisanName,
      artisanPhone: artisanPhone,
      artisanPhoto: artisanPhoto,
    );
    final existing = await ref.get();
    if (existing.exists) {
      // Nouvelle offre pendant qu'un prix du client attend : c'est une
      // réponse (l'artisan ne prend pas le prix du client).
      final pendingCounter =
          existing.data()?['counterStatus'] == CounterStatus.pending.name;
      await ref.update({
        ...fields,
        if (pendingCounter) 'counterStatus': CounterStatus.declined.name,
      });
    } else {
      await ref.set({...fields, 'createdAt': FieldValue.serverTimestamp()});
    }
  }

  @override
  Future<void> withdraw(String requestId, String artisanId) =>
      _offers(requestId)
          .doc(artisanId)
          .update({'status': OfferStatus.withdrawn.name});

  @override
  Future<void> decline(String requestId, String artisanId) =>
      _offers(requestId)
          .doc(artisanId)
          .update({'status': OfferStatus.declined.name});

  @override
  Future<void> reconsider(String requestId, String artisanId) =>
      _offers(requestId)
          .doc(artisanId)
          .update({'status': OfferStatus.pending.name});

  @override
  Future<void> proposeCounter(Offer offer, int price) =>
      _offers(offer.requestId).doc(offer.artisanId).update({
        'counterPrice': price,
        'counterStatus': CounterStatus.pending.name,
        'counterCount': offer.counterCount + 1,
        'counterAt': FieldValue.serverTimestamp(),
      });

  @override
  Future<void> answerCounter(
    Offer offer, {
    required bool accept,
    required ArtisanProfile artisan,
    required String artisanName,
    required String artisanPhone,
    String? artisanPhoto,
  }) {
    final draft = OfferDraft(
      price: accept ? offer.counterPrice! : offer.price,
      etaMinutes: offer.etaMinutes,
      message: offer.message,
    );
    return _offers(offer.requestId).doc(offer.artisanId).update({
      ..._fields(
        draft,
        artisan: artisan,
        artisanName: artisanName,
        artisanPhone: artisanPhone,
        artisanPhoto: artisanPhoto,
      ),
      'counterStatus':
          (accept ? CounterStatus.accepted : CounterStatus.declined).name,
    });
  }
}
