import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/chat_repository.dart';
import '../domain/chat.dart';

final chatRepositoryProvider = Provider<ChatRepository>(
  // Sans Firebase (tests, démo web) : version en mémoire.
  (ref) => Firebase.apps.isEmpty
      ? InMemoryChatRepository()
      : FirestoreChatRepository(FirebaseFirestore.instance),
);

/// Messages d'une discussion (demande, artisan).
final chatMessagesProvider =
    StreamProvider.family<List<ChatMessage>, (String, String)>(
      (ref, ids) =>
          ref.watch(chatRepositoryProvider).watchMessages(ids.$1, ids.$2),
    );

/// Résumé d'une discussion (demande, artisan).
final chatThreadProvider = StreamProvider.family<ChatThread?, (String, String)>(
  (ref, ids) => ref.watch(chatRepositoryProvider).watchThread(ids.$1, ids.$2),
);

/// Discussions d'une demande (côté client).
final chatThreadsProvider = StreamProvider.family<List<ChatThread>, String>(
  (ref, requestId) => ref.watch(chatRepositoryProvider).watchThreads(requestId),
);
