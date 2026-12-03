import 'dart:async';
import 'dart:io';

import 'package:cloud_firestore/cloud_firestore.dart';

import '../../../core/time/server_clock.dart';
import '../../offers/domain/offer.dart';
import '../../trades/domain/trade.dart';
import '../../tracking/domain/tracked_position.dart';
import '../domain/service_request.dart';

abstract class RequestRepository {
  /// Crée la demande et renvoie son identifiant.
  Future<String> create(RequestDraft draft, {required String clientId});

  Stream<ServiceRequest?> watch(String requestId);

  /// Dernière demande du client (ou null).
  Stream<ServiceRequest?> watchLatestForClient(String clientId);

  /// Toutes les demandes du client, de la plus récente à la plus ancienne.
  Stream<List<ServiceRequest>> watchForClient(String clientId);

  /// Demandes ouvertes de ces métiers (pour les artisans). Le tri par distance
  /// et l'expiration sont faits ensuite, dans l'application.
  Stream<List<ServiceRequest>> watchOpen(List<Trade> trades);

  /// Le client accepte une offre, en une seule opération (transaction) :
  /// demande « attribuée », offre acceptée, autres offres refusées, code de
  /// début créé. Renvoie le code.
  Future<String> acceptOffer(
    ServiceRequest request,
    Offer offer, {
    required String clientPhone,
  });

  /// Photos et vocal envoyés après la création de la demande.
  Future<void> attachMedia(
    String requestId, {
    required List<String> photos,
    String? voicePath,
  });

  /// Code de début (lisible par le client seulement).
  Stream<String?> watchStartCode(String requestId);

  /// Téléphone du client (lisible par l'artisan choisi).
  Stream<String?> watchClientPhone(String requestId);

  /// L'artisan part chez le client.
  Future<void> markOnTheWay(String requestId);

  /// L'artisan est arrivé et saisit le code donné par le client.
  /// Échoue (permission refusée) si le code est faux.
  Future<void> arriveWithCode(String requestId, String code);

  /// Intervention terminée (+1 intervention pour l'artisan).
  Future<void> markDone(String requestId, {required String artisanId});

  /// Demandes attribuées à cet artisan.
  Stream<List<ServiceRequest>> watchAssignedTo(String artisanId);

  Future<void> cancel(String requestId);

  /// L'artisan en route partage sa position avec le client.
  Future<void> shareArtisanPosition(String requestId, GeoLocation at);

  /// Dernière position partagée par l'artisan (null si aucune).
  Stream<TrackedPosition?> watchArtisanPosition(String requestId);

  /// Relance une demande dont le délai est passé : 30 nouvelles minutes et
  /// nouvelle notification aux artisans proches.
  Future<void> relaunch(ServiceRequest request);

  /// Après un refus d'envoi : règles des demandes publiées ? heure du
  /// téléphone correcte ?
  Future<String> diagnoseCreateFailure(String clientId);
}

class FirestoreRequestRepository implements RequestRepository {
  FirestoreRequestRepository(this._db, this._clock);

  final FirebaseFirestore _db;
  final ServerClock _clock;

  CollectionReference<Map<String, dynamic>> get _requests =>
      _db.collection('requests');

  @override
  Future<String> create(RequestDraft draft, {required String clientId}) async {
    final data = draft.toFirestore(clientId: clientId);
    final doc = _requests.doc();
    await doc.set({
      ..._toTimestamps(data),
      'createdAt': FieldValue.serverTimestamp(),
    });
    // L'heure d'enregistrement fixée par le serveur permet de recaler
    // l'horloge (compte à rebours juste même si le téléphone n'est pas à l'heure).
    try {
      final snap = await doc.get(const GetOptions(source: Source.server));
      final created = snap.data()?['createdAt'];
      if (created is Timestamp) {
        _clock.calibrate(created.toDate(), DateTime.now());
      }
    } catch (_) {}
    return doc.id;
  }

  @override
  Stream<ServiceRequest?> watch(String requestId) => _requests
      .doc(requestId)
      .snapshots()
      .map((s) => s.data() == null ? null : _fromDoc(s.id, s.data()!));

  @override
  Stream<List<ServiceRequest>> watchForClient(String clientId) =>
      _requests.where('clientId', isEqualTo: clientId).snapshots().map((snap) {
        final list = [for (final d in snap.docs) ?_fromDoc(d.id, d.data())];
        list.sort(
          (a, b) => (b.createdAt ?? DateTime.now()).compareTo(
            a.createdAt ?? DateTime.now(),
          ),
        );
        return list;
      });

