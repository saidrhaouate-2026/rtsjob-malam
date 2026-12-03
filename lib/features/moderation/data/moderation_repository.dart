import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';

import '../domain/moderation.dart';

/// Signalements (lus et traités par l'admin) et blocages (propres à chacun).
abstract class ModerationRepository {
  Future<void> report({
    required String fromUid,
    required String targetUid,
    required String targetName,
    required ReportKind kind,
    required ReportReason reason,
    String? refId,
    String comment,
  });

  Future<void> block(String me, BlockedUser other);
  Future<void> unblock(String me, String otherUid);

  /// Personnes que j'ai bloquées.
  Stream<List<BlockedUser>> watchBlocked(String me);

  /// Admin : signalements à traiter, les plus récents d'abord.
  Stream<List<Report>> watchOpenReports();
  Future<void> resolve(String reportId);
}

class FirestoreModerationRepository implements ModerationRepository {
  FirestoreModerationRepository(this._db);

  final FirebaseFirestore _db;

  @override
  Future<void> report({
    required String fromUid,
    required String targetUid,
    required String targetName,
    required ReportKind kind,
    required ReportReason reason,
    String? refId,
    String comment = '',
  }) => _db.collection('reports').add({
    'fromUid': fromUid,
    'targetUid': targetUid,
    'targetName': targetName,
    'kind': kind.id,
    'reason': reason.id,
    'refId': refId,
    'comment': comment.trim(),
    'status': 'open',
    'createdAt': FieldValue.serverTimestamp(),
  });

  @override
  Future<void> block(String me, BlockedUser other) =>
      _db.collection('blocks').doc(BlockedUser.docId(me, other.uid)).set({
        'blockerUid': me,
        'blockedUid': other.uid,
        'blockedName': other.name,
        'createdAt': FieldValue.serverTimestamp(),
      });

  @override
  Future<void> unblock(String me, String otherUid) =>
      _db.collection('blocks').doc(BlockedUser.docId(me, otherUid)).delete();

  @override
  Stream<List<BlockedUser>> watchBlocked(String me) => _db
      .collection('blocks')
      .where('blockerUid', isEqualTo: me)
      .snapshots()
      .map(
        (s) => [
          for (final d in s.docs)
            BlockedUser(
              uid: d.data()['blockedUid'] as String? ?? '',
              name: d.data()['blockedName'] as String? ?? '',
            ),
        ],
      );

  @override
  Stream<List<Report>> watchOpenReports() => _db
      .collection('reports')
      .where('status', isEqualTo: 'open')
      .snapshots()
      .map((s) {
        final list = [
          for (final d in s.docs)
            Report(
              id: d.id,
              fromUid: d.data()['fromUid'] as String? ?? '',
              targetUid: d.data()['targetUid'] as String? ?? '',
              targetName: d.data()['targetName'] as String? ?? '',
              kind: ReportKind.fromId(d.data()['kind']),
              reason: ReportReason.fromId(d.data()['reason']),
              refId: d.data()['refId'] as String?,
              comment: d.data()['comment'] as String? ?? '',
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
  Future<void> resolve(String reportId) =>
      _db.collection('reports').doc(reportId).update({'status': 'resolved'});
}

/// Version en mémoire (tests, démo).
class InMemoryModerationRepository implements ModerationRepository {
  final reports = <Report>[];
  final blocks = <String, List<BlockedUser>>{};
  final _changes = StreamController<void>.broadcast();
  var _n = 0;

  @override
  Future<void> report({
    required String fromUid,
    required String targetUid,
    required String targetName,
    required ReportKind kind,
    required ReportReason reason,
    String? refId,
    String comment = '',
  }) async {
    reports.add(
      Report(
        id: 'report-${_n++}',
        fromUid: fromUid,
        targetUid: targetUid,
        targetName: targetName,
        kind: kind,
        reason: reason,
        refId: refId,
        comment: comment.trim(),
        createdAt: DateTime.now(),
      ),
    );
    _changes.add(null);
  }

  @override
  Future<void> block(String me, BlockedUser other) async {
    final list = blocks.putIfAbsent(me, () => []);
    list.removeWhere((b) => b.uid == other.uid);
    list.add(other);
    _changes.add(null);
  }

  @override
  Future<void> unblock(String me, String otherUid) async {
    blocks[me]?.removeWhere((b) => b.uid == otherUid);
    _changes.add(null);
  }

  @override
  Stream<List<BlockedUser>> watchBlocked(String me) async* {
    yield List.of(blocks[me] ?? const []);
    await for (final _ in _changes.stream) {
      yield List.of(blocks[me] ?? const []);
    }
  }

  List<Report> get _open => [
    for (final r in reports.reversed)
      if (!r.resolved) r,
  ];

  @override
  Stream<List<Report>> watchOpenReports() async* {
    yield _open;
    await for (final _ in _changes.stream) {
      yield _open;
    }
  }

  @override
  Future<void> resolve(String reportId) async {
    final i = reports.indexWhere((r) => r.id == reportId);
    if (i < 0) return;
    final r = reports[i];
    reports[i] = Report(
      id: r.id,
      fromUid: r.fromUid,
      targetUid: r.targetUid,
      targetName: r.targetName,
      kind: r.kind,
      reason: r.reason,
      refId: r.refId,
      comment: r.comment,
      createdAt: r.createdAt,
      resolved: true,
    );
    _changes.add(null);
  }
}
