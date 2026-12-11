import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';

import '../domain/chat.dart';

abstract class ChatRepository {
  /// Messages d'une discussion, du plus ancien au plus récent.
  Stream<List<ChatMessage>> watchMessages(String requestId, String artisanId);

  /// Une discussion (null si aucun message encore).
  Stream<ChatThread?> watchThread(String requestId, String artisanId);

  /// Toutes les discussions d'une demande (pour le client).
  Stream<List<ChatThread>> watchThreads(String requestId);

  /// Envoie un message et met à jour le résumé de la discussion.
  Future<void> send(
    ChatThread thread, {
    required String from,
    String? text,
    String? photo,
    String? voice,
    int? voiceSeconds,
  });
}

ChatKind _kindOf({String? photo, String? voice}) => voice != null
    ? ChatKind.voice
    : photo != null
    ? ChatKind.photo
    : ChatKind.text;

class FirestoreChatRepository implements ChatRepository {
  FirestoreChatRepository(this._db);

  final FirebaseFirestore _db;

  CollectionReference<Map<String, dynamic>> _chats(String requestId) =>
      _db.collection('requests').doc(requestId).collection('chats');

  static DateTime? _time(Object? v) => v is Timestamp ? v.toDate() : null;

  static ChatThread _thread(
    String requestId,
    String id,
    Map<String, dynamic> d,
  ) => ChatThread(
    requestId: requestId,
    artisanId: id,
    clientId: d['clientId'] as String? ?? '',
    artisanName: d['artisanName'] as String? ?? '',
    lastText: d['lastText'] as String? ?? '',
    lastKind: ChatKind.values.asNameMap()[d['lastKind']] ?? ChatKind.text,
    lastFrom: d['lastFrom'] as String?,
    lastAt: _time(d['lastAt']),
  );

  @override
  Stream<List<ChatMessage>> watchMessages(String requestId, String artisanId) =>
      _chats(requestId)
          .doc(artisanId)
          .collection('messages')
          .orderBy('createdAt')
          .limitToLast(300)
          .snapshots()
          .map(
            (s) => [
              for (final doc in s.docs)
                ChatMessage(
                  id: doc.id,
                  from: doc.data()['from'] as String? ?? '',
                  text: doc.data()['text'] as String?,
                  photo: doc.data()['photo'] as String?,
                  voice: doc.data()['voice'] as String?,
                  voiceSeconds: (doc.data()['voiceSeconds'] as num?)?.toInt(),
                  // null juste après l'envoi (heure du serveur pas arrivée).
                  createdAt: _time(doc.data()['createdAt']),
                ),
            ],
          );

  @override
  Stream<ChatThread?> watchThread(String requestId, String artisanId) =>
      _chats(requestId)
          .doc(artisanId)
          .snapshots()
          .map((d) => d.exists ? _thread(requestId, d.id, d.data()!) : null);

  @override
  Stream<List<ChatThread>> watchThreads(String requestId) => _chats(requestId)
      .snapshots()
      .map(
        (s) => [for (final d in s.docs) _thread(requestId, d.id, d.data())]
          ..sort(
            (a, b) => (b.lastAt ?? DateTime(2100)).compareTo(
              a.lastAt ?? DateTime(2100),
            ),
          ),
      );

  @override
  Future<void> send(
    ChatThread thread, {
    required String from,
    String? text,
    String? photo,
    String? voice,
    int? voiceSeconds,
  }) async {
    final t = text?.trim();
    final chat = _chats(thread.requestId).doc(thread.artisanId);
    final batch = _db.batch()
      ..set(chat.collection('messages').doc(), {
        'from': from,
        if (t != null && t.isNotEmpty) 'text': t,
        'photo': ?photo,
        'voice': ?voice,
        'voiceSeconds': ?voiceSeconds,
        'createdAt': FieldValue.serverTimestamp(),
      })
      ..set(chat, {
        'artisanId': thread.artisanId,
        'clientId': thread.clientId,
        'artisanName': thread.artisanName,
        'lastText': ChatRules.preview(t ?? ''),
        'lastKind': _kindOf(photo: photo, voice: voice).name,
        'lastFrom': from,
        'lastAt': FieldValue.serverTimestamp(),
      }, SetOptions(merge: true));
    await batch.commit();
  }
}

/// Version en mémoire (tests, démo sans Firebase).
class InMemoryChatRepository implements ChatRepository {
  InMemoryChatRepository({DateTime Function()? clock})
    : _clock = clock ?? DateTime.now;

  final DateTime Function() _clock;
  final threads = <String, ChatThread>{};
  final messages = <String, List<ChatMessage>>{};
  final _changes = StreamController<void>.broadcast();

  static String key(String requestId, String artisanId) =>
      '$requestId/$artisanId';

  Stream<T> _watch<T>(T Function() read) async* {
    yield read();
    yield* _changes.stream.map((_) => read());
  }

  @override
  Stream<List<ChatMessage>> watchMessages(String requestId, String artisanId) =>
      _watch(() => List.of(messages[key(requestId, artisanId)] ?? const []));

  @override
  Stream<ChatThread?> watchThread(String requestId, String artisanId) =>
      _watch(() => threads[key(requestId, artisanId)]);

  @override
  Stream<List<ChatThread>> watchThreads(String requestId) => _watch(
    () => [
      for (final t in threads.values)
        if (t.requestId == requestId) t,
    ],
  );

  @override
  Future<void> send(
    ChatThread thread, {
    required String from,
    String? text,
    String? photo,
    String? voice,
    int? voiceSeconds,
  }) async {
    final k = key(thread.requestId, thread.artisanId);
    final list = messages.putIfAbsent(k, () => []);
    final t = text?.trim();
    final now = _clock();
    list.add(
      ChatMessage(
        id: 'm${list.length + 1}',
        from: from,
        text: t == null || t.isEmpty ? null : t,
        photo: photo,
        voice: voice,
        voiceSeconds: voiceSeconds,
        createdAt: now,
      ),
    );
    threads[k] = ChatThread(
      requestId: thread.requestId,
      artisanId: thread.artisanId,
      clientId: thread.clientId,
      artisanName: thread.artisanName,
      lastText: ChatRules.preview(t ?? ''),
      lastKind: _kindOf(photo: photo, voice: voice),
      lastFrom: from,
      lastAt: now,
    );
    _changes.add(null);
  }
}