  @override
  Stream<ServiceRequest?> watchLatestForClient(String clientId) {
    // Filtre simple sur clientId (pas besoin d'index composé) ;
    // le tri par date se fait ici.
    return _requests
        .where('clientId', isEqualTo: clientId)
        .limit(50)
        .snapshots()
        .map((snap) {
          final list = [for (final d in snap.docs) _fromDoc(d.id, d.data())]
            ..removeWhere((r) => r == null);
          if (list.isEmpty) return null;
          list.sort(
            (a, b) => (b!.createdAt ?? DateTime.now()).compareTo(
              a!.createdAt ?? DateTime.now(),
            ),
          );
          return list.first;
        });
  }

  @override
  Stream<List<ServiceRequest>> watchOpen(List<Trade> trades) {
    if (trades.isEmpty) return Stream.value(const []);
    // Une requête par métier (« status == open » et « trade == X ») : simple
    // à vérifier pour les règles de sécurité et sans index composé.
    final latest = <Trade, List<ServiceRequest>>{};
    late final StreamController<List<ServiceRequest>> controller;
    final subs = <StreamSubscription<void>>[];
    controller = StreamController<List<ServiceRequest>>(
      onListen: () {
        for (final t in trades) {
          subs.add(
            _requests
                .where('status', isEqualTo: RequestStatus.open.id)
                .where('trade', isEqualTo: t.id)
                .snapshots()
                .listen((snap) {
                  latest[t] = [
                    for (final d in snap.docs) ?_fromDoc(d.id, d.data()),
                  ];
                  controller.add([for (final l in latest.values) ...l]);
                }, onError: controller.addError),
          );
        }
      },
      onCancel: () async {
        for (final s in subs) {
          await s.cancel();
        }
      },
    );
    return controller.stream;
  }

  @override
  Future<String> acceptOffer(
    ServiceRequest request,
    Offer offer, {
    required String clientPhone,
  }) async {
    final reqRef = _requests.doc(request.id);
    final offersRef = reqRef.collection('offers');
    // Les autres offres en attente, lues juste avant la transaction.
    final pending = await offersRef
        .where('status', isEqualTo: OfferStatus.pending.name)
        .get();
    final code = StartCode.generate();
    await _db.runTransaction((tx) async {
      final req = await tx.get(reqRef);
      if (req.data()?['status'] != RequestStatus.open.id) {
        throw StateError('request-not-open');
      }
      final chosen = await tx.get(offersRef.doc(offer.artisanId));
      if (chosen.data()?['status'] != OfferStatus.pending.name) {
        throw StateError('offer-not-pending');
      }
      tx.update(reqRef, {
        'status': RequestStatus.assigned.id,
        'assignedArtisanId': offer.artisanId,
        'acceptedOfferId': offer.artisanId,
        'agreedPrice': offer.price,
      });
      // Le code reste privé : l'artisan ne peut pas le lire.
      tx.set(reqRef.collection('private').doc('start'), {'code': code});
      // Le téléphone du client, pour l'artisan choisi seulement.
      tx.set(reqRef.collection('contact').doc('client'), {
        'phone': clientPhone,
      });
      tx.update(offersRef.doc(offer.artisanId), {
        'status': OfferStatus.accepted.name,
      });
      for (final d in pending.docs) {
        if (d.id != offer.artisanId) {
          tx.update(d.reference, {'status': OfferStatus.declined.name});
        }
      }
    });
    return code;
  }

  @override
  Stream<String?> watchStartCode(String requestId) => _requests
      .doc(requestId)
      .collection('private')
      .doc('start')
      .snapshots()
      .map((s) => s.data()?['code'] as String?);

  @override
  Future<void> attachMedia(
    String requestId, {
    required List<String> photos,
    String? voicePath,
  }) => _requests.doc(requestId).update({
    'photos': photos,
    'voiceUrl': voicePath,
  });

  @override
  Stream<String?> watchClientPhone(String requestId) => _requests
      .doc(requestId)
      .collection('contact')
      .doc('client')
      .snapshots()
      .map((s) => s.data()?['phone'] as String?);

  @override
  Future<void> markOnTheWay(String requestId) =>
      _requests.doc(requestId).update({'status': RequestStatus.onTheWay.id});

  @override
  Future<void> arriveWithCode(String requestId, String code) => _requests
      .doc(requestId)
      .update({'status': RequestStatus.onSite.id, 'startCodeAttempt': code});

  @override
  Future<void> markDone(String requestId, {required String artisanId}) {
    final batch = _db.batch();
    batch.update(_requests.doc(requestId), {
      'status': RequestStatus.done.id,
      'doneAt': FieldValue.serverTimestamp(),
    });
    // Compteur d'interventions (vérifié par les règles : +1 par mission).
    batch.update(_db.collection('artisans').doc(artisanId), {
      'jobsCount': FieldValue.increment(1),
      'lastJobId': requestId,
    });
    return batch.commit();
  }

