import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/time/server_clock.dart';
import '../../auth/presentation/auth_providers.dart';
import '../../reviews/data/review_repository.dart';
import '../../reviews/domain/review.dart';
import '../data/location_service.dart';
import '../data/request_repository.dart';
import '../domain/service_request.dart';

final requestRepositoryProvider = Provider<RequestRepository>(
  (ref) => FirestoreRequestRepository(
    FirebaseFirestore.instance,
    ref.watch(serverClockProvider),
  ),
);

final locationServiceProvider = Provider<LocationService>(
  (ref) => DeviceLocationService(),
);

/// Une demande précise, mise à jour en temps réel.
final requestProvider = StreamProvider.family<ServiceRequest?, String>(
  (ref, id) => ref.watch(requestRepositoryProvider).watch(id),
);

/// Dernière demande du client connecté.
final latestRequestProvider = StreamProvider<ServiceRequest?>((ref) {
  final uid = ref.watch(authStateProvider).value;
  if (uid == null) return Stream.value(null);
  return ref.watch(requestRepositoryProvider).watchLatestForClient(uid);
});

/// Toutes les demandes du client (« Mes demandes »).
final myRequestsProvider = StreamProvider<List<ServiceRequest>>((ref) {
  final uid = ref.watch(authStateProvider).value;
  if (uid == null) return Stream.value(const []);
  return ref.watch(requestRepositoryProvider).watchForClient(uid);
});

/// Heure actuelle, recalée sur celle des serveurs (remplaçable dans les tests).
final clockProvider = Provider<DateTime Function()>(
  (ref) => ref.watch(serverClockProvider).now,
);

/// Code de début d'une demande (le client seulement).
final startCodeProvider = StreamProvider.family<String?, String>(
  (ref, id) => ref.watch(requestRepositoryProvider).watchStartCode(id),
);

/// Téléphone du client d'une demande (pour l'artisan choisi).
final clientPhoneProvider = StreamProvider.family<String?, String>(
  (ref, id) => ref.watch(requestRepositoryProvider).watchClientPhone(id),
);

final reviewRepositoryProvider = Provider<ReviewRepository>(
  (ref) => FirestoreReviewRepository(FirebaseFirestore.instance),
);

/// L'avis déjà laissé par l'utilisateur connecté sur une intervention.
final myReviewProvider = StreamProvider.family<Review?, String>((ref, id) {
  final uid = ref.watch(authStateProvider).value;
  if (uid == null) return Stream.value(null);
  return ref.watch(reviewRepositoryProvider).watchMine(id, uid);
});

/// Avis reçus par l'utilisateur connecté.
final receivedReviewsProvider = StreamProvider<List<Review>>((ref) {
  final uid = ref.watch(authStateProvider).value;
  if (uid == null) return Stream.value(const []);
  return ref.watch(reviewRepositoryProvider).watchReceived(uid);
});
