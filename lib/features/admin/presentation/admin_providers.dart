import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/time/server_clock.dart';
import '../../artisan/data/artisan_repository.dart';
import '../../artisan/domain/artisan_profile.dart';
import '../../auth/presentation/auth_providers.dart';
import '../../profile/domain/app_user.dart';
import '../../requests/data/request_repository.dart';
import '../../requests/domain/service_request.dart';
import '../../requests/presentation/request_providers.dart';
import '../data/admin_repository.dart';
import '../domain/admin_stats.dart';

final adminRepositoryProvider = Provider<AdminRepository>((ref) {
  final db = FirebaseFirestore.instance;
  return FirestoreAdminRepository(
    db,
    FirestoreArtisanRepository(db),
    FirestoreRequestRepository(db, ref.watch(serverClockProvider)),
  );
});

/// Le compte connecté est-il administrateur ?
final isAdminProvider = StreamProvider<bool>((ref) {
  final uid = ref.watch(authStateProvider).value;
  if (uid == null) return Stream.value(false);
  return ref.watch(adminRepositoryProvider).watchIsAdmin(uid);
});

final adminArtisansProvider =
    StreamProvider.family<List<ArtisanProfile>, ArtisanStatus>(
      (ref, status) => ref.watch(adminRepositoryProvider).watchArtisans(status),
    );

final adminUserProvider = StreamProvider.family<AppUser?, String>(
  (ref, uid) => ref.watch(adminRepositoryProvider).watchUser(uid),
);

/// Demandes des dernières 24 heures.
final adminRecentRequestsProvider = StreamProvider<List<ServiceRequest>>((ref) {
  final since = ref.read(clockProvider)().subtract(const Duration(hours: 24));
  return ref.watch(adminRepositoryProvider).watchRequestsSince(since);
});

/// Chiffres clés de l'onglet « Stats » (rechargés en tirant vers le bas).
final adminStatsProvider = FutureProvider.autoDispose<AdminStats>(
  (ref) => ref.watch(adminRepositoryProvider).stats(ref.read(clockProvider)()),
);
