import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';

import '../domain/feedback.dart';

/// Retours des utilisateurs (« Signaler un problème »), traités par l'admin.
abstract class FeedbackRepository {
  Future<void> send({
    required String fromUid,
    required FeedbackKind kind,
    required String message,
    String? photo,
    required String appVersion,
    required String platform,
    required String role,
  });

  /// Admin : retours à traiter, les plus récents d'abord.
  Stream<List<UserFeedback>> watchOpen();
  Future<void> resolve(String id);
}

class FirestoreFeedbackRepository implements FeedbackRepository {
  FirestoreFeedbackRepository(this._db);

  final FirebaseFirestore _db;

  @override
  Future<void> send({
    required String fromUid,
    required FeedbackKind kind,
    required String message,
    String? photo,
    required String appVersion,
    required String platform,
    required String role,
  }) => _db.collection('feedback').add({
    'fromUid': fromUid,
    'kind': kind.id,
    'message': message.trim(),
    'photo': photo,
    'appVersion': appVersion,
    'platform': platform,
    'role': role,
    'status': 'open',
    'createdAt': FieldValue.serverTimestamp(),
  });

  @override
  Stream<List<UserFeedback>> watchOpen() => _db
      .collection('feedback')
      .where('status', isEqualTo: 'open')
      .snapshots()
      .map((s) {
        final list = [
          for (final d in s.docs)
            UserFeedback(
              id: d.id,
              fromUid: d.data()['fromUid'] as String? ?? '',
              kind: FeedbackKind.fromId(d.data()['kind']),
              message: d.data()['message'] as String? ?? '',
              photo: d.data()['photo'] as String?,
              appVersion: d.data()['appVersion'] as String? ?? '',
              platform: d.data()['platform'] as String? ?? '',
              role: d.data()['role'] as String? ?? '',
              createdAt: (d.data()['createdAt'] as Timestamp?)?.toDate(),
            ),
        ];
        list.sort(
          (a, b) => (b.createdAt ?? DateTime.now()).compareTo(
            a.createdAt ?? DateTime.now(),
          ),
        );
        return list;
      });

  @override
  Future<void> resolve(String id) =>
      _db.collection('feedback').doc(id).update({'status': 'resolved'});
}

/// Version en mémoire (tests, démo).
class InMemoryFeedbackRepository implements FeedbackRepository {
  final items = <UserFeedback>[];
  final _changes = StreamController<void>.broadcast();
  var _n = 0;

  @override
  Future<void> send({
    required String fromUid,
    required FeedbackKind kind,
    required String message,
    String? photo,
    required String appVersion,
    required String platform,
    required String role,
  }) async {
    items.add(
      UserFeedback(
        id: 'feedback-${_n++}',
        fromUid: fromUid,
        kind: kind,
        message: message.trim(),
        photo: photo,
        appVersion: appVersion,
        platform: platform,
        role: role,
        createdAt: DateTime.now(),
      ),
    );
    _changes.add(null);
  }

  List<UserFeedback> get _open => [
    for (final f in items.reversed)
      if (!f.resolved) f,
  ];

  @override
  Stream<List<UserFeedback>> watchOpen() async* {
    yield _open;
    await for (final _ in _changes.stream) {
      yield _open;
    }
  }

  @override
  Future<void> resolve(String id) async {
    final i = items.indexWhere((f) => f.id == id);
    if (i < 0) return;
    final f = items[i];
    items[i] = UserFeedback(
      id: f.id,
      fromUid: f.fromUid,
      kind: f.kind,
      message: f.message,
      photo: f.photo,
      appVersion: f.appVersion,
      platform: f.platform,
      role: f.role,
      createdAt: f.createdAt,
      resolved: true,
    );
    _changes.add(null);
  }
}
