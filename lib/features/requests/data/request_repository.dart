import 'dart:async';
import 'dart:io';

import 'package:cloud_firestore/cloud_firestore.dart';

import '../../../core/time/server_clock.dart';
import '../../trades/domain/trade.dart';
import '../domain/service_request.dart';

abstract class RequestRepository {
  /// Crée la demande et renvoie son identifiant.
  Future<String> create(RequestDraft draft, {required String clientId});

  Stream<ServiceRequest?> watch(String requestId);

  /// Dernière demande du client (ou null).
  Stream<ServiceRequest?> watchLatestForClient(String clientId);

  /// Demandes ouvertes de ces métiers (pour les artisans). Le tri par distance
  /// et l'expiration sont faits ensuite, dans l'application.
  Stream<List<ServiceRequest>> watchOpen(List<Trade> trades);

  Future<void> cancel(String requestId);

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
      // Pendant l'écriture, createdAt est encore vide : on prend « maintenant ».
      createdAt: _date(d['createdAt']) ?? _clock.now(),
      expiresAt: (_date(d['createdAt']) ?? _clock.now()).add(
        ServiceRequest.openDuration,
      ),
    );
  }
}
