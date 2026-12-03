import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../auth/presentation/auth_providers.dart';
import '../data/moderation_repository.dart';
import '../domain/moderation.dart';

final moderationRepositoryProvider = Provider<ModerationRepository>(
  // Sans Firebase (tests, démo web) : version en mémoire.
  (ref) => Firebase.apps.isEmpty
      ? InMemoryModerationRepository()
      : FirestoreModerationRepository(FirebaseFirestore.instance),
);

/// Personnes que j'ai bloquées.
final blockedUsersProvider = StreamProvider<List<BlockedUser>>((ref) {
  final uid = ref.watch(authStateProvider).value;
  if (uid == null) return Stream.value(const []);
  return ref.watch(moderationRepositoryProvider).watchBlocked(uid);
});

/// Identifiants bloqués (pour filtrer offres, demandes, carte).
final blockedIdsProvider = Provider<Set<String>>(
  (ref) => {
    for (final b in ref.watch(blockedUsersProvider).value ?? const []) b.uid,
  },
);

/// Admin : signalements à traiter.
final openReportsProvider = StreamProvider<List<Report>>(
  (ref) => ref.watch(moderationRepositoryProvider).watchOpenReports(),
);