  @override
  Stream<List<ServiceRequest>> watchAssignedTo(String artisanId) => _requests
      .where('assignedArtisanId', isEqualTo: artisanId)
      .snapshots()
      .map((snap) => [for (final d in snap.docs) ?_fromDoc(d.id, d.data())]);

  @override
  Future<String> diagnoseCreateFailure(String clientId) async {
    String rules;
    try {
      await _requests
          .where('clientId', isEqualTo: clientId)
          .limit(1)
          .get(const GetOptions(source: Source.server));
      rules = 'oui';
    } on FirebaseException catch (e) {
      rules = e.code == 'permission-denied' ? 'NON' : e.code;
    }
    String clock;
    try {
      final client = HttpClient()
        ..connectionTimeout = const Duration(seconds: 8);
      final req = await client.headUrl(Uri.parse('https://www.google.com'));
      final res = await req.close();
      final date = res.headers.date;
      client.close();
      if (date == null) {
        clock = '?';
      } else {
        final diff = DateTime.now().toUtc().difference(date).inMinutes;
        clock = diff.abs() <= 2 ? 'OK' : 'décalée de $diff min';
      }
    } catch (_) {
      clock = '?';
    }
    return 'Règles des demandes : $rules · heure du téléphone : $clock';
  }

  @override
  Future<void> cancel(String requestId) =>
      _requests.doc(requestId).update({'status': RequestStatus.cancelled.id});

  @override
  Future<void> shareArtisanPosition(String requestId, GeoLocation at) =>
      _requests.doc(requestId).collection('tracking').doc('artisan').set({
        'lat': at.lat,
        'lng': at.lng,
        'updatedAt': FieldValue.serverTimestamp(),
      });

  @override
  Stream<TrackedPosition?> watchArtisanPosition(String requestId) => _requests
      .doc(requestId)
      .collection('tracking')
      .doc('artisan')
      .snapshots()
      .map((s) {
        final d = s.data();
        final loc = GeoLocation.fromMap(d);
        if (loc == null) return null;
        return TrackedPosition(
          location: loc,
          updatedAt: _date(d!['updatedAt']),
        );
      });

  @override
  Future<void> relaunch(ServiceRequest request) =>
      _requests.doc(request.id).update({
        'createdAt': FieldValue.serverTimestamp(),
        'relaunchCount': request.relaunchCount + 1,
      });

  /// Convertit récursivement les DateTime en Timestamp Firestore.
  static Object? _convert(Object? v) => switch (v) {
    DateTime d => Timestamp.fromDate(d),
    Map m => {for (final e in m.entries) e.key as String: _convert(e.value)},
    List l => [for (final e in l) _convert(e)],
    _ => v,
  };

  static Map<String, Object?> _toTimestamps(Map<String, Object?> m) =>
      _convert(m)! as Map<String, Object?>;

  static DateTime? _date(Object? v) => v is Timestamp ? v.toDate() : null;

  /// Lit une demande telle qu'enregistrée dans Firestore.
  ServiceRequest? fromData(String id, Map<String, dynamic> d) =>
      _fromDoc(id, d);

  ServiceRequest? _fromDoc(String id, Map<String, dynamic> d) {
    final trade = Trade.fromId(d['trade'] as String?);
    if (trade == null) return null;
    final when = d['when'];
    return ServiceRequest(
      id: id,
      clientId: d['clientId'] as String? ?? '',
      trade: trade,
      description: d['description'] as String? ?? '',
      address: d['address'] as String? ?? '',
      location: GeoLocation.fromMap(d['location']),
      when: RequestWhen.fromFirestore(
        when,
        scheduledAt: when is Map ? _date(when['scheduledAt']) : null,
      ),
      clientPrice: (d['clientPrice'] as num?)?.toInt(),
      status: RequestStatus.fromId(d['status']),
      assignedArtisanId: d['assignedArtisanId'] as String?,
      acceptedOfferId: d['acceptedOfferId'] as String?,
      agreedPrice: (d['agreedPrice'] as num?)?.toInt(),
      doneAt: _date(d['doneAt']),
      photos: [
        for (final p in (d['photos'] as List? ?? const []))
          if (p is String) p,
      ],
      voicePath: d['voiceUrl'] as String?,
      relaunchCount: (d['relaunchCount'] as num?)?.toInt() ?? 0,
      // Pendant l'écriture, createdAt est encore vide : on prend « maintenant ».
      createdAt: _date(d['createdAt']) ?? _clock.now(),
      expiresAt: (_date(d['createdAt']) ?? _clock.now()).add(
        ServiceRequest.openDuration,
      ),
    );
  }
}
