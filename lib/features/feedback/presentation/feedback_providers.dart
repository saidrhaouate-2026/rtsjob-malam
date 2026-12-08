import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:package_info_plus/package_info_plus.dart';

import '../data/feedback_repository.dart';
import '../domain/feedback.dart';

final feedbackRepositoryProvider = Provider<FeedbackRepository>(
  // Sans Firebase (tests, démo web) : version en mémoire.
  (ref) => Firebase.apps.isEmpty
      ? InMemoryFeedbackRepository()
      : FirestoreFeedbackRepository(FirebaseFirestore.instance),
);

/// Version de l'application, ex. « 1.20.0 (37) » (vide si inconnue).
final appVersionProvider = FutureProvider<String>((ref) async {
  try {
    // Jamais bloquant : sans réponse en 3 s, la version reste vide.
    final info = await PackageInfo.fromPlatform().timeout(
      const Duration(seconds: 3),
    );
    return '${info.version} (${info.buildNumber})';
  } catch (_) {
    return '';
  }
});

/// Admin : retours à traiter.
final openFeedbackProvider = StreamProvider<List<UserFeedback>>(
  (ref) => ref.watch(feedbackRepositoryProvider).watchOpen(),
);
